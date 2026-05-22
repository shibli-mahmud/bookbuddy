// Flavor configuration singleton (dev/prod base URLs).

class AppConfig {
  static late AppConfig _instance;
  static AppConfig get instance => _instance;

  final String flavorName;
  final String baseUrl;
  final String? booksApiKey;
  final bool useOfflineFallback;

  AppConfig._({
    required this.flavorName,
    required this.baseUrl,
    this.booksApiKey,
    this.useOfflineFallback = true,
  });

  bool get hasApiKey => booksApiKey != null && booksApiKey!.isNotEmpty;

  static void init({
    required String flavorName,
    required String baseUrl,
    String? booksApiKey,
    bool useOfflineFallback = true,
  }) {
    final keyFromEnv = const String.fromEnvironment('BOOKS_API_KEY');
    _instance = AppConfig._(
      flavorName: flavorName,
      baseUrl: baseUrl,
      booksApiKey: (booksApiKey != null && booksApiKey.isNotEmpty)
          ? booksApiKey
          : (keyFromEnv.isNotEmpty ? keyFromEnv : null),
      useOfflineFallback: useOfflineFallback,
    );
  }
}
