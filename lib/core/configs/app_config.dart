enum Environment { dev, prod }

/// Public build settings. Never bundle private keys or credentials here.
final class AppConfig {
  const AppConfig._(this.environment, this.apiBaseUrl, this.timeout);

  factory AppConfig({
    required Environment environment,
    String apiBaseUrl = const String.fromEnvironment('API_BASE_URL'),
    String timeoutMs = const String.fromEnvironment(
      'API_TIMEOUT_MS',
      defaultValue: '15000',
    ),
  }) {
    final ms = int.tryParse(timeoutMs);
    if (ms == null || ms <= 0 || ms > 120000) {
      throw const FormatException('API_TIMEOUT_MS must be in 1..120000');
    }
    Uri? base;
    if (apiBaseUrl.isNotEmpty) {
      final uri = Uri.tryParse(apiBaseUrl);
      if (uri == null ||
          uri.scheme != 'https' ||
          uri.host.isEmpty ||
          uri.userInfo.isNotEmpty ||
          uri.hasQuery ||
          uri.hasFragment) {
        throw const FormatException('Expected an HTTPS API_BASE_URL');
      }
      base = uri.path.endsWith('/') ? uri : uri.replace(path: '${uri.path}/');
    }
    return AppConfig._(environment, base, Duration(milliseconds: ms));
  }

  static const title = 'Flutter Base';

  final Environment environment;
  final Uri? apiBaseUrl;
  final Duration timeout;
}
