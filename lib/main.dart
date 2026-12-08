// import 'package:flutter/material.dart';
//
// import 'controllers/auth_controller.dart';
// import 'services/notification_service.dart';
// import 'utils/snackbar_helper.dart';
// import 'views/calculator_view.dart';
// import 'views/login_view.dart';
//
// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Start the Flutter application first.
//   runApp(const MyApp());
//
//   // Initialize Firebase and notifications after the UI starts.
//   try {
//     await NotificationService.initialize();
//   } catch (e) {
//     debugPrint('Notification initialization failed: $e');
//   }
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final AuthController authController = AuthController();
//
//     return MaterialApp(
//       scaffoldMessengerKey: scaffoldMessengerKey,
//       debugShowCheckedModeBanner: false,
//       title: "MVC Calculator",
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: Colors.deepPurple,
//         ),
//         useMaterial3: true,
//       ),
//       home: FutureBuilder<bool>(
//         future: authController.isLoggedIn(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Scaffold(
//               body: Center(
//                 child: CircularProgressIndicator(),
//               ),
//             );
//           }
//
//           if (snapshot.hasData && snapshot.data == true) {
//             return const CalculatorView();
//           }
//
//           return const LoginView();
//         },
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';

import 'controllers/auth_controller.dart';
import 'utils/snackbar_helper.dart';
import 'views/calculator_view.dart';
import 'views/login_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TEMPORARILY disabled to test whether Firebase is causing the white screen.
  // await NotificationService.initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = AuthController();

    return MaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      title: "MVC Calculator",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
      ),
      home: FutureBuilder<bool>(
        future: authController.isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (snapshot.hasData && snapshot.data == true) {
            return const CalculatorView();
          }

          return const LoginView();
        },
      ),
    );
  }
}