import 'package:lawvault_mobile/app/bootstrap.dart';
import 'package:lawvault_mobile/app/config.dart';

const _apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:3000/api/v1',
);

void main() =>
    bootstrap(const AppConfig(flavor: Flavor.dev, apiBaseUrl: _apiBaseUrl));
