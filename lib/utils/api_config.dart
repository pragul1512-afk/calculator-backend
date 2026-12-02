import 'package:flutter/foundation.dart';

/// Configuration helper for API endpoints.
/// Automatically handles IP differences between Web, Mobile Devices, and Render Cloud Deployment.
class ApiConfig {
  /// Live Render backend URL
  static const String liveProductionUrl = "https://calculator-app.onrender.com";

  /// Local Wi-Fi IP address of development PC (for local Wi-Fi testing)
  static const String localWifiUrl = "http://192.168.29.139:3000";

  static String get baseUrl {
    if (kIsWeb) {
      // Automatically uses current web origin domain on Render or localhost
      return Uri.base.origin;
    } else if (kReleaseMode) {
      // In Release APK, route requests to live Render cloud backend
      return liveProductionUrl;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      // In Debug mode over USB or Wi-Fi
      return localWifiUrl;
    } else {
      return "http://localhost:3000";
    }
  }
}
