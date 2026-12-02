// Import Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Import the authentication controller for registration.
import '../controllers/auth_controller.dart';

// Import the register model.
import '../models/register_model.dart';

// Import the calculator screen after successful registration.
import 'calculator_view.dart';

// Create the RegisterView StatefulWidget.
class RegisterView extends StatefulWidget {

  // Constructor for RegisterView.
  const RegisterView({super.key});

  // Create the mutable state for RegisterView.
  @override
  State<RegisterView> createState() => _RegisterViewState();
}

// Create the state class for RegisterView.
class _RegisterViewState extends State<RegisterView> {

  // Controller used to read the username entered by the user.
  final TextEditingController usernameController = TextEditingController();

  // Controller used to read the email entered by the user.
  final TextEditingController emailController = TextEditingController();

  // Controller used to read the password entered by the user.
  final TextEditingController passwordController = TextEditingController();

  // Create an AuthController object to communicate with the backend.
  final AuthController authController = AuthController();

  // Store whether registration is currently in progress.
  bool isLoading = false;

  // Store whether the password should be hidden.
  bool obscurePassword = true;

  // Function to display a SnackBar message.
  void showSnackBar(
      String message, {

        // Indicates whether the message is an error.
        bool isError = false,

        // Indicates whether the message is a success message.
        bool isSuccess = false,
      }) {

    // Stop if the widget is no longer active.
    if (!mounted) return;

    // Remove any currently displayed SnackBar.
    ScaffoldMessenger.of(context).clearSnackBars();

    // Display a new SnackBar.
    ScaffoldMessenger.of(context).showSnackBar(

      // Create the SnackBar widget.
      SnackBar(

        // Display the message inside the SnackBar.
        content: Text(
          message,

          // Set the message text style.
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),

        // Set the SnackBar background color according to the message type.
        backgroundColor: isError

        // Use red when there is an error.
            ? Colors.red.shade700

        // Check whether the message is a success message.
            : isSuccess

        // Use green for success messages.
            ? Colors.green.shade700

        // Use deep purple for normal messages.
            : Colors.deepPurple,

        // Make the SnackBar appear as a floating message.
        behavior: SnackBarBehavior.floating,

        // Give the SnackBar rounded corners.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),

        // Keep the SnackBar visible for 3 seconds.
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // Function to register a new user.
  Future<void> register() async {

    // Get the username and remove extra spaces.
    final username = usernameController.text.trim();

    // Get the email and remove extra spaces.
    final email = emailController.text.trim();

    // Get the password entered by the user.
    final password = passwordController.text;

    // Check whether any required field is empty.
    if (username.isEmpty || email.isEmpty || password.isEmpty) {

      // Display an error message when a field is empty.
      showSnackBar(
        "Please fill in all fields",
        isError: true,
      );

      // Stop the registration process.
      return;
    }

    // Check whether the password contains at least 6 characters.
    if (password.length < 6) {

      // Display a password validation error.
      showSnackBar(
        "Password must be at least 6 characters long",
        isError: true,
      );

      // Stop the registration process.
      return;
    }

    // Update the UI before starting registration.
    setState(() {

      // Enable the loading state.
      isLoading = true;
    });

    // Start error handling for the registration request.
    try {

      // Create RegisterModel from input fields.
      final registerModel = RegisterModel(
        username: username,
        email: email,
        password: password,
      );

      // Send RegisterModel to the AuthController.
      await authController.register(registerModel);

      // Display a successful registration message.
      showSnackBar(
        "Account created successfully! Welcome $username!",
        isSuccess: true,
      );

      // Check whether the current widget is still active.
      if (mounted) {

        // Navigate to CalculatorView and remove previous screens.
        Navigator.pushAndRemoveUntil(

          // Use the current BuildContext.
          context,

          // Create a route for CalculatorView.
          MaterialPageRoute(
            builder: (context) => const CalculatorView(),
          ),

          // Return false to remove all previous routes.
              (route) => false,
        );
      }

      // Catch any error returned during registration.
    } catch (e) {

      // Update the loading state.
      setState(() {

        // Stop the loading indicator.
        isLoading = false;
      });

      // Remove "Exception: " from the error message.
      final errorMsg = e.toString().replaceFirst("Exception: ", "");

      // Display the registration error.
      showSnackBar(
        errorMsg,
        isError: true,
      );
    }
  }

  // Build the registration screen UI.
  @override
  Widget build(BuildContext context) {

    // Return the main Scaffold structure.
    return Scaffold(

      // Create the top AppBar.
      appBar: AppBar(

        // Display the AppBar title.
        title: const Text("Create Account"),
      ),

      // Center the registration form.
      body: Center(
        child: SingleChildScrollView(

          // Add 24 pixels of padding around the form.
          padding: const EdgeInsets.all(24.0),

          // Arrange all widgets vertically.
          child: Column(

            // Center the widgets vertically.
            mainAxisAlignment: MainAxisAlignment.center,

            // Stretch the widgets horizontally.
            crossAxisAlignment: CrossAxisAlignment.stretch,

            // Store all registration widgets.
            children: [

              // Display the person-add icon.
              const Icon(
                Icons.person_add,

                // Set the icon size.
                size: 80,

                // Set the icon color.
                color: Colors.deepPurple,
              ),

              // Add 16 pixels of vertical space.
              const SizedBox(height: 16),

              // Display the Create Account heading.
              const Text(
                "Create Account",

                // Center the heading text.
                textAlign: TextAlign.center,

                // Set the heading text style.
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Add 8 pixels of vertical space.
              const SizedBox(height: 8),

              // Display the registration description.
              const Text(
                "Register to save and view your personal calculation history",

                // Center the description.
                textAlign: TextAlign.center,

                // Set the description text color.
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),

              // Add 32 pixels of vertical space.
              const SizedBox(height: 32),

              // Text field for entering username.
              TextField(

                // Connect the field with usernameController.
                controller: usernameController,

                // Configure the username input field.
                decoration: const InputDecoration(

                  // Display the field label.
                  labelText: "Username",

                  // Display person icon.
                  prefixIcon: Icon(Icons.person),

                  // Add an outline around the field.
                  border: OutlineInputBorder(),
                ),
              ),

              // Add 16 pixels of vertical space.
              const SizedBox(height: 16),

              // Text field for entering email address.
              TextField(

                // Connect the field with emailController.
                controller: emailController,

                // Display an email-friendly keyboard.
                keyboardType: TextInputType.emailAddress,

                // Configure the email input field.
                decoration: const InputDecoration(

                  // Display the field label.
                  labelText: "Email Address",

                  // Display email icon.
                  prefixIcon: Icon(Icons.email),

                  // Add an outline around the field.
                  border: OutlineInputBorder(),
                ),
              ),

              // Add 16 pixels of vertical space.
              const SizedBox(height: 16),

              // Text field for entering password.
              TextField(

                // Connect the field with passwordController.
                controller: passwordController,

                // Hide or show the password.
                obscureText: obscurePassword,

                // Configure the password input field.
                decoration: InputDecoration(

                  // Display the password label.
                  labelText: "Password",

                  // Display lock icon.
                  prefixIcon: const Icon(Icons.lock),

                  // Create a button to show or hide the password.
                  suffixIcon: IconButton(

                    // Change the icon based on password visibility.
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),

                    // Execute when the visibility icon is pressed.
                    onPressed: () {

                      // Update the password visibility.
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

              // Create the REGISTER button.
              ElevatedButton(

                // Disable the button while registration is running.
                onPressed: isLoading ? null : register,

                // Configure the button appearance.
                style: ElevatedButton.styleFrom(

                  // Add vertical padding inside the button.
                  padding: const EdgeInsets.symmetric(vertical: 16),

                  // Set the button background color.
                  backgroundColor: Colors.deepPurple,

                  // Set text and icon color to white.
                  foregroundColor: Colors.white,
                ),

                // Show loading indicator or REGISTER text.
                child: isLoading

                // Display loading indicator during registration.
                    ? const SizedBox(
                  height: 20,
                  width: 20,

                  // Create a circular progress indicator.
                  child: CircularProgressIndicator(

                    // Set the thickness of the progress indicator.
                    strokeWidth: 2,

                    // Set the progress indicator color.
                    color: Colors.white,
                  ),
                )

                // Display REGISTER when not loading.
                    : const Text(
                  "REGISTER",

                  // Set the REGISTER text size.
                  style: TextStyle(fontSize: 18),
                ),
              ),

              // Add 16 pixels of vertical space.
              const SizedBox(height: 16),

              // Create a row for the existing-account message.
              Row(

                // Center the row contents horizontally.
                mainAxisAlignment: MainAxisAlignment.center,

                // Store the message and Login link.
                children: [

                  // Display the existing-account message.
                  const Text("Already have an account? "),

                  // Make the Login text clickable.
                  GestureDetector(

                    // Execute when Login is tapped.
                    onTap: () {

                      // Return to the previous LoginView.
                      Navigator.pop(context);
                    },

                    // Display the Login text.
                    child: const Text(
                      "Login",

                      // Style the Login text.
                      style: TextStyle(

                        // Set the text color to deep purple.
                        color: Colors.deepPurple,

                        // Make the Login text bold.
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