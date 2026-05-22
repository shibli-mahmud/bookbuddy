// Flavor configuration singleton (dev/prod base URLs).

class AppConfig {
  static late AppConfig _instance;
  static AppConfig get instance => _instance;

  final String flavorName;
  final String baseUrl;

  AppConfig._({required this.flavorName, required this.baseUrl});

  static void init({required String flavorName, required String baseUrl}) {
    _instance = AppConfig._(flavorName: flavorName, baseUrl: baseUrl);
  }
}
