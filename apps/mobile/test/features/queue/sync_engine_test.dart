import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart' show SecretKey;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/queue/data/queue_cipher.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';
import 'package:lawvault_mobile/features/queue/data/sync_engine.dart';

/// In-memory stand-in for the API: declares are idempotent on their key, tus appends at the stated offset,
/// a complete upload is sealed into one evidence item. Can be switched offline or made to drop a request.
class FakeServer implements SyncTransport {
  bool offline = false;

  /// Fail the request after this many more transport calls (null: never).
  int? failAfter;
  final Map<String, String> keyToUpload = {};
  final Map<String, BytesBuilder> bytes = {};
  final Map<String, int> declared = {};
  final Map<String, String> evidenceOf = {};
  int bytesReceived = 0;

  void _gate() {
    if (offline) throw const CaptureFailure('OFFLINE', 'No network');
    final f = failAfter;
    if (f != null) {
      if (f == 0) {
        failAfter = null;
        throw const CaptureFailure('OFFLINE', 'Dropped');
      }
      failAfter = f - 1;
    }
  }

  RemoteUpload _view(String id) {
    final ev = evidenceOf[id];
    return (
      id: id,
      uploadUrl: '/uploads/$id',
      state: ev != null ? 'DONE' : 'RECEIVING',
      offset: bytes[id]!.length,
      evidenceId: ev,
      failureCode: null,
    );
  }

  RemoteUpload _declare(String key, int size) {
    final id = keyToUpload.putIfAbsent(
      key,
      () => 'up-${keyToUpload.length + 1}',
    );
    bytes.putIfAbsent(id, BytesBuilder.new);
    declared[id] = size;
    return _view(id);
  }

  @override
  Future<RemoteUpload> declareSigned({
    required String captureId,
    required String deviceId,
    required String caseId,
    required Map<String, Object?> manifest,
    required String signature,
  }) async {
    _gate();
    final file = manifest['file']! as Map;
    return _declare(captureId, file['sizeBytes'] as int);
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
  }) async {
    _gate();
    return _declare(idempotencyKey, sizeBytes);
  }

  String _id(String url) => url.split('/').last;

  @override
  Future<int> head(String uploadUrl) async {
    _gate();
    return bytes[_id(uploadUrl)]!.length;
  }

  @override
  Future<int> patch(String uploadUrl, int offset, List<int> data) async {
    _gate();
    final id = _id(uploadUrl);
    final b = bytes[id]!;
    if (offset != b.length) {
      throw const CaptureFailure('OFFSET_MISMATCH', 'offset');
    }
    b.add(data);
    bytesReceived += data.length;
    if (b.length == declared[id]) evidenceOf[id] = 'ev-$id';
    return b.length;
  }

  @override
  Future<RemoteUpload> upload(String uploadId) async {
    _gate();
    return _view(uploadId);
  }

  @override
  Future<({String code, bool onLedger})> evidence(String evidenceId) async {
    _gate();
    return (code: 'LV-$evidenceId', onLedger: true);
  }

  /// Tasks the server marked done, in order of arrival; [refuseTask] answers with that code instead.
  final List<String> completed = [];
  String? refuseTask;

  /// Evidence the server had sealed when each task was completed (what it would link).
  final Map<String, int> sealedAtCompletion = {};

  @override
  Future<void> completeTask(String taskId) async {
    _gate();
    final code = refuseTask;
    if (code != null) throw CaptureFailure(code, 'refused');
    if (!completed.contains(taskId)) completed.add(taskId);
    sealedAtCompletion[taskId] = evidenceOf.length;
  }
}

