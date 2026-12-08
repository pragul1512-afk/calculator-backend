
import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../models/login_model.dart';
import '../utils/snackbar_helper.dart';

import 'calculator_view.dart';
import 'register_view.dart';
import 'admin_portal_view.dart';

class LoginView extends StatefulWidget {
const LoginView({super.key});

@override
State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
// Controller for email/username field.
final TextEditingController emailController = TextEditingController();

// Controller for password field.
final TextEditingController passwordController = TextEditingController();

// Authentication controller.
final AuthController authController = AuthController();

// Shows whether login is currently running.
bool isLoading = false;

// Controls password visibility.
bool obscurePassword = true;

// Selected portal.
// user  = User Portal
// admin = Admin Portal
String selectedPortal = 'user';

Future<void> login() async {
final email = emailController.text.trim();
final password = passwordController.text;

// Validate input.
if (email.isEmpty || password.isEmpty) {
showAppSnackBar(
"Please enter email/username and password",
isError: true,
);
return;
}

// Start loading.
setState(() {
isLoading = true;
});

try {
// Create login request.
final loginModel = LoginModel(
emailOrUsername: email,
password: password,
);

// Send login request to backend.
await authController.login(loginModel);

// Get the actual role returned by the backend.
final actualRole = await authController.getRole();

// Admin account selected User Portal.
if (selectedPortal == 'user' && actualRole == 'admin') {
await authController.logout();

throw Exception(
'This is an administrator account. Please select Admin Portal.',
);
}

// Normal account selected Admin Portal.
if (selectedPortal == 'admin' && actualRole != 'admin') {
await authController.logout();

throw Exception(
'This account does not have administrator access.',
);
}

if (!mounted) return;

// Stop loading before navigation.
setState(() {
isLoading = false;
});

// Navigate based on the REAL role from backend.
if (actualRole == 'admin') {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => const AdminPortalView(),
),
);
} else {
Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => const CalculatorView(),
),
);
}

showAppSnackBar(
"Login successful!",
isSuccess: true,
);
} catch (e) {
if (mounted) {
setState(() {
isLoading = false;
});
}

final errorMsg =
e.toString().replaceFirst("Exception: ", "");

showAppSnackBar(
errorMsg,
isError: true,
);
}
}

@override
void dispose() {
// Dispose controllers when this screen is removed.
emailController.dispose();
passwordController.dispose();

super.dispose();
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text("Calculator Login"),
centerTitle: true,
),

body: Center(
child: SingleChildScrollView(
padding: const EdgeInsets.all(24),

child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
// Calculator icon.
const Icon(
Icons.calculate,
size: 80,
color: Colors.deepPurple,
),

const SizedBox(height: 16),

// Page title.
const Text(
"Welcome Back",
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 26,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 8),

// Page description.
const Text(
"Select your portal and login",
textAlign: TextAlign.center,
style: TextStyle(
color: Colors.grey,
fontSize: 16,
),
),

const SizedBox(height: 28),

// Portal selection.
Row(
children: [
// User Portal button.
Expanded(
child: ChoiceChip(
label: const SizedBox(
width: double.infinity,
child: Text(
"USER PORTAL",
textAlign: TextAlign.center,
),
),
selected: selectedPortal == 'user',

onSelected: (selected) {
if (selected) {
setState(() {
selectedPortal = 'user';
});
}
},

selectedColor:
Colors.deepPurple.shade100,
),
),

const SizedBox(width: 12),

// Admin Portal button.
Expanded(
child: ChoiceChip(
label: const SizedBox(
width: double.infinity,
child: Text(
"ADMIN PORTAL",
textAlign: TextAlign.center,
),
),
selected: selectedPortal == 'admin',

onSelected: (selected) {
if (selected) {
setState(() {
selectedPortal = 'admin';
});
}
},

selectedColor:
Colors.deepPurple.shade100,
),
),
],
),

const SizedBox(height: 28),

// Email or username field.
TextField(
controller: emailController,

decoration: const InputDecoration(
labelText: "Email or Username",
prefixIcon: Icon(Icons.person),
border: OutlineInputBorder(),
),
),

const SizedBox(height: 16),

// Password field.
TextField(
controller: passwordController,
obscureText: obscurePassword,

decoration: InputDecoration(
labelText: "Password",
prefixIcon: const Icon(Icons.lock),

// Show/hide password button.
suffixIcon: IconButton(
icon: Icon(
obscurePassword
? Icons.visibility
    : Icons.visibility_off,
),

onPressed: () {
setState(() {
obscurePassword = !obscurePassword;
});
},
),

border: const OutlineInputBorder(),
),
),

const SizedBox(height: 24),

// Login button.
ElevatedButton(
onPressed: isLoading ? null : login,

style: ElevatedButton.styleFrom(
padding:
const EdgeInsets.symmetric(vertical: 16),
backgroundColor: Colors.deepPurple,
foregroundColor: Colors.white,
),

child: isLoading
? const SizedBox(
height: 20,
width: 20,

child: CircularProgressIndicator(
strokeWidth: 2,
color: Colors.white,
),
)
    : Text(
selectedPortal == 'admin'
? "ADMIN LOGIN"
    : "USER LOGIN",

style: const TextStyle(
fontSize: 18,
),
),
),

const SizedBox(height: 16),

// Registration link.
Row(
mainAxisAlignment:
MainAxisAlignment.center,

children: [
const Text(
"Don't have an account? ",
),

GestureDetector(
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) =>
const RegisterView(),
),
);
},

child: const Text(
"Register",

style: TextStyle(
color: Colors.deepPurple,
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
