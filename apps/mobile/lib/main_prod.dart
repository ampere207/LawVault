import 'package:lawvault_mobile/app/bootstrap.dart';
import 'package:lawvault_mobile/app/config.dart';

/// Production builds must be given an HTTPS API (`--dart-define=API_BASE_URL=https://...`).
const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  if (!_apiBaseUrl.startsWith('https://')) {
    throw StateError(
      'Production builds need --dart-define=API_BASE_URL=https://<host>/api/v1',
    );
  }
  bootstrap(const AppConfig(flavor: Flavor.prod, apiBaseUrl: _apiBaseUrl));
}
