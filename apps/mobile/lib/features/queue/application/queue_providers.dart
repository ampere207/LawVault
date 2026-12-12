import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lawvault_mobile/core/secure_capture/secure_capture.dart';
import 'package:lawvault_mobile/features/auth/application/auth_controller.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/queue/data/queue_cipher.dart';
import 'package:lawvault_mobile/features/queue/data/queue_db.dart';
import 'package:lawvault_mobile/features/queue/data/sync_engine.dart';
import 'package:path_provider/path_provider.dart';

/// Random keys for the queue database (SQLCipher) and the queued files (LVQ1), kept in the Keystore/Keychain
/// backed secure storage. Shared by the app and the background sync task.
class QueueKeys {
  const QueueKeys([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  Future<List<int>> _key(String name) async {
    final existing = await _storage.read(key: name);
    if (existing != null) return base64Decode(existing);
    final k = QueueCipher.randomKey();
    await _storage.write(key: name, value: base64Encode(k));
    return k;
  }

  Future<String> dbKeyHex() async => (await _key(
    'lv.queue.db_key',
  )).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  Future<SecretKey> fileKey() async =>
      SecretKey(await _key('lv.queue.file_key'));
}

/// The app's private queue directory (not visible to other apps or the gallery).
Future<Directory> queueDirectory() async {
  final d = Directory('${(await getApplicationSupportDirectory()).path}/queue');
  if (!d.existsSync()) await d.create(recursive: true);
  return d;
}

/// The foreground app touches this file while it runs; background sync stays out while it is fresh, so the two
/// never rotate the refresh token at the same time.
Future<File> heartbeatFile() async =>
    File('${(await queueDirectory()).path}/.foreground');

Future<QueueDb> openQueueDb([QueueKeys keys = const QueueKeys()]) async =>
    QueueDb.open(
      File('${(await queueDirectory()).path}/queue.db'),
      await keys.dbKeyHex(),
    );

final queueDbProvider = FutureProvider<QueueDb>((ref) async {
  final db = await openQueueDb();
  ref.onDispose(db.close);
  return db;
});

final queueCipherProvider = FutureProvider<QueueCipher>(
  (ref) async => QueueCipher(await const QueueKeys().fileKey()),
);

final syncEngineProvider = FutureProvider<SyncEngine>(
  (ref) async => SyncEngine(
    db: await ref.watch(queueDbProvider.future),
    cipher: await ref.watch(queueCipherProvider.future),
    transport: ref.watch(captureRepositoryProvider),
  ),
);

final queueItemsProvider = StreamProvider<List<Capture>>((ref) async* {
  final db = await ref.watch(queueDbProvider.future);
  yield* db.watchAll();
});

/// "Done" requests waiting on this phone, by task id.
final StreamProvider<Map<String, TaskCompletion>> taskCompletionsProvider =
    StreamProvider<Map<String, TaskCompletion>>((ref) async* {
      final db = await ref.watch(queueDbProvider.future);
      yield* db.watchCompletions().map(
        (rows) => {for (final r in rows) r.taskId: r},
      );
    });

/// Whether this phone is enrolled for the signed-in user (local check, works offline).
final FutureProvider<bool> phoneEnrolledProvider =
    FutureProvider.autoDispose<bool>((ref) async {
      final userId = ref.watch(authControllerProvider).user?.id;
      if (userId == null) return false;
      return await ref.watch(deviceEnrolmentProvider).deviceId(userId) != null;
    });

/// Live upload progress (bytes the server holds) per capture.
final uploadProgressProvider = StreamProvider<Map<String, double>>((
  ref,
) async* {
  final engine = await ref.watch(syncEngineProvider.future);
  final map = <String, double>{};
  yield map;
  await for (final p in engine.progress.stream) {
    map[p.captureId] = p.total == 0 ? 1 : p.sent / p.total;
    yield Map.of(map);
  }
});

/// Open cases: from the server when reachable (and cached), otherwise the cached list, so capture works offline.
final FutureProvider<({List<CachedCase> cases, bool offline})>
captureCasesProvider =
    FutureProvider.autoDispose<({List<CachedCase> cases, bool offline})>((
      ref,
    ) async {
      final db = await ref.watch(queueDbProvider.future);
      try {
        final live = await ref.watch(captureRepositoryProvider).openCases();
        final now = DateTime.now();
        final rows = [
          for (final c in live)
            CachedCase(id: c.id, code: c.code, title: c.title, fetchedAt: now),
        ];
        await db.replaceCachedCases(rows);
        return (cases: rows, offline: false);
      } on CaptureFailure catch (f) {
        if (f.code != 'OFFLINE') rethrow;
        return (cases: await db.cachedCaseList(), offline: true);
      }
    });

typedef SyncStatus = ({
  bool online,
  bool syncing,
  DateTime? lastSync,
  String? lastError,
});

/// Capture intake and sync triggers (spec §12.3): sync on start, on connectivity regain, every minute while
/// something is pending, and on "Sync now". Background sync (workmanager) covers the time the app is closed.
class SyncController extends Notifier<SyncStatus> {
  StreamSubscription<List<ConnectivityResult>>? _net;
  Timer? _timer;

  @override
  SyncStatus build() {
    ref.onDispose(() {
      unawaited(_net?.cancel());
      _timer?.cancel();
    });
    _net = Connectivity().onConnectivityChanged.listen((r) {
      final online = !r.contains(ConnectivityResult.none);
      final regained = online && !state.online;
      state = (
        online: online,
        syncing: state.syncing,
        lastSync: state.lastSync,
        lastError: state.lastError,
      );
      if (regained) unawaited(syncNow());
    }, onError: (_) {});
    _timer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => unawaited(_tick()),
    );
    scheduleMicrotask(() => unawaited(_tick()));
    return (online: true, syncing: false, lastSync: null, lastError: null);
  }

  Future<void> _tick() async {
    try {
      await (await heartbeatFile()).writeAsString(
        DateTime.now().toIso8601String(),
      );
    } on Object {
      /* tests / no storage */
    }
    if (ref.read(authControllerProvider).user == null) return;
    final db = await ref.read(queueDbProvider.future);
    if (await db.pendingCount() > 0) await syncNow();
  }

  Future<void> syncNow() async {
    if (state.syncing || ref.read(authControllerProvider).user == null) return;
    state = (
      online: state.online,
      syncing: true,
      lastSync: state.lastSync,
      lastError: null,
    );
    String? error;
    try {
      await (await ref.read(syncEngineProvider.future)).syncOnce();
    } on Object catch (e) {
      error = CaptureFailure.from(e).message;
    }
    state = (
      online: state.online,
      syncing: false,
      lastSync: DateTime.now(),
      lastError: error,
    );
  }

  Future<void> retry(String captureId) async {
    await (await ref.read(syncEngineProvider.future)).retryNow(captureId);
    await syncNow();
  }

  /// Seals a captured file into the encrypted queue: SHA-256 while encrypting, a GPS fix if one comes quickly,
  /// and — when this phone is enrolled — the signed manifest. Works with no network at all.
  Future<String> add({
    required String path,
    required CachedCase forCase,
    required String title,
    required String captureMode,
    String? taskId,
    void Function(double)? onSealing,
  }) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) {
      throw const CaptureFailure(
        'UNAUTHENTICATED',
        'Sign in again to capture.',
      );
    }
    final db = await ref.read(queueDbProvider.future);
    final cipher = await ref.read(queueCipherProvider.future);
    final id = SessionInterceptor.requestId();
    final capturedAt = DateTime.now();
    final src = File(path);
    final total = await src.length();
    final dst = File('${(await queueDirectory()).path}/$id.lvq');
    final location = _location();
    final sealed = await cipher.seal(
      src,
      dst,
      onProgress: (b) => onSealing?.call(total == 0 ? 1 : b / total),
    );
    // The plaintext camera copy is in the app's temp area: remove it once the encrypted copy exists.
    try {
      if (src.path.startsWith((await getTemporaryDirectory()).path)) {
        await src.delete();
      }
    } on Object {
      /* keep going: the queue copy is what matters */
    }
    final fix = await location;
    final name = src.uri.pathSegments.last;
    final mime = mimeTypeFor(path);
    final enrolment = ref.read(deviceEnrolmentProvider);
    final deviceId = await enrolment.deviceId(user.id);
    String? manifestJson;
    String? signature;
    if (deviceId != null) {
      final manifest = <String, Object?>{
        'v': 1,
        'captureId': id,
        'deviceId': deviceId,
        'userId': user.id,
        'caseId': forCase.id,
        'taskId': taskId,
        'file': {
          'sha256': sealed.sha256,
          'sizeBytes': sealed.size,
          'mimeType': mime,
          'originalName': name,
        },
        'capturedAt': {
          'value': DateTime.fromMillisecondsSinceEpoch(
            capturedAt.millisecondsSinceEpoch,
            isUtc: true,
          ).toIso8601String(),
          'source': 'DEVICE',
        },
        'deviceClockOffsetSec': null,
        'location': fix ?? {'source': 'NONE'},
        'captureMode': captureMode,
        'notes': null,
        'missingFields': [if (fix == null) 'location'],
        'appVersion': '0.2.0',
      };
      manifestJson = jsonEncode(manifest);
      signature = await enrolment.signManifest(user.id, manifest);
    }
    await db
        .into(db.captures)
        .insert(
          CapturesCompanion.insert(
            captureId: id,
            caseId: forCase.id,
            caseCode: forCase.code,
            title: title,
            filePathEnc: dst.path,
            originalName: name,
            mimeType: mime,
            sizeBytes: sealed.size,
            sha256: sealed.sha256,
            // Only a signed capture carries its task to the server; an unsigned one is not linked.
            taskId: Value(signature == null ? null : taskId),
            manifestJson: Value(manifestJson),
            signatureB64: Value(signature),
            state: QueueState.queued,
            nextAttemptAt: capturedAt,
            createdAt: capturedAt,
            updatedAt: capturedAt,
          ),
        );
    await db.log(id, 'QUEUED', signature == null ? 'unsigned' : 'signed');
    unawaited(syncNow());
    return id;
  }

  /// "Mark done": kept on the phone and sent when there is a network and none of the task's captures are still
  /// on their way. Returns true when the server has already accepted it.
  Future<bool> markTaskDone(String taskId) async {
    final db = await ref.read(queueDbProvider.future);
    await db.addCompletion(taskId, DateTime.now());
    await syncNow();
    return !(await db.watchCompletions().first).any((t) => t.taskId == taskId);
  }

  /// Drops a refused "done" so the task shows as it is on the server.
  Future<void> dismissTaskDone(String taskId) async =>
      await (await ref.read(queueDbProvider.future)).removeCompletion(taskId);

  /// A recent GPS fix within 8 s, or null (missing GPS never blocks capture).
  Future<Map<String, Object?>?> _location() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return null;
      }
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 8),
        ),
      );
      return {
        'lat': p.latitude,
        'lon': p.longitude,
        'accuracyM': p.accuracy,
        'source': 'GPS',
        'fixAgeSec': DateTime.now()
            .difference(p.timestamp)
            .inSeconds
            .clamp(0, 1 << 30),
      };
    } on Object {
      return null;
    }
  }
}

final syncControllerProvider = NotifierProvider<SyncController, SyncStatus>(
  SyncController.new,
);
