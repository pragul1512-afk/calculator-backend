// Import Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Import the authentication controller for login operations.
import '../controllers/auth_controller.dart';

// Import the login model.
import '../models/login_model.dart';

// Import the common SnackBar helper function.
import '../utils/snackbar_helper.dart';

// Import the calculator screen.
import 'calculator_view.dart';

// Import the registration screen.
import 'register_view.dart';

// Create the LoginView StatefulWidget.
class LoginView extends StatefulWidget {

  // Constructor for LoginView.
  const LoginView({super.key});

  // Create the mutable state for LoginView.
  @override
  State<LoginView> createState() => _LoginViewState();
}

// Create the state class for LoginView.
class _LoginViewState extends State<LoginView> {

  // Controller used to read the email or username entered by the user.
  final TextEditingController emailController = TextEditingController();

  // Controller used to read the password entered by the user.
  final TextEditingController passwordController = TextEditingController();

  // Create an AuthController object to communicate with the authentication backend.
  final AuthController authController = AuthController();

  // Store whether the login operation is currently in progress.
  bool isLoading = false;

  // Store whether the password should be hidden.
  bool obscurePassword = true;

  // Function to handle the login process.
  Future<void> login() async {

    // Get the email or username and remove unnecessary spaces.
    final email = emailController.text.trim();

    // Get the password entered by the user.
    final password = passwordController.text;

    // Check whether email/username or password is empty.
    if (email.isEmpty || password.isEmpty) {

      // Display an error SnackBar if any field is empty.
      showAppSnackBar(
        "Please enter email/username and password",
        isError: true,
      );

      // Stop the login process.
      return;
    }

    // Update the UI before starting the login request.
    setState(() {

      // Set loading state to true.
      isLoading = true;
    });

    // Start error handling for the login request.
    try {

      // Create LoginModel from input fields.
      final loginModel = LoginModel(
        emailOrUsername: email,
        password: password,
      );

      // Send LoginModel to the AuthController.
      await authController.login(loginModel);

      // Check whether the current widget is still active.
      if (mounted) {

        // Navigate to the CalculatorView after successful login.
        Navigator.pushReplacement(

          // Use the current BuildContext.
          context,

          // Create a route for CalculatorView.
          MaterialPageRoute(
            builder: (context) => const CalculatorView(),
          ),
        );
      }

      // Display a successful login message.
      showAppSnackBar(
        "Login successful! Welcome back.",
        isSuccess: true,
      );

      // Catch any error returned during login.
    } catch (e) {

      // Update the loading state.
      setState(() {

        // Stop the loading indicator.
        isLoading = false;
      });

      // Remove "Exception: " from the error message.
      final errorMsg = e.toString().replaceFirst("Exception: ", "");

      // Display the error message using the SnackBar.
      showAppSnackBar(
        errorMsg,
        isError: true,
      );
    }
  }

