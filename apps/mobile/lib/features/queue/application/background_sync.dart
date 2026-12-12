import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/app/dev_tls.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/auth/data/token_store.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';
import 'package:lawvault_mobile/features/queue/application/queue_providers.dart';
import 'package:lawvault_mobile/features/queue/data/queue_cipher.dart';
import 'package:lawvault_mobile/features/queue/data/sync_engine.dart';
import 'package:workmanager/workmanager.dart';

const backgroundSyncTask = 'lawvault.queue.sync';

/// Registers periodic background sync (Android WorkManager / iOS BGTaskScheduler), needing a network.
Future<void> registerBackgroundSync(
  String apiBaseUrl, {
  String devRootCa = '',
}) async {
  if (!(Platform.isAndroid || Platform.isIOS)) return;
  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    backgroundSyncTask,
    backgroundSyncTask,
    frequency: const Duration(minutes: 15),
    constraints: Constraints(networkType: NetworkType.connected),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    inputData: {
      'apiBaseUrl': apiBaseUrl,
      // Dev builds only (see dev_tls.dart): the background isolate needs the dev CA too.
      if (devRootCa.isNotEmpty) 'devRootCa': devRootCa,
    },
  );
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, input) async {
    WidgetsFlutterBinding.ensureInitialized();
    final base = input?['apiBaseUrl'] as String?;
    if (base == null) return true;
    trustDevCa(input?['devRootCa'] as String? ?? '');
    try {
      await runBackgroundSync(base);
    } on Object {
      // Retried at the next period; the queue keeps every item.
    }
    return true;
  });
}

/// Headless sync: skips while the app is in the foreground (it syncs itself), otherwise restores the session
/// from the stored refresh token (rotating it, as the app would) and runs one engine pass.
Future<void> runBackgroundSync(String apiBaseUrl) async {
  final beat = await heartbeatFile();
  if (beat.existsSync() &&
      DateTime.now().difference(beat.lastModifiedSync()) <
          const Duration(seconds: 90)) {
    return;
  }
  final store = SecureRefreshTokenStore();
  final refresh = await store.read();
  if (refresh == null) return;
  String? access;
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'X-Client': 'mobile'},
    ),
  );
  dio.interceptors.add(
    SessionInterceptor(
      dio: dio,
      accessToken: () => access,
      refresh: () async => false,
    ),
  );
  final api = LawvaultApi(dio: dio, interceptors: const []);
  final tokens = (await api.getAuthApi().authRefresh(
    refreshRequest: RefreshRequest(refreshToken: refresh),
  )).data!;
  await store.write(tokens.refreshToken!);
  access = tokens.accessToken;
  final db = await openQueueDb();
  try {
    final engine = SyncEngine(
      db: db,
      cipher: QueueCipher(await const QueueKeys().fileKey()),
      transport: CaptureRepository(api, apiBaseUrl),
    );
    await engine.syncOnce();
  } finally {
    await db.close();
  }
}
