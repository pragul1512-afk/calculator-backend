// Import Flutter Material Design widgets and classes.
import 'package:flutter/material.dart';

// Create a global key to control the ScaffoldMessenger from anywhere in the app.
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
// Initialize the GlobalKey for ScaffoldMessengerState.
GlobalKey<ScaffoldMessengerState>();

// Create a reusable function to display a SnackBar message.
void showAppSnackBar(
    // The message that will be displayed inside the SnackBar.
    String message,

    // Indicates whether the message is an error message.
        {bool isError = false,

      // Indicates whether the message is a success message.
      bool isSuccess = false}) {

  // Remove any currently displayed SnackBar before showing a new one.
  scaffoldMessengerKey.currentState?.clearSnackBars();

  // Display a new SnackBar using the global ScaffoldMessenger.
  scaffoldMessengerKey.currentState?.showSnackBar(

    // Create the SnackBar widget.
    SnackBar(

      // Set the content of the SnackBar.
      content: Text(

        // Display the message received by the function.
        message,

        // Set the style of the SnackBar text.
        style: const TextStyle(

          // Set the text size to 16 pixels.
          fontSize: 16,

          // Set the text thickness to medium.
          fontWeight: FontWeight.w500,

          // Set the text color to white.
          color: Colors.white,
        ),
      ),

      // Set the SnackBar background color based on the message type.
      backgroundColor: isError

      // If isError is true, use dark red color.
          ? Colors.red.shade700

      // If isError is false, check whether isSuccess is true.
          : isSuccess

      // If isSuccess is true, use dark green color.
          ? Colors.green.shade700

      // If both are false, use deep purple color.
          : Colors.deepPurple,

      // Make the SnackBar appear as a floating message.
      behavior: SnackBarBehavior.floating,

      // Add 16 pixels of margin around the SnackBar.
      margin: const EdgeInsets.all(16),

      // Give the SnackBar rounded corners.
      shape: RoundedRectangleBorder(

        // Set the corner radius to 10 pixels.
        borderRadius: BorderRadius.circular(10),
      ),

      // Keep the SnackBar visible for 4 seconds.
      duration: const Duration(seconds: 4),
    ),
  );
}