  // Build the login screen UI.
  @override
  Widget build(BuildContext context) {

    // Return the main Scaffold structure.
    return Scaffold(

      // Create the top AppBar.
      appBar: AppBar(

        // Display the title in the AppBar.
        title: const Text("Calculator Login"),

        // Center the AppBar title.
        centerTitle: true,
      ),

      // Center the login form on the screen.
      body: Center(
        child: SingleChildScrollView(

          // Add 24 pixels of padding around the form.
          padding: const EdgeInsets.all(24.0),

          // Arrange all login widgets vertically.
          child: Column(

            // Center the widgets vertically.
            mainAxisAlignment: MainAxisAlignment.center,

            // Stretch widgets horizontally to available width.
            crossAxisAlignment: CrossAxisAlignment.stretch,

            // Store all widgets in the login form.
            children: [

              // Display calculator icon.
              const Icon(
                Icons.calculate,

                // Set icon size to 80 pixels.
                size: 80,

                // Set icon color to deep purple.
                color: Colors.deepPurple,
              ),

              // Add 16 pixels of vertical space.
              const SizedBox(height: 16),

              // Display the Welcome Back heading.
              const Text(
                "Welcome Back",

                // Center the heading text.
                textAlign: TextAlign.center,

                // Set heading text style.
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Add 8 pixels of vertical space.
              const SizedBox(height: 8),

              // Display the login description.
              const Text(
                "Log in to access your personal calculator history",

                // Center the description text.
                textAlign: TextAlign.center,

                // Set the description text color to grey.
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),

              // Add 32 pixels of vertical space.
              const SizedBox(height: 32),

              // Text field for email or username.
              TextField(

                // Connect the text field to emailController.
                controller: emailController,

                // Configure the appearance of the text field.
                decoration: const InputDecoration(

                  // Display the field label.
                  labelText: "Email or Username",

                  // Display person icon before the input.
                  prefixIcon: Icon(Icons.person),

                  // Add an outline around the field.
                  border: OutlineInputBorder(),
                ),
              ),

              // Add 16 pixels of vertical space.
              const SizedBox(height: 16),

              // Text field for password.
              TextField(

                // Connect the text field to passwordController.
                controller: passwordController,

                // Hide or show the password based on obscurePassword.
                obscureText: obscurePassword,

                // Configure the password field.
                decoration: InputDecoration(

                  // Display the password label.
                  labelText: "Password",

                  // Display a lock icon before the password field.
                  prefixIcon: const Icon(Icons.lock),

                  // Display a button to show or hide the password.
                  suffixIcon: IconButton(

                    // Change the icon depending on password visibility.
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),

                    // Execute when the visibility button is pressed.
                    onPressed: () {

                      // Update the password visibility state.
                      setState(() {

                        // Toggle between hidden and visible password.
                        obscurePassword = !obscurePassword;
                      });
                    },
                  ),

                  // Add an outline around the password field.
                  border: const OutlineInputBorder(),
                ),
              ),

              // Add 24 pixels of vertical space.
              const SizedBox(height: 24),

              // Create the LOGIN button.
              ElevatedButton(

                // Disable the button while login is in progress.
                onPressed: isLoading ? null : login,

                // Configure the appearance of the login button.
                style: ElevatedButton.styleFrom(

                  // Add vertical padding inside the button.
                  padding: const EdgeInsets.symmetric(vertical: 16),

                  // Set the button background color.
                  backgroundColor: Colors.deepPurple,

                  // Set the button text/icon color to white.
                  foregroundColor: Colors.white,
                ),

                // Display loading indicator or LOGIN text.
                child: isLoading

                // Show a loading indicator while logging in.
                    ? const SizedBox(
                  height: 20,
                  width: 20,

                  // Display a circular progress indicator.
                  child: CircularProgressIndicator(

                    // Set the thickness of the loading indicator.
                    strokeWidth: 2,

                    // Set the loading indicator color to white.
                    color: Colors.white,
                  ),
                )

                // Display LOGIN when not loading.
                    : const Text(
                  "LOGIN",

                  // Set the LOGIN text size.
                  style: TextStyle(fontSize: 18),
                ),
              ),

              // Add 16 pixels of vertical space.
              const SizedBox(height: 16),

              // Create a row containing registration information.
              Row(

                // Center the contents horizontally.
                mainAxisAlignment: MainAxisAlignment.center,

                // Store the account message and Register button.
                children: [

                  // Display the account message.
                  const Text("Don't have an account? "),

                  // Make the Register text clickable.
                  GestureDetector(

                    // Execute when Register is tapped.
                    onTap: () {

                      // Navigate to the RegisterView.
                      Navigator.push(

                        // Use the current BuildContext.
                        context,

                        // Create a route for RegisterView.
                        MaterialPageRoute(

                          // Build the RegisterView.
                          builder: (context) => const RegisterView(),
                        ),
                      );
                    },

                    // Display the Register text.
                    child: const Text(
                      "Register",

                      // Style the Register text.
                      style: TextStyle(

                        // Set the text color to deep purple.
                        color: Colors.deepPurple,

                        // Make the text bold.
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}