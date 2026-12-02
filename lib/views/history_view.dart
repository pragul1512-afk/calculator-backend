// Import Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Import the calculator controller to communicate with the backend.
import '../controllers/calculator_controller.dart';

// Import the HistoryModel used to represent history records.
import '../models/history_model.dart';

// Create the HistoryView StatefulWidget.
class HistoryView extends StatefulWidget {

  // Store the CalculatorController received from the previous screen.
  final CalculatorController calculatorController;

  // Constructor for HistoryView.
  const HistoryView({
    // Key used to identify this widget.
    super.key,

    // Require the CalculatorController when creating this screen.
    required this.calculatorController,
  });

  // Create the mutable state for HistoryView.
  @override
  State<HistoryView> createState() => _HistoryViewState();
}

// Create the state class for HistoryView.
class _HistoryViewState extends State<HistoryView> {

  // Store all calculation history records.
  List<HistoryModel> history = [];

  // Track whether history data is currently loading.
  bool isLoading = true;

  // Called when the HistoryView is first created.
  @override
  void initState() {

    // Call the parent class initState method.
    super.initState();

    // Load calculation history from the backend.
    loadHistory();
  }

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

      // Create the SnackBar.
      SnackBar(

        // Set the SnackBar message.
        content: Text(
          message,

          // Set the text style.
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),

        // Select the background color based on the message type.
        backgroundColor: isError

        // Use red for error messages.
            ? Colors.red.shade700

        // Check whether the message is a success message.
            : isSuccess

        // Use green for success messages.
            ? Colors.green.shade700

        // Use deep purple for normal messages.
            : Colors.deepPurple,

        // Make the SnackBar float above the bottom.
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

  // Function to load calculation history from the backend.
  Future<void> loadHistory() async {

    // Start error handling for loading history.
    try {

      // Call getHistory() from the CalculatorController.
      final data = await widget.calculatorController.getHistory();

      // Update the UI with the received history.
      setState(() {

        // Store the received history records.
        history = data;

        // Stop showing the loading indicator.
        isLoading = false;
      });

      // Catch any error from the backend.
    } catch (e) {

      // Update the loading state.
      setState(() {

        // Stop showing the loading indicator.
        isLoading = false;
      });

      // Remove "Exception: " from the error message.
      final errorMsg = e.toString().replaceFirst("Exception: ", "");

      // Display the error using a red SnackBar.
      showSnackBar(
        "Error loading history: $errorMsg",
        isError: true,
      );
    }
  }

  // Function to format numbers before displaying them.
  String formatNumber(double number) {

    // Check whether the number is a whole number.
    if (number % 1 == 0) {

      // Convert the double to an integer and then to String.
      return number.toInt().toString();
    }

    // Return the decimal number as a String.
    return number.toString();
  }

  // Function to edit an existing history record.
  Future<void> editHistory(HistoryModel item) async {

    // Create a controller for the first number input.
    final firstController = TextEditingController(
      // Display the existing first number.
      text: formatNumber(item.num1),
    );

    // Create a controller for the second number input.
    final secondController = TextEditingController(
      // Display the existing second number.
      text: formatNumber(item.num2),
    );

    // Store the operator selected for editing.
    String selectedOperator = item.operator;

    // Display the edit dialog box.
    await showDialog(
      context: context,

      // Build the dialog.
      builder: (context) {

        // StatefulBuilder allows the dialog UI to update independently.
        return StatefulBuilder(

          // Build the contents of the dialog.
          builder: (context, setDialogState) {

            // Create the AlertDialog.
            return AlertDialog(

              // Set the dialog title.
              title: const Text("Edit Calculation"),

              // Set the main content of the dialog.
              content: Column(

                // Make the column use only the required vertical space.
                mainAxisSize: MainAxisSize.min,

                // Store the input fields and dropdown.
                children: [

                  // Text field for editing the first number.
                  TextField(

                    // Connect the first text field to its controller.
                    controller: firstController,

                    // Display a numeric keyboard with decimal support.
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),

                    // Configure the input field.
                    decoration: const InputDecoration(
                      labelText: "First Number",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  // Add 15 pixels of vertical space.
                  const SizedBox(height: 15),

                  // Text field for editing the second number.
                  TextField(

                    // Connect the second text field to its controller.
                    controller: secondController,

                    // Display a numeric keyboard with decimal support.
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),

                    // Configure the input field.
                    decoration: const InputDecoration(
                      labelText: "Second Number",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  // Add 15 pixels of vertical space.
                  const SizedBox(height: 15),

                  // Dropdown for selecting the calculation operator.
                  DropdownButtonFormField<String>(

                    // Set the currently selected operator.
                    initialValue: selectedOperator,

                    // Configure the dropdown appearance.
                    decoration: const InputDecoration(
                      labelText: "Operator",
                      border: OutlineInputBorder(),
                    ),

                    // Provide the available operators.
                    items: const [

                      // Addition operator.
                      DropdownMenuItem(
                        value: "+",
                        child: Text("+"),
                      ),

                      // Subtraction operator.
                      DropdownMenuItem(
                        value: "-",
                        child: Text("-"),
                      ),

                      // Multiplication operator.
                      DropdownMenuItem(
                        value: "*",
                        child: Text("*"),
                      ),

                      // Division operator.
                      DropdownMenuItem(
                        value: "/",
                        child: Text("/"),
                      ),
                    ],

                    // Execute when the user selects another operator.
                    onChanged: (value) {

                      // Update the dialog state.
                      setDialogState(() {

                        // Store the newly selected operator.
                        selectedOperator = value!;
                      });
                    },
                  ),
                ],
              ),

              // Add buttons at the bottom of the dialog.
              actions: [

                // Cancel button.
                TextButton(

                  // Close the dialog without saving changes.
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  // Display the Cancel text.
                  child: const Text("Cancel"),
                ),

                // Update button.
                ElevatedButton(

                  // Execute when the Update button is pressed.
                  onPressed: () async {

                    // Convert the first input to a double.
                    final num1 = double.tryParse(firstController.text);

                    // Convert the second input to a double.
                    final num2 = double.tryParse(secondController.text);

                    // Check whether either number is invalid.
                    if (num1 == null || num2 == null) {

                      // Display an error message.
                      showSnackBar(
                        "Enter valid numbers",
                        isError: true,
                      );

                      // Stop the update process.
                      return;
                    }

                    // Start error handling for the update operation.
                    try {

                      // Send the updated calculation to the backend.
                      await widget.calculatorController.updateHistory(
                        item.id,
                        num1,
                        num2,
                        selectedOperator,
                      );

                      // Check whether the dialog context is still active.
                      if (context.mounted) {

                        // Close the edit dialog.
                        Navigator.pop(context);
                      }

                      // Reload the history after updating.
                      await loadHistory();

                      // Display a success message.
                      showSnackBar(
                        "Calculation history updated successfully!",
                        isSuccess: true,
                      );

                      // Catch any update error.
                    } catch (e) {

                      // Remove "Exception: " from the error message.
                      final errorMsg =
                      e.toString().replaceFirst("Exception: ", "");

                      // Display the update error.
                      showSnackBar(
                        "Update failed: $errorMsg",
                        isError: true,
                      );
                    }
                  },

                  // Display the Update button text.
                  child: const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Function to delete a history record.
  Future<void> deleteHistory(HistoryModel item) async {

    // Display a confirmation dialog before deleting.
    final confirm = await showDialog<bool>(
      context: context,

      // Build the confirmation dialog.
      builder: (context) {

        // Create the AlertDialog.
        return AlertDialog(

          // Set the dialog title.
          title: const Text("Delete History"),

          // Display the confirmation message.
          content: const Text(
            "Are you sure you want to delete this calculation?",
          ),

          // Add Cancel and Delete buttons.
          actions: [

            // Cancel button.
            TextButton(

              // Close the dialog and return false.
              onPressed: () {
                Navigator.pop(context, false);
              },

              // Display Cancel text.
              child: const Text("Cancel"),
            ),

            // Delete button.
            ElevatedButton(

              // Close the dialog and return true.
              onPressed: () {
                Navigator.pop(context, true);
              },

              // Display Delete text.
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    // Check whether the user confirmed the deletion.
    if (confirm != true) {

      // Stop the delete operation if the user selected Cancel.
      return;
    }

    // Start error handling for the delete operation.
    try {

      // Send the history ID to the backend for deletion.
      await widget.calculatorController.deleteHistory(item.id);

      // Reload the history after deletion.
      await loadHistory();

      // Display a success message.
      showSnackBar(
        "Calculation deleted from history!",
        isSuccess: true,
      );

      // Catch any delete error.
    } catch (e) {

      // Remove "Exception: " from the error message.
      final errorMsg = e.toString().replaceFirst("Exception: ", "");

      // Display the delete error.
      showSnackBar(
        "Delete failed: $errorMsg",
        isError: true,
      );
    }
  }

  // Build the HistoryView user interface.
  @override
  Widget build(BuildContext context) {

    // Return the main Scaffold.
    return Scaffold(

      // Create the top AppBar.
      appBar: AppBar(

        // Display the screen title.
        title: const Text("Calculation History"),
      ),

      // Display different content depending on the loading and history state.
      body: isLoading

      // Show a loading indicator while history is being loaded.
          ? const Center(
        child: CircularProgressIndicator(),
      )

      // If history is empty, display a message.
          : history.isEmpty

      // Center the "No calculation history" message.
          ? const Center(
        child: Text(
          "No calculation history",

          // Set the message text style.
          style: TextStyle(
            fontSize: 20,
          ),
        ),
      )

      // If history exists, display it in a scrollable list.
          : ListView.builder(

        // Set the number of list items.
        itemCount: history.length,

        // Build each history item.
        itemBuilder: (context, index) {

          // Get the history record at the current index.
          final item = history[index];

          // Display each history record inside a Card.
          return Card(

            // Add 8 pixels of margin around the card.
            margin: const EdgeInsets.all(8),

            // Create the content of the card.
            child: ListTile(

              // Display calculator icon on the left side.
              leading: const Icon(
                Icons.calculate,
              ),

              // Display the calculation expression.
              title: Text(
                "${formatNumber(item.num1)} ${item.operator} ${formatNumber(item.num2)}",

                // Set the calculation text style.
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Display the calculation result.
              subtitle: Text(
                "= ${formatNumber(item.result)}",

                // Set the result text style.
                style: const TextStyle(
                  fontSize: 18,
                ),
              ),

              // Display Edit and Delete buttons on the right.
              trailing: Row(

                // Use only the required horizontal space.
                mainAxisSize: MainAxisSize.min,

                // Store the Edit and Delete buttons.
                children: [

                  // Edit history button.
                  IconButton(

                    // Display edit icon.
                    icon: const Icon(Icons.edit),

                    // Open the edit dialog when pressed.
                    onPressed: () {
                      editHistory(item);
                    },
                  ),

                  // Delete history button.
                  IconButton(

                    // Display delete icon.
                    icon: const Icon(Icons.delete),

                    // Start delete process when pressed.
                    onPressed: () {
                      deleteHistory(item);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}