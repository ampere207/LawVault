import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

part 'queue_db.g.dart';

/// Life of a queued capture (spec §12.3). Only REGISTERED items may have their local file removed; nothing is
/// ever deleted before that.
enum QueueState {
  /// Sealed on the phone, waiting for the network.
  queued,

  /// Declared to the server; bytes being sent (tus).
  uploading,

  /// All bytes sent; the server is re-hashing, encrypting and storing.
  sealing,

  /// Stored; waiting for the ledger.
  registering,
  registered,

  /// Will be retried automatically (network, server busy, expired upload).
  retrying,

  /// Needs a person: the server refused the capture for a reason a retry cannot fix.
  failed,
}

/// One capture waiting for (or done with) sync. Columns follow spec §12.3 `captures`.
class Captures extends Table {
  TextColumn get captureId => text()();
  TextColumn get caseId => text()();
  TextColumn get caseCode => text()();
  TextColumn get title => text()();
  TextColumn get taskId => text().nullable()();

  /// Encrypted LVQ1 file inside the app's private queue directory.
  TextColumn get filePathEnc => text()();
  TextColumn get originalName => text()();
  TextColumn get mimeType => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get sha256 => text()();

  /// JCS-ready manifest (JSON) and its device signature; null when the phone is not enrolled (unsigned upload).
  TextColumn get manifestJson => text().nullable()();
  TextColumn get signatureB64 => text().nullable()();
  TextColumn get state => textEnum<QueueState>()();
  TextColumn get uploadId => text().nullable()();
  TextColumn get uploadUrl => text().nullable()();

  /// Last offset the server confirmed (resume point after an app kill).
  IntColumn get offset => integer().withDefault(const Constant(0))();

  /// Bumped when the server upload expired and the capture must be declared again.
  IntColumn get uploadGeneration => integer().withDefault(const Constant(0))();
  TextColumn get evidenceId => text().nullable()();
  TextColumn get evidenceCode => text().nullable()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastErrorCode => text().nullable()();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get nextAttemptAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {captureId};
}

/// What happened to each capture, for the queue's detail view and support.
class SyncLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get captureId => text()();
  DateTimeColumn get at => dateTime()();
  TextColumn get event => text()();
  TextColumn get detail => text().nullable()();
}

/// Open cases seen at the last successful fetch, so capture works offline (spec §12.3 `cached_cases`).
class CachedCases extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get title => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Tasks assigned to the officer at the last successful fetch (P3.2): the server's JSON, so the list works
/// offline.
class CachedTasks extends Table {
  TextColumn get id => text()();
  TextColumn get json => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Captures, SyncLog, CachedCases, CachedTasks])
class QueueDb extends _$QueueDb {
  QueueDb(super.e);

  /// SQLCipher database keyed with [keyHex] (64 hex chars, from secure storage).
  factory QueueDb.open(File file, String keyHex) => QueueDb(
    NativeDatabase.createInBackground(
      file,
      setup: (db) {
        final cipher = db.select('PRAGMA cipher_version');
        if (cipher.isEmpty) {
          throw StateError(
            'SQLCipher is not available; refusing an unencrypted queue',
          );
        }
        db
          ..execute("PRAGMA key = \"x'$keyHex'\"")
          ..select('SELECT count(*) FROM sqlite_master');
      },
    ),
  );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(cachedTasks);
    },
  );

  Stream<List<Capture>> watchAll() => (select(
    captures,
  )..orderBy([(c) => OrderingTerm.desc(c.createdAt)])).watch();

  Future<Capture?> byId(String id) => (select(
    captures,
  )..where((c) => c.captureId.equals(id))).getSingleOrNull();

  /// Items the engine may work on now, oldest first.
  Future<List<Capture>> due(DateTime now) =>
      (select(captures)
            ..where(
              (c) =>
                  c.state.isNotIn([
                    QueueState.registered.name,
                    QueueState.failed.name,
                  ]) &
                  c.nextAttemptAt.isSmallerOrEqualValue(now),
            )
            ..orderBy([(c) => OrderingTerm.asc(c.createdAt)]))
          .get();

  Future<int> pendingCount() {
    final n = captures.captureId.count();
    final q = selectOnly(captures)
      ..addColumns([n])
      ..where(captures.state.isNotIn([QueueState.registered.name]));
    return q.getSingle().then((row) => row.read(n) ?? 0);
  }

  Future<void> replaceCachedCases(List<CachedCase> rows) =>
      transaction(() async {
        await delete(cachedCases).go();
        await batch((b) => b.insertAll(cachedCases, rows));
      });

  Future<void> replaceCachedTasks(List<CachedTask> rows) =>
      transaction(() async {
        await delete(cachedTasks).go();
        await batch((b) => b.insertAll(cachedTasks, rows));
      });

  Future<List<CachedTask>> cachedTaskList() => select(cachedTasks).get();

  Future<List<CachedCase>> cachedCaseList() =>
      (select(cachedCases)..orderBy([(c) => OrderingTerm.asc(c.code)])).get();

  Future<void> patch(String id, CapturesCompanion c) =>
      (update(captures)..where((x) => x.captureId.equals(id))).write(
        c.copyWith(updatedAt: Value(DateTime.now())),
      );

  Future<void> log(String captureId, String event, [String? detail]) =>
      into(syncLog).insert(
        SyncLogCompanion.insert(
          captureId: captureId,
          at: DateTime.now(),
          event: event,
          detail: Value(detail),
        ),
      );
}
