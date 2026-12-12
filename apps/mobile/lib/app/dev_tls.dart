import 'dart:convert';
import 'dart:io';

/// Dev builds only: also trust the dev stack's local CA (`make tls-ca`), so the app can use
/// https://192.168.137.1:8443 over the laptop's hotspot. Dart's TLS does not use CAs installed in Android's user
/// store, so the CA is passed at build time: `--dart-define=DEV_CA_PEM_B64=...` (printed by `make tls-ca`).
/// The system roots stay trusted. Release builds (`main_prod.dart`) never call this.
class DevCaHttpOverrides extends HttpOverrides {
  DevCaHttpOverrides(this._pem);

  final List<int> _pem;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(
        SecurityContext(withTrustedRoots: true)
          ..setTrustedCertificatesBytes(_pem),
      );
}

/// Installs [DevCaHttpOverrides] for this isolate when [pemB64] is set; returns whether it did.
bool trustDevCa(String pemB64) {
  if (pemB64.isEmpty) return false;
  HttpOverrides.global = DevCaHttpOverrides(base64.decode(pemB64));
  return true;
}
