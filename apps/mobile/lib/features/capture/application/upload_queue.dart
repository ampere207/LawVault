import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/secure_capture/secure_capture.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';

enum CaptureStage {
  waiting,
  hashing,
  sending,
  sealing,
  registering,
  registered,
  failed,
}

/// One capture on its way to the ledger. In memory only in P1.6: the encrypted, persistent offline queue is P2.2.
class CaptureItem {
  const CaptureItem({
    required this.id,
    required this.path,
    required this.caseId,
    required this.caseCode,
    required this.title,
    required this.sizeBytes,
    required this.createdAt,
    this.stage = CaptureStage.waiting,
    this.fraction = 0,
    this.sha256,
    this.uploadId,
    this.evidenceId,
    this.evidenceCode,
    this.failure,
    this.signed = false,
  });

  final String id;
  final String path;
  final String caseId;
  final String caseCode;
  final String title;
  final int sizeBytes;
  final DateTime createdAt;
  final CaptureStage stage;

  /// 0..1 within hashing / sending.
  final double fraction;
  final String? sha256;
  final String? uploadId;
  final String? evidenceId;
  final String? evidenceCode;
  final CaptureFailure? failure;

  /// Declared with a manifest signed by this phone's hardware key (P2.1).
  final bool signed;

  bool get active =>
      stage != CaptureStage.registered && stage != CaptureStage.failed;

  CaptureItem copyWith({
    CaptureStage? stage,
    double? fraction,
    String? sha256,
    String? uploadId,
    String? evidenceId,
    String? evidenceCode,
    CaptureFailure? failure,
    bool? signed,
    bool clearFailure = false,
  }) => CaptureItem(
    id: id,
    path: path,
    caseId: caseId,
    caseCode: caseCode,
    title: title,
    sizeBytes: sizeBytes,
    createdAt: createdAt,
    stage: stage ?? this.stage,
    fraction: fraction ?? this.fraction,
    sha256: sha256 ?? this.sha256,
    uploadId: uploadId ?? this.uploadId,
    evidenceId: evidenceId ?? this.evidenceId,
    evidenceCode: evidenceCode ?? this.evidenceCode,
    failure: clearFailure ? null : (failure ?? this.failure),
    signed: signed ?? this.signed,
  );
}

/// Processes captures one at a time: hash on the phone → declare → tus upload → sealed → on the ledger.
/// Each item keeps its idempotency key, so a retry never creates a second evidence record.
class UploadQueue extends Notifier<List<CaptureItem>> {
  bool _running = false;
  final _keys = <String, String>{};

  CaptureRepository get _repo => ref.read(captureRepositoryProvider);

  @override
  List<CaptureItem> build() => const [];

  Future<void> add({
    required String path,
    required CaseSummary forCase,
    required String title,
  }) async {
    final size = await File(path).length();
    final id = SessionInterceptor.requestId();
    state = [
      CaptureItem(
        id: id,
        path: path,
        caseId: forCase.id,
        caseCode: forCase.code,
        title: title,
        sizeBytes: size,
        createdAt: DateTime.now(),
      ),
      ...state,
    ];
    unawaited(_pump());
  }

  void retry(String id) {
    _update(
      id,
      (i) => i.copyWith(
        stage: CaptureStage.waiting,
        fraction: 0,
        clearFailure: true,
      ),
    );
    unawaited(_pump());
  }

  void dismiss(String id) => state = [
    for (final i in state)
      if (i.id != id || i.active) i,
  ];

  void _update(String id, CaptureItem Function(CaptureItem) f) => state = [
    for (final i in state)
      if (i.id == id) f(i) else i,
  ];

  Future<void> _pump() async {
    if (_running) return;
    _running = true;
    try {
      while (true) {
        final next = state.reversed
            .where((i) => i.stage == CaptureStage.waiting)
            .firstOrNull;
        if (next == null) return;
        await _process(next);
      }
    } finally {
      _running = false;
    }
  }

