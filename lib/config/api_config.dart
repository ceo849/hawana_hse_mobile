import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'dev',
  );

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3001/v1';
    }

    switch (environment) {
      case 'prod':
        return 'https://api.hawana.com/v1';

      case 'dev':
        return 'http://10.0.2.2:3001/v1'; // Android emulator

      default:
        throw Exception('Invalid ENV value: $environment');
    }
  }

  static void logEnvironment() {
    print('========== APP CONFIG ==========');
    print('ENV: $environment');
    print('BASE URL: $baseUrl');
    print('================================');
  }
}