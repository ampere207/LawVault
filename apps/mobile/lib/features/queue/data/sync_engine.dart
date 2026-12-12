import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/queue/data/queue_cipher.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';

/// Server view of an upload, as far as the engine needs it.
typedef RemoteUpload = ({
  String id,
  String uploadUrl,
  String state,
  int offset,
  String? evidenceId,
  String? failureCode,
});

/// The network side of sync (implemented over the generated client; faked in tests).
abstract interface class SyncTransport {
  /// POST /captures (signed). Idempotent on captureId.
  Future<RemoteUpload> declareSigned({
    required String captureId,
    required String deviceId,
    required String caseId,
    required Map<String, Object?> manifest,
    required String signature,
  });

  /// POST /cases/:id/uploads (unsigned, phone not enrolled). Idempotent on [idempotencyKey].
  Future<RemoteUpload> declareUnsigned({
    required String caseId,
    required String filename,
    required String mimeType,
    required int sizeBytes,
    required String sha256,
    required String title,
    required String idempotencyKey,
  });

  /// tus HEAD: how many bytes the server has.
  Future<int> head(String uploadUrl);

  /// tus PATCH: returns the new offset.
  Future<int> patch(String uploadUrl, int offset, List<int> bytes);

  Future<RemoteUpload> upload(String uploadId);

  Future<({String code, bool onLedger})> evidence(String evidenceId);

  /// POST /tasks/:id/complete. Idempotent on the server: a repeat is answered with the task as it is.
  Future<void> completeTask(String taskId);
}

/// Refusals of "done" a retry cannot fix.
const _completionRefusals = {
  'TASK_CANCELLED',
  'FORBIDDEN',
  'HTTP_403',
  'NOT_FOUND',
  'HTTP_404',
  'CASE_CLOSED',
};

/// Refusals a retry cannot fix: the item stays visible with its reason (spec §12.3).
const permanentCodes = {
  'SIGNATURE_INVALID',
  'MANIFEST_MISMATCH',
  'CAPTURE_CONFLICT',
  'DEVICE_NOT_TRUSTED',
  'HASH_MISMATCH',
  'SIZE_MISMATCH',
  'FORBIDDEN',
  'CASE_CLOSED',
  'UPLOAD_TOO_LARGE',
  'VALIDATION_FAILED',
  'NOT_FOUND',
  'NO_KEY',
};

/// Server says the upload is gone or timed out: declare again (a fresh upload for the same capture).
const _restartCodes = {'EXPIRED', 'UPLOAD_EXPIRED', 'HTTP_404', 'HTTP_410'};

/// Moves queued captures to REGISTERED: declare → tus upload (resuming from the server's offset) → sealed →
/// on the ledger. Every step is idempotent, so a crash or kill at any point is followed by a safe retry, and a
/// capture is declared under one stable key (captureId, or captureId + upload generation for unsigned uploads).
class SyncEngine {
  SyncEngine({
    required this.db,
    required this.cipher,
    required this.transport,
    this.chunkBytes = 4 * 1024 * 1024,
    DateTime Function()? now,
    this.sealWait = const Duration(seconds: 45),
    this.pollEvery = const Duration(milliseconds: 600),
  }) : _now = now ?? DateTime.now;

  final QueueDb db;
  final QueueCipher cipher;
  final SyncTransport transport;
  final int chunkBytes;
  final Duration sealWait;
  final Duration pollEvery;
  final DateTime Function() _now;

  /// captureId → bytes the server holds, while an upload runs (for the progress bar).
  final progress =
      StreamController<({String captureId, int sent, int total})>.broadcast();

  Future<int>? _running;

  /// One pass over every due item. Concurrent callers share the pass. Returns items that reached REGISTERED.
  Future<int> syncOnce() =>
      _running ??= _pass().whenComplete(() => _running = null);

  Future<int> _pass() async {
    var registered = 0;
    for (final item in await db.due(_now())) {
      if (await _one(item)) registered++;
    }
    await _completions();
    return registered;
  }

  /// "Mark done" pressed offline. Sent after the captures, and only for tasks none of whose captures are still
  /// on their way (see [QueueDb.dueCompletions]).
  Future<void> _completions() async {
    for (final t in await db.dueCompletions(_now())) {
      try {
        await transport.completeTask(t.taskId);
        await db.removeCompletion(t.taskId);
        await db.log('task:${t.taskId}', 'TASK_DONE');
      } on Object catch (e) {
        final f = CaptureFailure.from(e);
        final attempts = t.attempts + 1;
        await db.patchCompletion(
          t.taskId,
          TaskCompletionsCompanion(
            attempts: Value(attempts),
            lastErrorCode: Value(f.code),
            refused: Value(_completionRefusals.contains(f.code)),
            nextAttemptAt: Value(_now().add(_backoff(attempts))),
          ),
        );
        await db.log('task:${t.taskId}', 'ERROR', f.code);
      }
    }
  }

  Duration _backoff(int attempts) =>
      Duration(seconds: min(300, 1 << min(attempts, 8)) + Random().nextInt(3));

