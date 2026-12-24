import 'package:flutter/foundation.dart';
class ApiConfig {
  static const String liveProductionUrl = 'https://calculator-backend-mhmd.onrender.com';
  static const String localWifiUrl = 'http://192.168.29.139:3000';
  static const String localDesktopUrl = 'http://localhost:3000';
  static String get baseUrl {
    if (kIsWeb) return liveProductionUrl;
    if (kReleaseMode) return liveProductionUrl;
    if (defaultTargetPlatform == TargetPlatform.android) return localWifiUrl;
    return localDesktopUrl;
  }
}
