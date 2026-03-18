class ApiConfig {
  static const String environment = String.fromEnvironment(
    'ENV',
    defaultValue: 'dev',
  );

  static String get baseUrl {
    switch (environment) {
      case 'prod':
        return 'https://api.hawana.com/v1';
      case 'dev':
      default:
        return 'http://localhost:3001/v1';
    }
  }
}