  /// Signed when this phone is enrolled for the user (P2.1); otherwise the plain upload path of P1.6.
  Future<UploadSession> _declare(
    CaptureItem item,
    File file,
    String sha,
  ) async {
    final userId = ref.read(authControllerProvider).user?.id;
    final enrolment = ref.read(deviceEnrolmentProvider);
    final deviceId = userId == null ? null : await enrolment.deviceId(userId);
    if (userId == null || deviceId == null) {
      return await _repo.declare(
        item.caseId,
        CreateUploadRequest(
          filename: file.uri.pathSegments.last,
          mimeType: mimeTypeFor(item.path),
          sizeBytes: item.sizeBytes,
          sha256: sha,
          title: item.title,
        ),
        _keys.putIfAbsent(item.id, SessionInterceptor.requestId),
      );
    }
    // The same capture id and manifest on every retry, so the server can answer idempotently.
    final manifest = <String, Object?>{
      'v': 1,
      'captureId': item.id,
      'deviceId': deviceId,
      'userId': userId,
      'caseId': item.caseId,
      'taskId': null,
      'file': {
        'sha256': sha,
        'sizeBytes': item.sizeBytes,
        'mimeType': mimeTypeFor(item.path),
        'originalName': file.uri.pathSegments.last,
      },
      'capturedAt': {
        'value': DateTime.fromMillisecondsSinceEpoch(
          item.createdAt.millisecondsSinceEpoch,
          isUtc: true,
        ).toIso8601String(),
        'source': 'DEVICE',
      },
      'deviceClockOffsetSec': null,
      // Location capture arrives with the offline capture flow (P2.2).
      'location': {'source': 'NONE'},
      'captureMode': mimeTypeFor(item.path).startsWith('video/')
          ? 'VIDEO'
          : 'PHOTO',
      'notes': null,
      'missingFields': ['location'],
      'appVersion': '0.1.0',
    };
    final signature = await enrolment.signManifest(userId, manifest);
    _update(item.id, (i) => i.copyWith(signed: true));
    return await _repo.declareSigned(
      captureId: item.id,
      deviceId: deviceId,
      caseId: item.caseId,
      manifest: manifest,
      signature: signature,
    );
  }

  Future<void> _process(CaptureItem item) async {
    final id = item.id;
    final file = File(item.path);
    try {
      var sha = item.sha256;
      if (sha == null) {
        _update(
          id,
          (i) => i.copyWith(stage: CaptureStage.hashing, fraction: 0),
        );
        sha = await sha256OfFile(
          file,
          onProgress: (b) => _update(
            id,
            (i) => i.copyWith(
              fraction: item.sizeBytes == 0 ? 1 : b / item.sizeBytes,
            ),
          ),
        );
        _update(id, (i) => i.copyWith(sha256: sha));
      }
      var evidenceId = item.evidenceId;
      if (evidenceId == null) {
        _update(
          id,
          (i) => i.copyWith(stage: CaptureStage.sending, fraction: 0),
        );
        final session = await _declare(item, file, sha);
        _update(id, (i) => i.copyWith(uploadId: session.id));
        if (session.state == UploadState.RECEIVING && item.sizeBytes > 0) {
          await _repo.send(
            session,
            file,
            (sent, total) => _update(
              id,
              (i) => i.copyWith(fraction: total == 0 ? 1 : sent / total),
            ),
          );
        }
        _update(
          id,
          (i) => i.copyWith(stage: CaptureStage.sealing, fraction: 1),
        );
        evidenceId = await _repo.waitSealed(session.id);
        _update(id, (i) => i.copyWith(evidenceId: evidenceId));
      }
      _update(id, (i) => i.copyWith(stage: CaptureStage.registering));
      final ev = await _repo.waitLedger(evidenceId);
      _update(
        id,
        (i) => i.copyWith(
          evidenceCode: ev.code,
          stage: ev.onLedger
              ? CaptureStage.registered
              : CaptureStage.registering,
        ),
      );
      if (!ev.onLedger) {
        throw const CaptureFailure(
          'LEDGER_PENDING',
          'Stored securely; the ledger has not confirmed it yet. Retry to check again.',
        );
      }
    } on Object catch (e) {
      final f = CaptureFailure.from(e);
      // A new declaration is needed after these (the old upload session is gone or rejected).
      if (f.code == 'EXPIRED' ||
          f.code == 'HASH_MISMATCH' ||
          f.code == 'SIZE_MISMATCH') {
        _keys.remove(id);
      }
      _update(id, (i) => i.copyWith(stage: CaptureStage.failed, failure: f));
    }
  }
}

final uploadQueueProvider = NotifierProvider<UploadQueue, List<CaptureItem>>(
  UploadQueue.new,
);
