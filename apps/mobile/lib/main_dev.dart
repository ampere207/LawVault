import 'package:lawvault_mobile/app/bootstrap.dart';
import 'package:lawvault_mobile/app/config.dart';
import 'package:lawvault_mobile/app/dev_tls.dart';

const _apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:3000/api/v1',
);

/// The dev TLS proxy's CA, from `make tls-ca`; empty = only the system roots.
const _devRootCa = String.fromEnvironment('DEV_CA_PEM_B64');

void main() {
  trustDevCa(_devRootCa);
  bootstrap(
    const AppConfig(
      flavor: Flavor.dev,
      apiBaseUrl: _apiBaseUrl,
      // Empty unless the build passes DEV_CA_PEM_B64.
      // ignore: avoid_redundant_argument_values
      devRootCa: _devRootCa,
    ),
  );
}
