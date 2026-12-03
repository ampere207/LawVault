import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';

/// A failed capture step with a stable code and a plain-language message (spec §19.8).
class CaptureFailure implements Exception {
  const CaptureFailure(this.code, this.message);

  factory CaptureFailure.from(Object error) {
    if (error is CaptureFailure) return error;
    if (error is DioException) {
      final data = error.response?.data;
      final status = error.response?.statusCode ?? 0;
      if (data is Map && data['code'] is String) {
        final code = data['code'] as String;
        return CaptureFailure(code, messages[code] ?? _byStatus(status));
      }
      if (error.response == null) {
        return const CaptureFailure(
          'OFFLINE',
          'Can’t reach the server. Reconnect and retry.',
        );
      }
      return CaptureFailure('HTTP_$status', _byStatus(status));
    }
    if (error is FileSystemException) {
      return const CaptureFailure(
        'FILE_UNREADABLE',
        'The captured file could not be read on this phone.',
      );
    }
    return const CaptureFailure('UNKNOWN', 'Something went wrong. Retry.');
  }

  static String _byStatus(int s) => s >= 500
      ? 'The server had a problem. Retry in a moment.'
      : s == 403
      ? 'You don’t have permission to add evidence to this case.'
      : 'The request failed. Retry.';

  final String code;
  final String message;

  static const messages = <String, String>{
    'HASH_MISMATCH':
        'The file arrived different from the fingerprint taken on this phone. Nothing was stored. Retry.',
    'SIZE_MISMATCH':
        'The file arrived with a different size. Nothing was stored. Retry.',
    'STORAGE_UNAVAILABLE':
        'Secure storage is unavailable right now. Nothing was stored. Retry shortly.',
    'READBACK_FAILED':
        'Stored copies could not be verified after writing, so nothing was recorded. Tell your administrator.',
    'FORBIDDEN': 'You don’t have permission to add evidence to this case.',
    'CASE_CLOSED': 'This case is closed, so evidence cannot be added.',
    'UPLOAD_TOO_LARGE': 'This file is larger than the upload limit.',
    'EXPIRED': 'The upload took too long and expired. Retry to start again.',
    'DEVICE_NOT_TRUSTED':
        'This phone is not enrolled for you or was revoked. Ask your supervisor to enrol it again.',
    'SIGNATURE_INVALID':
        'The capture record did not match its signature, so the server refused it. Capture again.',
    'MANIFEST_MISMATCH':
        'The capture record does not match this case or user. Capture again.',
    'CAPTURE_CONFLICT':
        'This capture was already sent with different details. Capture again.',
    'NO_KEY':
        'This phone’s signing key is missing. Enrol the phone again from Me.',
  };

  @override
  String toString() => 'CaptureFailure($code)';
}

class _DigestSink implements Sink<Digest> {
  Digest? value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}

/// SHA-256 of a file as lowercase hex, streamed in chunks so large videos never sit in memory (spec §10.1).
Future<String> sha256OfFile(
  File file, {
  void Function(int bytes)? onProgress,
}) async {
  final out = _DigestSink();
  final input = sha256.startChunkedConversion(out);
  var done = 0;
  await for (final chunk in file.openRead()) {
    input.add(chunk);
    done += chunk.length;
    onProgress?.call(done);
  }
  input.close();
  return out.value.toString();
}

String mimeTypeFor(String path) {
  final ext = path.split('.').last.toLowerCase();
  return switch (ext) {
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' => 'image/png',
    'heic' => 'image/heic',
    'webp' => 'image/webp',
    'mp4' => 'video/mp4',
    'mov' => 'video/quicktime',
    '3gp' => 'video/3gpp',
    'webm' => 'video/webm',
    _ => 'application/octet-stream',
  };
}

/// Online capture upload (P1.6): the same path as the web — declare name/type/size/SHA-256, send the bytes with
/// tus 1.0 (resumable), then wait while the server re-hashes, encrypts, stores and registers on the ledger.
class CaptureRepository {
  CaptureRepository(this._api, this._apiBaseUrl);

  final LawvaultApi _api;
  final String _apiBaseUrl;
  static const int chunkBytes = 4 * 1024 * 1024;
  static const _tus = {'Tus-Resumable': '1.0.0'};

  Future<T> _call<T>(Future<Response<T>> Function() f) async {
    try {
      return (await f()).data as T;
    } on Object catch (e) {
      throw CaptureFailure.from(e);
    }
  }

