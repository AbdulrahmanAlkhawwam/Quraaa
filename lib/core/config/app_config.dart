import 'package:flutter/foundation.dart';

/// Application environment configuration.
///
/// All values are read from compile-time environment variables (e.g.
/// `--dart-define=HOST=api.quraa.dev`) so that secrets and environment-specific
/// configuration are never bundled inside the app assets.
///
/// For local development, create a `.env` file in the project root and pass its
/// values via `--dart-define` flags. Do NOT add `.env` to `pubspec.yaml` assets
/// and do NOT commit it to version control.
abstract class AppConfig {
  static const String appName = 'Katateeb';
  static const String checkoutCallbackScheme = 'quraaa';
  static const String checkoutCallbackHost = 'checkout';

  static const String _environmentKey = 'APP_ENV';
  static const String _hostKey = 'HOST';
  static const String _baseUrlKey = 'BASEURL';
  static const String _latestVersionKey = 'LATEST_VERSION';

  static String get environment {
    const String value = String.fromEnvironment(_environmentKey);
    if (value.isNotEmpty) return value;
    return kReleaseMode ? 'production' : 'development';
  }

  static bool get isDev => environment == 'dev' || environment == 'development';

  /// Backend host (with optional scheme and port).
  ///
  /// Defaults to the deployed API; override with `--dart-define=HOST=...`
  /// (for example `http://localhost:8080` for a local backend).
  static String get host {
    const String value = String.fromEnvironment(_hostKey);
    if (value.isNotEmpty) return value;
    return defaultHost;
  }

  /// The deployed Quraaa API (github.com/AbdulrahmanAlkhawwam/quraaa-api).
  static const String defaultHost = 'https://quraaa-api.vercel.app';

  /// API path segment appended after the host.
  static String get baseUrl {
    const String value = String.fromEnvironment(_baseUrlKey);
    return value.isNotEmpty ? value : 'api';
  }

  /// Fully qualified API base URL.
  ///
  /// If [host] does not include a scheme, `https://` is used. The app never
  /// falls back to unencrypted `http://`.
  static String get apiBaseUrl {
    final String rawHost = host;
    final String normalizedHost =
        rawHost.startsWith('http://') || rawHost.startsWith('https://')
        ? rawHost
        : 'https://$rawHost';
    return '$normalizedHost/$baseUrl';
  }

  static String? get latestVersion {
    const String value = String.fromEnvironment(_latestVersionKey);
    return value.isNotEmpty ? value : null;
  }
}
