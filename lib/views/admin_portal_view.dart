
import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import '../services/notification_service.dart';
import 'login_view.dart';

class AdminPortalView extends StatefulWidget {
const AdminPortalView({super.key});

@override
State<AdminPortalView> createState() => _AdminPortalViewState();
}

class _AdminPortalViewState extends State<AdminPortalView> {
// Create the message service object.
final MessageService _service = MessageService();

// Controller for the notification title.
final TextEditingController _titleController =
TextEditingController();

// Controller for the notification message.
final TextEditingController _bodyController =
TextEditingController();

// Shows whether a notification is currently being sent.
bool _sending = false;

// Stores the future used to load admin message history.
late Future<List<Map<String, dynamic>>> _history;

@override
void initState() {
super.initState();

// Load previously sent messages when the Admin Portal opens.
_history = _service.getAdminMessages();
}

@override
void dispose() {
// Dispose the text controllers when the page is removed.
_titleController.dispose();
_bodyController.dispose();

super.dispose();
}

// ============================================================
// SEND NOTIFICATION
// ============================================================

Future<void> _send() async {
// Get the title entered by the admin.
final title = _titleController.text.trim();

// Get the message entered by the admin.
final body = _bodyController.text.trim();

// Check whether both fields contain text.
if (title.isEmpty || body.isEmpty) {
_show(
'Enter both title and message.',
true,
);

return;
}

// Show the loading state.
setState(() {
_sending = true;
});

try {
// Send the notification to the backend.
await _service.sendAdminMessage(
title,
body,
);

// Clear the input fields after successful sending.
_titleController.clear();
_bodyController.clear();

// Reload the message history.
setState(() {
_history = _service.getAdminMessages();
_sending = false;
});

// Show success message.
_show(
'Notification sent to registered users.',
false,
);
} catch (e) {
// Stop the loading state if an error occurs.
setState(() {
_sending = false;
});

// Show the error message.
_show(
e.toString().replaceFirst(
'Exception: ',
'',
),
true,
);
}
}

// ============================================================
// LOGOUT
// ============================================================

Future<void> _logout() async {
// Create the authentication controller.
final authController = AuthController();

try {
// Clear the logged-in user's token,
// user information and FCM token.
await authController.logout();
} catch (e) {
// Even if logout cleanup has an issue,
// continue to the login screen.
debugPrint(
'Logout error: $e',
);
}

// Check whether this screen is still active.
if (!mounted) return;

// Remove the Admin Portal from the navigation stack
// and open the Login page.
Navigator.pushAndRemoveUntil(
context,
MaterialPageRoute(
builder: (context) => const LoginView(),
),
(route) => false,
);
}

// ============================================================
// SHOW SNACKBAR
// ============================================================

void _show(
String message,
bool error,
) {
// Do nothing if the page is no longer mounted.
if (!mounted) return;

// Display the message at the bottom of the screen.
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(message),
backgroundColor:
error ? Colors.red : Colors.green,
),
);
}

// ============================================================
// BUILD ADMIN PORTAL
// ============================================================

@override
Widget build(BuildContext context) {
return Scaffold(
// ========================================================
// APP BAR
// ========================================================

appBar: AppBar(
title: const Text(
'Admin Portal',
),

// Logout button.
actions: [
IconButton(
icon: const Icon(
Icons.logout,
),
tooltip: 'Logout',
onPressed: _logout,
),
],
),

// ========================================================
// BODY
// ========================================================

body: SingleChildScrollView(
padding: const EdgeInsets.all(20),

child: Column(
crossAxisAlignment:
CrossAxisAlignment.stretch,

children: [
// ==================================================
// SEND NOTIFICATION TITLE
// ==================================================

const Text(
'Send Notification',
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
),
),

const SizedBox(
height: 16,
),

// ==================================================
// NOTIFICATION TITLE
// ==================================================

TextField(
controller: _titleController,
decoration: const InputDecoration(
labelText: 'Notification title',
border: OutlineInputBorder(),
prefixIcon: Icon(
Icons.title,
),
),
),

const SizedBox(
height: 16,
),

// ==================================================
// NOTIFICATION MESSAGE
// ==================================================

TextField(
controller: _bodyController,
maxLines: 5,
decoration: const InputDecoration(
labelText: 'Message',
alignLabelWithHint: true,
border: OutlineInputBorder(),
prefixIcon: Icon(
Icons.message,
),
),
),

const SizedBox(
height: 16,
),

// ==================================================
// SEND BUTTON
// ==================================================

ElevatedButton.icon(
onPressed:
_sending ? null : _send,

icon: _sending
? const SizedBox(
width: 18,
height: 18,
child:
CircularProgressIndicator(
strokeWidth: 2,
),
)
    : const Icon(
Icons.send,
),

label: Text(
_sending
? 'Sending...'
    : 'SEND TO USERS',
),

style:
ElevatedButton.styleFrom(
padding:
const EdgeInsets.symmetric(
vertical: 16,
),
),
),

const SizedBox(
height: 32,
),

// ==================================================
// SENT MESSAGES
// ==================================================

const Text(
'Sent Messages',
style: TextStyle(
fontSize: 20,
fontWeight: FontWeight.bold,
),
),

const SizedBox(
height: 10,
),

// ==================================================
// MESSAGE HISTORY
// ==================================================

FutureBuilder<
List<Map<String, dynamic>>>(
future: _history,

builder:
(context, snapshot) {
// Show loading indicator.
if (snapshot.connectionState ==
ConnectionState.waiting) {
return const Center(
child:
CircularProgressIndicator(),
);
}

// Show error if history loading fails.
if (snapshot.hasError) {
return Text(
snapshot.error
    .toString()
    .replaceFirst(
'Exception: ',
'',
),
);
}

// Get the message list.
final items =
snapshot.data ?? [];

// Show message when there is no history.
if (items.isEmpty) {
return const Text(
'No notifications have been sent.',
);
}

// Display all sent messages.
return ListView.separated(
shrinkWrap: true,

physics:
const NeverScrollableScrollPhysics(),

itemCount: items.length,

separatorBuilder:
(_, __) =>
const Divider(),

itemBuilder:
(context, index) {
final item =
items[index];

return ListTile(
leading:
const Icon(
Icons
    .notifications_active,
),

title: Text(
item['title']
    ?.toString() ??
'',
),

subtitle: Text(
item['body']
    ?.toString() ??
'',
),
);
},
);
},
),
],
),
),
);
}
}
