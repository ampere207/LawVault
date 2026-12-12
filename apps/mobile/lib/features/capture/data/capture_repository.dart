import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/queue/data/sync_engine.dart';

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
    'KEY_UNAVAILABLE':
        'The content key could not be released. The stored copy is unaffected. Tell your administrator.',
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

RemoteUpload _remote(UploadSession s) => (
  id: s.id,
  uploadUrl: s.uploadUrl,
  state: s.state.value,
  offset: s.offset,
  evidenceId: s.evidenceId,
  failureCode: s.failureCode,
);

/// Capture network calls over the generated client: declare (signed or unsigned), tus HEAD/PATCH, upload and
/// evidence status. Used by the sync engine (P2.2); errors become [CaptureFailure]s with stable codes.
class CaptureRepository implements SyncTransport {
  CaptureRepository(this._api, this._apiBaseUrl);

  final LawvaultApi _api;
  final String _apiBaseUrl;
  static const _tus = {'Tus-Resumable': '1.0.0'};

  Future<T> _call<T>(Future<Response<T>> Function() f) async {
    try {
      return (await f()).data as T;
    } on Object catch (e) {
      throw CaptureFailure.from(e);
    }
  }

  String _url(String path) =>
      Uri.parse(_apiBaseUrl).replace(path: path).toString();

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

  @override
  Future<RemoteUpload> declareSigned({
    required String captureId,
    required String deviceId,
    required String caseId,
    required Map<String, Object?> manifest,
    required String signature,
  }) async {
    // Sent as a plain map so the server sees exactly the JSON that was signed.
    final body = await _call(
      () => _api.dio.post<Map<String, dynamic>>(
        '/captures',
        data: {
          'captureId': captureId,
          'deviceId': deviceId,
          'caseId': caseId,
          // The server checks this against the signed manifest's task.
          if (manifest['taskId'] != null) 'taskId': manifest['taskId'],
          'manifest': manifest,
          'manifestSignature': signature,
        },
      ),
    );
    return _remote(
      UploadSession.fromJson(body['upload'] as Map<String, dynamic>),
    );
  }

  @override
  Future<RemoteUpload> declareUnsigned({
    required String caseId,
    required String filename,
    required String mimeType,
    required int sizeBytes,
    required String sha256,
    required String title,
    required String idempotencyKey,
  }) async => _remote(
    await _call(
      () => _api.getEvidenceApi().createUpload(
        id: caseId,
        idempotencyKey: idempotencyKey,
        createUploadRequest: CreateUploadRequest(
          filename: filename,
          mimeType: mimeType,
          sizeBytes: sizeBytes,
          sha256: sha256,
          title: title,
        ),
      ),
    ),
  );

  @override
  Future<int> head(String uploadUrl) async {
    try {
      final r = await _api.dio.head<void>(
        _url(uploadUrl),
        options: Options(headers: _tus),
      );
      return int.parse(r.headers.value('upload-offset') ?? '0');
    } on Object catch (e) {
      throw CaptureFailure.from(e);
    }
  }

  @override
  Future<int> patch(String uploadUrl, int offset, List<int> bytes) async {
    try {
      final r = await _api.dio.patch<void>(
        _url(uploadUrl),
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
      return int.parse(
        r.headers.value('upload-offset') ?? '${offset + bytes.length}',
      );
    } on Object catch (e) {
      throw CaptureFailure.from(e);
    }
  }

  @override
  Future<RemoteUpload> upload(String uploadId) async =>
      _remote(await _call(() => _api.getEvidenceApi().getUpload(id: uploadId)));

  @override
  Future<({String code, bool onLedger})> evidence(String evidenceId) async {
    final e = await _call(
      () => _api.getEvidenceApi().getEvidence(id: evidenceId),
    );
    return (code: e.code, onLedger: e.onLedger);
  }

  @override
  Future<void> completeTask(String taskId) async {
    await _call(
      () => _api.getTasksApi().completeTask(
        id: taskId,
        completeTaskRequest: CompleteTaskRequest(),
      ),
    );
  }
}

final captureRepositoryProvider = Provider<CaptureRepository>(
  (ref) => CaptureRepository(
    ref.watch(apiProvider),
    ref.watch(appConfigProvider).apiBaseUrl,
  ),
);
