import 'package:flutter/material.dart';
import 'controllers/auth_controller.dart';
import 'utils/snackbar_helper.dart';
import 'views/calculator_view.dart';
import 'views/login_view.dart';
import 'views/payment_success_view.dart';
import 'views/payment_cancel_view.dart';
import 'services/deep_link_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    DeepLinkService.initialize(navigatorKey);
  }

  @override
  void dispose() {
    DeepLinkService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = AuthController();
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      title: 'MVC Calculator',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple), useMaterial3: true),
      routes: {
        '/payment-success': (_) => const PaymentSuccessView(),
        '/payment-cancel': (_) => const PaymentCancelView(),
      },
      home: FutureBuilder<bool>(
        future: authController.isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
          return snapshot.data == true ? const CalculatorView() : const LoginView();
        },
      ),
    );
  }
}
