import 'package:flutter/foundation.dart';

/// Central configuration for the calculator backend.
///
/// Release Android/iOS builds use the Render HTTPS backend by default.
/// Debug Android builds use the PC's local Wi-Fi address for local testing.
///
/// You can override the URL at build time with:
/// flutter build apk --release --dart-define=API_BASE_URL=https://your-url.onrender.com
class ApiConfig {
  static const String productionUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://calculator-app.onrender.com',
  );

  /// Local Node.js server address for a physical Android device.
  static const String localWifiUrl = 'http://192.168.29.139:3000';

  /// Local Node.js server address for desktop development.
  static const String localDesktopUrl = 'http://localhost:3000';

  static String get baseUrl {
    const configuredUrl = String.fromEnvironment('API_BASE_URL');

    if (configuredUrl.isNotEmpty) {
      return configuredUrl;
    }

    // Web uses the same origin when the web app is served by the backend.
    if (kIsWeb) {
      return Uri.base.origin;
    }

    // Release APKs use the cloud backend instead of the developer PC.
    if (kReleaseMode) {
      return productionUrl;
    }

    // Debug Android builds use the PC's local Wi-Fi IP.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return localWifiUrl;
    }

    // Desktop debug builds use localhost.
    return localDesktopUrl;
  }
}
