class ApiConfig {
  static const String baseUrl = 'https://fuel.indianapi.in';
  static const String apiKey =
      'sk-live-tdm39Lx5aPMGvd5uZFxuGykeihLZlVZuvLcxTKL1';

  static const Map<String, String> headers = {
    'x-api-key': apiKey,
    'Content-Type': 'application/json',
  };

  static const int connectionTimeout = 10;

  static const int receiveTimeout = 10;
}
