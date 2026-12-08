import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String liveProductionUrl =
      'https://calculator-app-iu9i.onrender.com';

  static const String localWifiUrl =
      'http://192.168.29.139:3000';

  static const String localDesktopUrl =
      'http://localhost:3000';

  static String get baseUrl {
    // Chrome/Web development uses the local Node.js server.
    if (kIsWeb) {
      return localDesktopUrl;
    }

    // Release APK uses the deployed Render backend.
    if (kReleaseMode) {
      return liveProductionUrl;
    }

    // Android debug uses the PC's Wi-Fi IP.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return localWifiUrl;
    }

    // Other debug platforms use localhost.
    return localDesktopUrl;
  }
}