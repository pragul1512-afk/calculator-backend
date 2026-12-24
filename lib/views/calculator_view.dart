// Import Flutter Material Design widgets.
import 'package:flutter/material.dart';

// Import the authentication controller.
import '../controllers/auth_controller.dart';

// Import the calculator controller.
import '../controllers/calculator_controller.dart';

// Import the history screen.
import 'history_view.dart';
import 'messages_view.dart';
import '../services/subscription_service.dart';
import 'plans_view.dart';

// Import the login screen.
import 'login_view.dart';

// Create the CalculatorView StatefulWidget.
class CalculatorView extends StatefulWidget {

  // Constructor for CalculatorView.
  const CalculatorView({super.key});

  // Create the mutable state for CalculatorView.
  @override
  State<CalculatorView> createState() => _CalculatorViewState();
}

// Create the state class for CalculatorView.
class _CalculatorViewState extends State<CalculatorView> {

  // Controller used to read and manage the first number input.
  final TextEditingController firstController = TextEditingController();

  // Controller used to read and manage the second number input.
  final TextEditingController secondController = TextEditingController();

  // Create an object of CalculatorController to communicate with the backend.
  final CalculatorController calculatorController = CalculatorController();

  // Create an object of AuthController to manage login and logout.
  final AuthController authController = AuthController();

  // Store the calculation result.
  String result = "0";

  // Store whether a calculation is currently in progress.
  bool isLoading = false;

  // Store the logged-in user's username.
  String? username;

  String role = 'user';

  final SubscriptionService subscriptionService = SubscriptionService();
  String currentPlan = 'free';
  bool subscriptionActive = false;

  // Called when the CalculatorView is first created.
  @override
  void initState() {

    // Call the parent class initState method.
    super.initState();

    // Load the logged-in user's username.
    loadUser();
    loadSubscription();
  }

  Future<void> loadSubscription() async {
    try {
      final data = await subscriptionService.getSubscription();
      if (!mounted) return;
      setState(() {
        currentPlan = data['plan']?.toString().toLowerCase() ?? 'free';
        subscriptionActive = data['active'] == true;
      });
    } catch (e) {
      debugPrint('SUBSCRIPTION LOAD ERROR: $e');
    }
  }

