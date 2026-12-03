import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lawvault_api/lawvault_api.dart';
import 'package:lawvault_mobile/core/secure_capture/jcs.dart';
import 'package:lawvault_mobile/features/auth/data/auth_repository.dart';

/// The phone's hardware-backed P-256 signing key (Android Keystore / iOS Secure Enclave), through the native
/// SecureCapturePlugin (spec §12.1). The private key never leaves the secure hardware.
class DeviceKey {
  const DeviceKey({
    required this.publicKeyPem,
    required this.securityLevel,
    required this.attestationChain,
  });

  factory DeviceKey.fromMap(Map<Object?, Object?> m) => DeviceKey(
    publicKeyPem: m['publicKeyPem']! as String,
    securityLevel: m['securityLevel']! as String,
    attestationChain: (m['attestationChain'] as List? ?? const [])
        .cast<String>(),
  );

  final String publicKeyPem;

  /// STRONGBOX, TEE, SECURE_ENCLAVE or SOFTWARE.
  final String securityLevel;
  final List<String> attestationChain;
}

class SecureCapturePlugin {
  const SecureCapturePlugin([
    this._channel = const MethodChannel('org.lawvault/secure_capture'),
  ]);

  final MethodChannel _channel;

  Future<DeviceKey> generateKey(String alias, {Uint8List? challenge}) async =>
      DeviceKey.fromMap(
        (await _channel.invokeMapMethod<Object?, Object?>('generateKey', {
          'alias': alias,
          'challenge': ?challenge,
        }))!,
      );

  Future<DeviceKey?> getPublicKey(String alias) async {
    final m = await _channel.invokeMapMethod<Object?, Object?>('getPublicKey', {
      'alias': alias,
    });
    return m == null ? null : DeviceKey.fromMap(m);
  }

  Future<List<String>> getAttestationChain(String alias) async =>
      (await _channel.invokeListMethod<String>('getAttestationChain', {
        'alias': alias,
      })) ??
      const [];

  /// DER ECDSA P-256 / SHA-256 signature over [data].
  Future<Uint8List> sign(String alias, Uint8List data) async => (await _channel
      .invokeMethod<Uint8List>('sign', {'alias': alias, 'data': data}))!;

  Future<void> deleteKey(String alias) =>
      _channel.invokeMethod<void>('deleteKey', {'alias': alias});
}

final secureCapturePluginProvider = Provider<SecureCapturePlugin>(
  (ref) => const SecureCapturePlugin(),
);

/// This phone's enrolment for one officer: the key alias and the server's device id.
class DeviceEnrolment {
  DeviceEnrolment(this._api, this._plugin, [FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final LawvaultApi _api;
  final SecureCapturePlugin _plugin;
  final FlutterSecureStorage _storage;

  static String alias(String userId) => 'lawvault-capture-$userId';
  static String _key(String userId) => 'lv.device.$userId';

  Future<String?> deviceId(String userId) => _storage.read(key: _key(userId));

  /// Generates the key (attested over the enrolment code) and registers it; returns the server's device record.
  Future<Device> enrol({
    required String userId,
    required String code,
    required String platform,
    required String model,
  }) async {
    final key = await _plugin.generateKey(
      alias(userId),
      challenge: Uint8List.fromList(utf8.encode(code.trim().toUpperCase())),
    );
    final res = await _api.getDevicesApi().registerDevice(
      registerDeviceRequest: RegisterDeviceRequest(
        enrollCode: code.trim(),
        platform: RegisterDeviceRequestPlatformEnum.values.firstWhere(
          (p) => p.value == platform,
        ),
        model: model,
        publicKeyPem: key.publicKeyPem,
        attestationChain: key.attestationChain,
        securityLevel: KeySecurityLevel.values.firstWhere(
          (l) => l.value == key.securityLevel,
        ),
      ),
    );
    final device = res.data!;
    await _storage.write(key: _key(userId), value: device.id);
    return device;
  }

  Future<void> forget(String userId) async {
    await _storage.delete(key: _key(userId));
    await _plugin.deleteKey(alias(userId));
  }

  /// Signs the JCS (RFC 8785) bytes of [manifest]; returns the DER signature as base64.
  Future<String> signManifest(
    String userId,
    Map<String, Object?> manifest,
  ) async {
    final bytes = Uint8List.fromList(utf8.encode(canonicalize(manifest)));
    return base64Encode(await _plugin.sign(alias(userId), bytes));
  }
}

final deviceEnrolmentProvider = Provider<DeviceEnrolment>(
  (ref) => DeviceEnrolment(
    ref.watch(apiProvider),
    ref.watch(secureCapturePluginProvider),
  ),
);
