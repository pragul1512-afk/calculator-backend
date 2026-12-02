import 'package:flutter/foundation.dart';

/// Configuration helper for API endpoints.
/// Automatically handles IP differences between Web, Android Local Testing, and Render Cloud Deployment.
class ApiConfig {
  /// Set your live Render backend URL after deploying to Render.
  static const String liveProductionUrl = "https://calculator-app.onrender.com";

  /// Local Wi-Fi IP address of your development PC (from ipconfig).
  static const String localWifiUrl = "http://192.168.29.139:3000";

  static String get baseUrl {
    if (kIsWeb) {
      // Automatically uses current web domain (Render or localhost)
      return Uri.base.origin;
    } else if (kReleaseMode) {
      // In Release APK mode, try local Wi-Fi IP if Render URL is default template
      return localWifiUrl;
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      // Local Debug mode over USB (`adb reverse tcp:3000 tcp:3000`) or Wi-Fi
      return localWifiUrl;
    } else {
      return "http://localhost:3000";
    }
  }
}