  /// Cases the user can add evidence to (open ones).
  Future<List<CaseSummary>> openCases() async {
    final list = await _call(_api.getCasesApi().listCases);
    return list.items
        .where(
          (c) =>
              c.status != CaseStatus.CLOSED && c.status != CaseStatus.ARCHIVED,
        )
        .toList();
  }

  Future<UploadSession> declare(
    String caseId,
    CreateUploadRequest body,
    String idempotencyKey,
  ) => _call(
    () => _api.getEvidenceApi().createUpload(
      id: caseId,
      idempotencyKey: idempotencyKey,
      createUploadRequest: body,
    ),
  );

  /// Declares a device-signed capture (P2.1). Sent as a plain map so the server sees exactly the signed JSON.
  Future<UploadSession> declareSigned({
    required String captureId,
    required String deviceId,
    required String caseId,
    required Map<String, Object?> manifest,
    required String signature,
  }) async {
    final body = await _call(
      () => _api.dio.post<Map<String, dynamic>>(
        '/captures',
        data: {
          'captureId': captureId,
          'deviceId': deviceId,
          'caseId': caseId,
          'manifest': manifest,
          'manifestSignature': signature,
        },
      ),
    );
    return UploadSession.fromJson(body['upload'] as Map<String, dynamic>);
  }

  /// Sends the file from wherever the server says it stopped; retries network drops with backoff.
  Future<void> send(
    UploadSession s,
    File file,
    void Function(int sent, int total) onProgress,
  ) async {
    final base = Uri.parse(_apiBaseUrl);
    final url = base.replace(path: s.uploadUrl).toString();
    final dio = _api.dio;
    final total = s.sizeBytes;
    final raf = await file.open();
    try {
      var attempt = 0;
      while (true) {
        try {
          final head = await dio.head<void>(
            url,
            options: Options(headers: _tus),
          );
          var offset = int.parse(head.headers.value('upload-offset') ?? '0');
          onProgress(offset, total);
          while (offset < total) {
            await raf.setPosition(offset);
            final bytes = await raf.read(chunkBytes);
            final r = await dio.patch<void>(
              url,
              data: Stream.value(bytes),
              options: Options(
                headers: {
                  ..._tus,
                  'Upload-Offset': '$offset',
                  Headers.contentLengthHeader: bytes.length,
                },
                contentType: 'application/offset+octet-stream',
              ),
            );
            offset = int.parse(
              r.headers.value('upload-offset') ?? '${offset + bytes.length}',
            );
            onProgress(offset, total);
            attempt = 0;
          }
          return;
        } on DioException catch (e) {
          final status = e.response?.statusCode ?? 0;
          final retriable =
              e.response == null ||
              status == 409 ||
              status == 423 ||
              status >= 500;
          if (!retriable || ++attempt > 5) throw CaptureFailure.from(e);
          await Future<void>.delayed(Duration(seconds: 1 << (attempt - 1)));
        }
      }
    } finally {
      await raf.close();
    }
  }

  /// Polls until the server has sealed the upload; returns the evidence id.
  Future<String> waitSealed(String uploadId) async {
    for (var delay = 400; ; delay = (delay * 1.5).clamp(400, 3000).toInt()) {
      final s = await _call(
        () => _api.getEvidenceApi().getUpload(id: uploadId),
      );
      if (s.state == UploadState.DONE && s.evidenceId != null) {
        return s.evidenceId!;
      }
      if (s.state == UploadState.FAILED) {
        final code = s.failureCode ?? 'FAILED';
        throw CaptureFailure(
          code,
          CaptureFailure.messages[code] ??
              'The server could not store this capture.',
        );
      }
      await Future<void>.delayed(Duration(milliseconds: delay));
    }
  }

  Future<EvidenceDetail> evidence(String id) =>
      _call(() => _api.getEvidenceApi().getEvidence(id: id));

  /// Waits (bounded) for the ledger registration the server queued when it sealed the file.
  Future<EvidenceDetail> waitLedger(
    String evidenceId, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final until = DateTime.now().add(timeout);
    while (true) {
      final e = await evidence(evidenceId);
      if (e.onLedger || DateTime.now().isAfter(until)) return e;
      await Future<void>.delayed(const Duration(seconds: 1));
    }
  }
}

final captureRepositoryProvider = Provider<CaptureRepository>(
  (ref) => CaptureRepository(
    ref.watch(apiProvider),
    ref.watch(appConfigProvider).apiBaseUrl,
  ),
);
