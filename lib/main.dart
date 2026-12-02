// Import Flutter's Material Design widgets and classes.
import 'package:flutter/material.dart';

// Import the authentication controller used for login/session checking.
import 'controllers/auth_controller.dart';

// Import the global SnackBar key used to display SnackBars throughout the app.
import 'utils/snackbar_helper.dart';

// Import the calculator screen.
import 'views/calculator_view.dart';

// Import the login screen.
import 'views/login_view.dart';

// The main() function is the starting point of the Flutter application.
void main() {
  // Start the Flutter application by loading MyApp.
  runApp(const MyApp());
}

// MyApp is the root widget of the entire Flutter application.
class MyApp extends StatelessWidget {
  // Constructor for MyApp.
  const MyApp({super.key});

  // The build() method creates the application's UI structure.
  @override
  Widget build(BuildContext context) {

    // Create an object of AuthController to check the user's login status.
    final AuthController authController = AuthController();

    // MaterialApp provides the main configuration and navigation structure of the app.
    return MaterialApp(

      // Connect the global SnackBar key to the application.
      scaffoldMessengerKey: scaffoldMessengerKey,

      // Remove the DEBUG banner from the top-right corner of the application.
      debugShowCheckedModeBanner: false,

      // Set the application title.
      title: "MVC Calculator",

      // Define the theme and appearance of the application.
      theme: ThemeData(

        // Create the color scheme using Deep Purple as the main color.
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),

        // Enable Material 3 design components.
        useMaterial3: true,
      ),

      // FutureBuilder waits for the login status before deciding which page to display.
      home: FutureBuilder<bool>(

        // Call isLoggedIn() to check whether the user already has a valid session.
        future: authController.isLoggedIn(),

        // builder rebuilds the UI when the Future's state changes.
        builder: (context, snapshot) {

          // Check whether the login status is still being loaded.
          if (snapshot.connectionState == ConnectionState.waiting) {

            // Display a loading screen while checking the login status.
            return const Scaffold(
              body: Center(

                // Show a circular loading indicator.
                child: CircularProgressIndicator(),
              ),
            );
          }

          // Check whether the user is logged in.
          if (snapshot.hasData && snapshot.data == true) {

            // If logged in, open the Calculator screen directly.
            return const CalculatorView();
          }

          // If the user is not logged in, open the Login screen.
          return const LoginView();
        },
      ),
    );
  }
}