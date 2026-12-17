import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppEnv {
  const AppEnv({
    required this.apiBaseUrl,
    required this.appEnv,
    required this.apiTimeoutMs,
  });

  final String apiBaseUrl;
  final String appEnv;
  final int apiTimeoutMs;

  bool get isProduction => appEnv.toLowerCase() == 'production';

  static Future<AppEnv> load() async {
    try {
      await dotenv.load(fileName: '.env.example');
    } catch (_) {
      // Optional in tests or when using --dart-define only
    }

    const definedUrl = String.fromEnvironment('API_BASE_URL');
    const definedEnv = String.fromEnvironment('APP_ENV');
    const definedTimeout = String.fromEnvironment('API_TIMEOUT_MS');

    final url = definedUrl.isNotEmpty
        ? definedUrl
        : (dotenv.maybeGet('API_BASE_URL') ?? 'http://10.0.2.2:4000/api/v1');
    final env = definedEnv.isNotEmpty
        ? definedEnv
        : (dotenv.maybeGet('APP_ENV') ?? 'development');
    final timeoutStr = definedTimeout.isNotEmpty
        ? definedTimeout
        : (dotenv.maybeGet('API_TIMEOUT_MS') ?? '15000');

    return AppEnv(
      apiBaseUrl: url.trim().replaceAll(RegExp(r'/+$'), ''),
      appEnv: env.trim(),
      apiTimeoutMs: int.tryParse(timeoutStr.trim()) ?? 15000,
    );
  }
}
