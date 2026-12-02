import 'package:flutter/foundation.dart';

/// Central API configuration for the Calculator application.
class ApiConfig {
  /// Actual deployed Render backend URL.
  static const String liveProductionUrl =
      'https://calculator-app-iu9i.onrender.com';

  /// Local Node.js server for Android debug testing on the same Wi-Fi.
  static const String localWifiUrl = 'http://192.168.29.139:3000';

  /// Optional desktop local backend.
  static const String localDesktopUrl = 'http://localhost:3000';

  static String get baseUrl {
    // Flutter Web uses the current host/origin.
    if (kIsWeb) {
      return Uri.base.origin;
    }

    // A release APK uses the deployed Render backend.
    if (kReleaseMode) {
      return liveProductionUrl;
    }

    // Debug Android uses the local PC backend.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return localWifiUrl;
    }

    // Other debug platforms use localhost.
    return localDesktopUrl;
  }
}