  void openPlans() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlansView()),
    ).then((_) => loadSubscription());
  }

  Widget buildSubscriptionCard() {
    final name = currentPlan == 'basic'
        ? 'Basic Plan'
        : currentPlan == 'pro'
            ? 'Pro Plan'
            : 'Free Plan';
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: ListTile(
        leading: Icon(
          subscriptionActive ? Icons.workspace_premium : Icons.lock_outline,
          color: Colors.deepPurple,
          size: 32,
        ),
        title: const Text('Current Subscription'),
        subtitle: Text(subscriptionActive ? '$name • Active' : name),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: openPlans,
      ),
    );
  }

  // Function to display a SnackBar message.
  void showSnackBar(
      String message, {
        // Indicates whether the message is an error.
        bool isError = false,

        // Indicates whether the message is a success message.
        bool isSuccess = false,
      }) {

    // Stop if the widget is no longer mounted.
    if (!mounted) return;

    // Remove any currently displayed SnackBar.
    ScaffoldMessenger.of(context).clearSnackBars();

    // Display a new SnackBar.
    ScaffoldMessenger.of(context).showSnackBar(

      // Create the SnackBar.
      SnackBar(

        // Set the message displayed inside the SnackBar.
        content: Text(
          message,

          // Set the text style.
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),

        // Select the background color according to the message type.
        backgroundColor: isError

        // Display red for an error.
            ? Colors.red.shade700

        // Check whether the message is a success message.
            : isSuccess

        // Display green for success.
            ? Colors.green.shade700

        // Display purple for a normal message.
            : Colors.deepPurple,

        // Make the SnackBar floating.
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

  // Function to load the username of the logged-in user.
  Future<void> loadUser() async {

    // Get the username saved in local storage.
    final name = await authController.getUsername();
    final userRole = await authController.getRole();

    // Check whether the widget is still active and username exists.
    if (mounted && name != null) {

      // Update the UI with the username.
      setState(() {
        username = name;
        role = userRole;
      });
    }
  }

  // Function to log out the current user.
  Future<void> logout() async {

    // Remove the saved login session.
    await authController.logout();

    // Show logout message.
    showSnackBar(
      "Logged out successfully",
      isSuccess: false,
    );

    // Check whether the widget is still active.
    if (mounted) {

      // Navigate to LoginView and remove all previous screens.
      Navigator.pushAndRemoveUntil(

        // Use the current BuildContext.
        context,

        // Create and open the LoginView.
        MaterialPageRoute(
          builder: (context) => const LoginView(),
        ),

        // Return false to remove all previous routes.
            (route) => false,
      );
    }
  }

  // Function to format a number before displaying it.
  String formatNumber(double number) {

    // Check whether the number is a whole number.
    if (number % 1 == 0) {

      // Convert the number to an integer and then to a String.
      return number.toInt().toString();
    }

    // Return the decimal number as a String.
    return number.toString();
  }

  // Function to perform a calculation using the selected operator.
  Future<void> calculate(String operator) async {

    // Convert the first input text into a double.
    final double? num1 = double.tryParse(firstController.text);

    // Convert the second input text into a double.
    final double? num2 = double.tryParse(secondController.text);

    // Check whether either input is invalid.
    if (num1 == null || num2 == null) {

      // Update the result message.
      setState(() {
        result = "Enter two numbers";
      });

      // Show an error SnackBar.
      showSnackBar(
        "Please enter two valid numbers",
        isError: true,
      );

      // Stop the function.
      return;
    }

    // Update the UI before starting the calculation.
    setState(() {

      // Indicate that calculation is in progress.
      isLoading = true;

      // Display a loading message.
      result = "Calculating...";
    });

    // Start error handling for the backend calculation.
    try {

      // Send the numbers and operator to the CalculatorController.
      final answer = await calculatorController.calculate(
        num1,
        num2,
        operator,
      );

      // Format the answer for displaying.
      final formattedAnswer = formatNumber(answer);

      // Update the UI with the calculation result.
      setState(() {

        // Stop the loading indicator.
        isLoading = false;

        // Display the formatted result.
        result = formattedAnswer;
      });

      // Show a success SnackBar with the calculation details.
      showSnackBar(
        "Calculation saved: ${formatNumber(num1)} $operator ${formatNumber(num2)} = $formattedAnswer",
        isSuccess: true,
      );

      // Catch any error returned by the backend or controller.
    } catch (e) {

      // Update the UI with the error message.
      setState(() {

        // Stop the loading indicator.
        isLoading = false;

        // Remove "Exception: " from the error message.
        result = e.toString().replaceFirst("Exception: ", "");
      });

      // Store the cleaned error message.
      final errorMsg = e.toString().replaceFirst("Exception: ", "");

      // Display the calculation error using a red SnackBar.
      showSnackBar(
        "Calculation Error: $errorMsg",
        isError: true,
      );
    }
  }

  // Build the user interface of the calculator screen.
  void openHistory() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryView(calculatorController: calculatorController)));
  }

  void openMessages() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesView()));
  }

  void showMoreMenu() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(padding: EdgeInsets.all(16), child: Text('More Options', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))),
          ListTile(leading: const Icon(Icons.history), title: const Text('History'), onTap: () { Navigator.pop(sheetContext); openHistory(); }),
          ListTile(leading: const Icon(Icons.notifications), title: const Text('Messages'), onTap: () { Navigator.pop(sheetContext); openMessages(); }),
          ListTile(leading: const Icon(Icons.workspace_premium), title: const Text('Plans'), onTap: () { Navigator.pop(sheetContext); openPlans(); }),
          ListTile(leading: const Icon(Icons.logout), title: const Text('Logout'), onTap: () { Navigator.pop(sheetContext); logout(); }),
          const SizedBox(height: 12),
        ]),
      ),
    );
  }

  void openPlans() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const PlansView())).then((_) => loadSubscription());
  }

  @override
  Widget build(BuildContext context) {

    // Return the main Scaffold structure.
    return Scaffold(

      // Create the top AppBar.
      appBar: AppBar(

        // Display username if available, otherwise display "MVC Calculator".
        title: Text(
          username != null
              ? "Calculator ($username)"
              : "MVC Calculator",
        ),

        // Add buttons to the right side of the AppBar.
        actions: [

          // History button.
          IconButton(

            // Display the history icon.
            icon: const Icon(Icons.history),

            // Show tooltip when the user holds the button.
            tooltip: "History",

            // Execute this function when the history button is pressed.
            onPressed: () {

              // Navigate to the HistoryView.
              Navigator.push(
                context,

                // Create a route to HistoryView.
                MaterialPageRoute(

                  // Pass the calculator controller to HistoryView.
                  builder: (context) => HistoryView(
                    calculatorController: calculatorController,
                  ),
                ),
              );
            },
          ),

          // Messages button. Every authenticated user can view admin messages.
          IconButton(
            icon: const Icon(Icons.notifications),
            tooltip: "Messages",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MessagesView(),
                ),
              );
            },
          ),

          // Logout button.
          IconButton(

            // Display the logout icon.
            icon: const Icon(Icons.logout),

            // Show tooltip when the user holds the button.
            tooltip: "Logout",

            // Call the logout function when pressed.
            onPressed: logout,
          ),
        ],
      ),

      // Create the main body of the calculator.
      body: Column(children: [buildSubscriptionCard(), Expanded(child: Padding(

        // Add 20 pixels of space around the body.
        padding: const EdgeInsets.all(20),

        // Arrange the widgets vertically.
        child: Column(

          // Place the widgets in the center vertically.
          mainAxisAlignment: MainAxisAlignment.center,

          // Store all widgets inside the column.
          children: [

            // Text field for entering the first number.
            TextField(

              // Connect the text field with firstController.
              controller: firstController,

              // Display a numeric keyboard with decimal support.
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),

              // Configure the appearance of the input field.
              decoration: const InputDecoration(

                // Display label for the first number.
                labelText: "Enter first number",

                // Add an outline around the input field.
                border: OutlineInputBorder(),
              ),
            ),

            // Add 20 pixels of vertical space.
            const SizedBox(height: 20),

            // Text field for entering the second number.
            TextField(

              // Connect the text field with secondController.
              controller: secondController,

              // Display a numeric keyboard with decimal support.
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),

              // Configure the appearance of the input field.
              decoration: const InputDecoration(

                // Display label for the second number.
                labelText: "Enter second number",

                // Add an outline around the input field.
                border: OutlineInputBorder(),
              ),
            ),

            // Add 30 pixels of vertical space.
            const SizedBox(height: 30),

            // Create a horizontal row for calculator buttons.
            Row(

              // Distribute buttons evenly across the row.
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,

              // Store the calculator operation buttons.
              children: [

                // Addition button.
                ElevatedButton(

                  // Call calculate with "+" when pressed.
                  onPressed: () => calculate("+"),

                  // Display the plus symbol.
                  child: const Text(
                    "+",
                    style: TextStyle(fontSize: 25),
                  ),
                ),

                // Subtraction button.
                ElevatedButton(

                  // Call calculate with "-" when pressed.
                  onPressed: () => calculate("-"),

                  // Display the minus symbol.
                  child: const Text(
                    "-",
                    style: TextStyle(fontSize: 25),
                  ),
                ),

                // Multiplication button.
                ElevatedButton(

                  // Call calculate with "*" when pressed.
                  onPressed: () => calculate("*"),

                  // Display the multiplication symbol.
                  child: const Text(
                    "×",
                    style: TextStyle(fontSize: 25),
                  ),
                ),

                // Division button.
                ElevatedButton(

                  // Call calculate with "/" when pressed.
                  onPressed: () => calculate("/"),

                  // Display the division symbol.
                  child: const Text(
                    "÷",
                    style: TextStyle(fontSize: 25),
                  ),
                ),
              ],
            ),

            // Add 40 pixels of vertical space.
            const SizedBox(height: 40),

            // Display the "Result" heading.
            const Text(
              "Result",
              style: TextStyle(fontSize: 20),
            ),

            // Add 10 pixels of vertical space.
            const SizedBox(height: 10),

            // Check whether a calculation is currently running.
            if (isLoading)

            // Display loading information while calculating.
              const Column(
                children: [

                  // Display a circular loading indicator.
                  CircularProgressIndicator(),

                  // Add 15 pixels of vertical space.
                  SizedBox(height: 15),

                  // Display the calculating message.
                  Text(
                    "Calculating...",
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              )

            // If calculation is not running, display the result.
            else
              Text(

                // Display the result value.
                result,

                // Set the result text style.
                style: const TextStyle(

                  // Make the result text large.
                  fontSize: 40,

                  // Make the result text bold.
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    ),
  ],
),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Calculator'),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
        onDestinationSelected: (index) { if (index == 1) showMoreMenu(); },
      ),
    );
  }
}