  /// Returns true when the item became REGISTERED.
  Future<bool> _one(Capture start) async {
    var c = start;
    final id = c.captureId;
    try {
      if (c.uploadId == null) {
        c = await _declare(c);
      }
      // After a kill during sealing the bytes are all there: go straight to waiting.
      if (c.evidenceId == null && c.state != QueueState.sealing) {
        await _send(c);
        await db.patch(
          id,
          const CapturesCompanion(state: Value(QueueState.sealing)),
        );
        c = (await db.byId(id))!;
      }
      if (c.evidenceId == null) {
        final evidenceId = await _waitSealed(c);
        if (evidenceId == null) {
          // Still finalizing on the server: come back soon without counting an attempt.
          await db.patch(
            id,
            CapturesCompanion(
              state: const Value(QueueState.sealing),
              nextAttemptAt: Value(_now().add(const Duration(seconds: 10))),
            ),
          );
          return false;
        }
        await db.patch(
          id,
          CapturesCompanion(
            evidenceId: Value(evidenceId),
            state: const Value(QueueState.registering),
          ),
        );
        await db.log(id, 'SEALED', evidenceId);
        c = (await db.byId(id))!;
      }
      final ev = await transport.evidence(c.evidenceId!);
      if (!ev.onLedger) {
        await db.patch(
          id,
          CapturesCompanion(
            evidenceCode: Value(ev.code),
            state: const Value(QueueState.registering),
            nextAttemptAt: Value(_now().add(const Duration(seconds: 10))),
          ),
        );
        return false;
      }
      await db.patch(
        id,
        CapturesCompanion(
          evidenceCode: Value(ev.code),
          state: const Value(QueueState.registered),
          lastErrorCode: const Value(null),
          lastError: const Value(null),
        ),
      );
      await db.log(id, 'REGISTERED', ev.code);
      // Only now may the local copy go (spec §12.3: never delete before REGISTERED).
      final f = File(c.filePathEnc);
      if (f.existsSync()) await f.delete();
      return true;
    } on Object catch (e) {
      await _failed(id, CaptureFailure.from(e));
      return false;
    }
  }

  Future<Capture> _declare(Capture c) async {
    final RemoteUpload up;
    if (c.manifestJson != null && c.signatureB64 != null) {
      final manifest = (jsonDecode(c.manifestJson!) as Map)
          .cast<String, Object?>();
      up = await transport.declareSigned(
        captureId: c.captureId,
        deviceId: manifest['deviceId']! as String,
        caseId: c.caseId,
        manifest: manifest,
        signature: c.signatureB64!,
      );
    } else {
      up = await transport.declareUnsigned(
        caseId: c.caseId,
        filename: c.originalName,
        mimeType: c.mimeType,
        sizeBytes: c.sizeBytes,
        sha256: c.sha256,
        title: c.title,
        idempotencyKey: c.uploadGeneration == 0
            ? c.captureId
            : '${c.captureId}.${c.uploadGeneration}',
      );
    }
    await db.patch(
      c.captureId,
      CapturesCompanion(
        uploadId: Value(up.id),
        uploadUrl: Value(up.uploadUrl),
        offset: Value(up.offset),
        state: const Value(QueueState.uploading),
        evidenceId: Value(up.state == 'DONE' ? up.evidenceId : null),
      ),
    );
    await db.log(c.captureId, 'DECLARED', up.id);
    if (up.state == 'FAILED') {
      throw CaptureFailure(
        up.failureCode ?? 'FAILED',
        CaptureFailure.messages[up.failureCode] ??
            'The server could not store this capture.',
      );
    }
    return (await db.byId(c.captureId))!;
  }

  Future<void> _send(Capture c) async {
    final url = c.uploadUrl!;
    var offset = await transport.head(url);
    final enc = File(c.filePathEnc);
    while (offset < c.sizeBytes) {
      final bytes = await cipher.read(
        enc,
        offset,
        min(chunkBytes, c.sizeBytes - offset),
      );
      offset = await transport.patch(url, offset, bytes);
      await db.patch(c.captureId, CapturesCompanion(offset: Value(offset)));
      progress.add((captureId: c.captureId, sent: offset, total: c.sizeBytes));
    }
  }

  Future<String?> _waitSealed(Capture c) async {
    final until = _now().add(sealWait);
    while (true) {
      final up = await transport.upload(c.uploadId!);
      if (up.state == 'DONE' && up.evidenceId != null) return up.evidenceId;
      if (up.state == 'FAILED') {
        final code = up.failureCode ?? 'FAILED';
        throw CaptureFailure(
          code,
          CaptureFailure.messages[code] ??
              'The server could not store this capture.',
        );
      }
      if (_now().isAfter(until)) return null;
      await Future<void>.delayed(pollEvery);
    }
  }

  Future<void> _failed(String id, CaptureFailure f) async {
    final c = await db.byId(id);
    if (c == null) return;
    final attempts = c.attempts + 1;
    if (_restartCodes.contains(f.code)) {
      await db.patch(
        id,
        CapturesCompanion(
          state: const Value(QueueState.retrying),
          uploadId: const Value(null),
          uploadUrl: const Value(null),
          offset: const Value(0),
          uploadGeneration: Value(c.uploadGeneration + 1),
          attempts: Value(attempts),
          lastErrorCode: Value(f.code),
          lastError: Value(f.message),
          nextAttemptAt: Value(_now()),
        ),
      );
    } else {
      final permanent = permanentCodes.contains(f.code);
      await db.patch(
        id,
        CapturesCompanion(
          state: Value(permanent ? QueueState.failed : QueueState.retrying),
          attempts: Value(attempts),
          lastErrorCode: Value(f.code),
          lastError: Value(f.message),
          nextAttemptAt: Value(_now().add(_backoff(attempts))),
        ),
      );
    }
    await db.log(id, 'ERROR', f.code);
  }

  /// "Retry" on a failed item: back into the queue now.
  Future<void> retryNow(String id) => db.patch(
    id,
    CapturesCompanion(
      state: const Value(QueueState.retrying),
      nextAttemptAt: Value(_now()),
    ),
  );
}
