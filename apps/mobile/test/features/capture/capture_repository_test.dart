import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';
import 'package:lawvault_mobile/features/capture/data/capture_repository.dart';

void main() {
  test(
    'sha256OfFile streams to the same digest as hashing in one go',
    () async {
      final dir = await Directory.systemTemp.createTemp('lv');
      addTearDown(() => dir.delete(recursive: true));
      final f = File('${dir.path}/a.bin');
      final bytes = List<int>.generate(
        5 * 1024 * 1024 + 7,
        (i) => i * 31 % 251,
      );
      await f.writeAsBytes(bytes);
      var last = 0;
      final h = await sha256OfFile(f, onProgress: (b) => last = b);
      expect(h, sha256.convert(bytes).toString());
      expect(last, bytes.length);
      expect(
        await sha256OfFile(File('${dir.path}/empty')..createSync()),
        sha256.convert(<int>[]).toString(),
      );
    },
  );

  test('mime types for camera output', () {
    expect(mimeTypeFor('/x/IMG_1.JPG'), 'image/jpeg');
    expect(mimeTypeFor('/x/VID.mp4'), 'video/mp4');
    expect(mimeTypeFor('/x/clip.mov'), 'video/quicktime');
    expect(mimeTypeFor('/x/noext'), 'application/octet-stream');
  });

  // Live check against the dev stack: LV_TOKEN=<access token> LV_CASE=<case id> flutter test test/features/capture
  final token = Platform.environment['LV_TOKEN'];
  final caseId = Platform.environment['LV_CASE'];
  test(
    'live: declare, tus upload, sealed, on the ledger with the phone hash',
    () async {
      // flutter_test answers every HTTP request with 400; this test talks to the real dev API.
      final saved = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = saved);
      const base = 'http://127.0.0.1:3000/api/v1';
      final dio = Dio(
        BaseOptions(baseUrl: base, headers: {'X-Client': 'mobile'}),
      );
      dio.interceptors.add(
        SessionInterceptor(
          dio: dio,
          accessToken: () => token,
          refresh: () async => false,
        ),
      );
      final repo = CaptureRepository(
        LawvaultApi(dio: dio, interceptors: const []),
        base,
      );
      final dir = await Directory.systemTemp.createTemp('lv');
      addTearDown(() => dir.delete(recursive: true));
      final f = File(
        '${dir.path}/IMG_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await f.writeAsBytes([
        ...utf8.encode('mobile capture ${DateTime.now().toIso8601String()} '),
        ...List<int>.generate(9 * 1024 * 1024, (i) => i % 256),
      ]);
      final sha = await sha256OfFile(f);
      final up = await repo.declareUnsigned(
        caseId: caseId!,
        filename: f.uri.pathSegments.last,
        mimeType: mimeTypeFor(f.path),
        sizeBytes: await f.length(),
        sha256: sha,
        title: 'Mobile capture (live test)',
        idempotencyKey: SessionInterceptor.requestId(),
      );
      final bytes = await f.readAsBytes();
      var offset = await repo.head(up.uploadUrl);
      while (offset < bytes.length) {
        final end = (offset + (4 << 20)).clamp(0, bytes.length);
        offset = await repo.patch(
          up.uploadUrl,
          offset,
          bytes.sublist(offset, end),
        );
      }
      expect(offset, bytes.length);
      String? evidenceId;
      for (var i = 0; i < 90 && evidenceId == null; i++) {
        final u = await repo.upload(up.id);
        evidenceId = u.evidenceId;
        if (evidenceId == null) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
      ({String code, bool onLedger})? ev;
      for (var i = 0; i < 90 && !(ev?.onLedger ?? false); i++) {
        ev = await repo.evidence(evidenceId!);
        if (!ev.onLedger) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
      expect(ev!.onLedger, isTrue);
      // Shown on purpose: the code + hash to look up in the web workspace.
      // ignore: avoid_print
      print('LIVE ${ev.code} $sha');
    },
    skip: token == null || caseId == null
        ? 'needs LV_TOKEN and LV_CASE (live stack)'
        : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