void main() {
  late Directory dir;
  late QueueDb db;
  late QueueCipher cipher;
  late FakeServer server;
  var clock = DateTime(2026, 12, 3, 12);
  DateTime now() => clock;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lvq');
    db = QueueDb(NativeDatabase.memory());
    cipher = QueueCipher(SecretKey(QueueCipher.randomKey()), chunkSize: 1024);
    server = FakeServer();
    clock = DateTime(2026, 12, 3, 12);
  });
  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  SyncEngine engine() => SyncEngine(
    db: db,
    cipher: cipher,
    transport: server,
    chunkBytes: 1000,
    now: now,
    sealWait: Duration.zero,
    pollEvery: Duration.zero,
  );

  Future<({String id, List<int> plain})> enqueue({
    bool signed = false,
    String? taskId,
  }) async {
    final id = 'cap-${DateTime.now().microsecondsSinceEpoch}';
    final plain = List<int>.generate(10 * 1024 + 77, (i) => (i * 7) % 256);
    final src = File('${dir.path}/$id.jpg')..writeAsBytesSync(plain);
    final enc = File('${dir.path}/$id.lvq');
    final sealed = await cipher.seal(src, enc);
    await db
        .into(db.captures)
        .insert(
          CapturesCompanion.insert(
            captureId: id,
            caseId: 'case-1',
            caseCode: 'LV-C-1',
            title: 'Photo',
            taskId: Value(taskId),
            filePathEnc: enc.path,
            originalName: '$id.jpg',
            mimeType: 'image/jpeg',
            sizeBytes: sealed.size,
            sha256: sealed.sha256,
            manifestJson: Value(
              signed
                  ? '{"deviceId":"dev-1","file":{"sizeBytes":${sealed.size}}}'
                  : null,
            ),
            signatureB64: Value(signed ? 'sig' : null),
            state: QueueState.queued,
            nextAttemptAt: clock,
            createdAt: clock,
            updatedAt: clock,
          ),
        );
    return (id: id, plain: plain);
  }

  void later() => clock = clock.add(const Duration(hours: 1));

  test(
    'captured offline, registered once after reconnect; local copy removed only then',
    () async {
      final c = await enqueue();
      server.offline = true;
      expect(await engine().syncOnce(), 0);
      var row = (await db.byId(c.id))!;
      expect(row.state, QueueState.retrying);
      expect(File(row.filePathEnc).existsSync(), isTrue);
      expect(server.keyToUpload, isEmpty);

      server.offline = false;
      later();
      expect(await engine().syncOnce(), 1);
      row = (await db.byId(c.id))!;
      expect(row.state, QueueState.registered);
      expect(row.evidenceCode, 'LV-ev-up-1');
      expect(File(row.filePathEnc).existsSync(), isFalse);
      expect(server.evidenceOf.length, 1);
      final got = server.bytes['up-1']!.toBytes();
      expect(
        sha256.convert(got).toString(),
        sha256.convert(c.plain).toString(),
      );
    },
  );

  test(
    'a new engine after a kill resumes from the server offset without resending bytes',
    () async {
      final c = await enqueue();
      server.failAfter =
          5; // declare, head, 3 patches, then the connection drops
      await engine().syncOnce();
      final row = (await db.byId(c.id))!;
      expect(row.state, QueueState.retrying);
      expect(row.offset, 3000);

      later();
      expect(await engine().syncOnce(), 1);
      expect(server.bytesReceived, c.plain.length);
      expect(server.keyToUpload.length, 1);
    },
  );

  test(
    '10 dropped attempts at random points give one upload and one evidence item',
    () async {
      final c = await enqueue(signed: true);
      final e = engine();
      for (var i = 0; i < 10; i++) {
        server.failAfter = i % 4;
        await e.syncOnce();
        later();
      }
      server.failAfter = null;
      while ((await db.byId(c.id))!.state != QueueState.registered) {
        await e.syncOnce();
        later();
      }
      expect(server.keyToUpload.keys, [c.id]);
      expect(server.evidenceOf.length, 1);
      expect(server.bytesReceived, c.plain.length);
    },
  );

  test('a refusal a retry cannot fix stays visible as failed', () async {
    final c = await enqueue();
    final e = SyncEngine(
      db: db,
      cipher: cipher,
      transport: _Refusing(),
      now: now,
    );
    await e.syncOnce();
    final row = (await db.byId(c.id))!;
    expect(row.state, QueueState.failed);
    expect(row.lastErrorCode, 'CASE_CLOSED');
    expect(File(row.filePathEnc).existsSync(), isTrue);
  });

  group('"Mark done" kept on the phone', () {
    test('pressed offline, sent once after reconnect, then removed', () async {
      await db.addCompletion('task-1', clock);
      await db.addCompletion('task-1', clock); // a second press keeps one
      server.offline = true;
      await engine().syncOnce();
      var rows = await db.watchCompletions().first;
      expect(rows.single.attempts, 1);
      expect(rows.single.lastErrorCode, 'OFFLINE');
      expect(rows.single.refused, isFalse);
      expect(await db.pendingCount(), 1);

      server.offline = false;
      await engine().syncOnce(); // backoff: not yet due
      expect(server.completed, isEmpty);
      later();
      await engine().syncOnce();
      expect(server.completed, ['task-1']);
      rows = await db.watchCompletions().first;
      expect(rows, isEmpty);
      expect(await db.pendingCount(), 0);
    });

    test(
      "waits for the task's own captures, so the server links their evidence",
      () async {
        final c = await enqueue(signed: true, taskId: 'task-1');
        await db.addCompletion('task-1', clock);
        server.failAfter = 0; // the declare drops: the capture is not sent yet
        await engine().syncOnce();
        expect((await db.byId(c.id))!.state, QueueState.retrying);
        expect(server.completed, isEmpty);
        expect(
          (await db.watchCompletions().first).single.attempts,
          0,
          reason: 'held back, not failed',
        );

        later();
        await engine().syncOnce();
        expect((await db.byId(c.id))!.state, QueueState.registered);
        expect(server.completed, ['task-1']);
        expect(server.sealedAtCompletion['task-1'], 1);
      },
    );

    test('a capture for another task does not hold this one back', () async {
      await enqueue(signed: true, taskId: 'task-2');
      await db.addCompletion('task-1', clock);
      server.offline = true;
      await engine().syncOnce();
      expect(await db.dueCompletions(clock), isEmpty, reason: 'in backoff');
      later();
      final due = await db.dueCompletions(clock);
      expect(due.map((d) => d.taskId), ['task-1']);
    });

    test('a refusal stays visible and is not retried', () async {
      await db.addCompletion('task-1', clock);
      server.refuseTask = 'TASK_CANCELLED';
      await engine().syncOnce();
      final row = (await db.watchCompletions().first).single;
      expect(row.refused, isTrue);
      expect(row.lastErrorCode, 'TASK_CANCELLED');
      later();
      expect(await db.dueCompletions(clock), isEmpty);
      expect(await db.pendingCount(), 0);
      await db.removeCompletion('task-1');
      expect(await db.watchCompletions().first, isEmpty);
    });
  });
}

class _Refusing extends FakeServer {
  @override
  Future<RemoteUpload> declareUnsigned({
    required String caseId,
    required String filename,
    required String mimeType,
    required int sizeBytes,
    required String sha256,
    required String title,
    required String idempotencyKey,
  }) async => throw const CaptureFailure('CASE_CLOSED', 'Case closed');
}
