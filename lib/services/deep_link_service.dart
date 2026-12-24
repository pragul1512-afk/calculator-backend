import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

class DeepLinkService {
  static final AppLinks _appLinks = AppLinks();
  static StreamSubscription<Uri>? _subscription;

  static void initialize(GlobalKey<NavigatorState> navigatorKey) {
    _subscription = _appLinks.uriLinkStream.listen((uri) {
      if (uri.scheme != 'mvc-calculator') return;
      if (uri.host == 'payment-success') navigatorKey.currentState?.pushNamed('/payment-success');
      if (uri.host == 'payment-cancel') navigatorKey.currentState?.pushNamed('/payment-cancel');
    }, onError: (e) => debugPrint('Deep link error: $e'));
  }

  static void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}
