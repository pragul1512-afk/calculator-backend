//Import Dart's JSON encoding and decoding functionality.
import 'dart:convert';

// Import the HTTP package to communicate with the Node.js backend.
import 'package:http/http.dart' as http;

// Import the HistoryModel used to represent calculator history data.
import '../models/history_model.dart';

// Import AuthController to get the logged-in user's JWT token.
import 'auth_controller.dart';

// Import ApiConfig for dynamic backend URL selection.
import '../utils/api_config.dart';


// Create the CalculatorController class.
// This class handles calculator operations and history operations.
class CalculatorController {

// Dynamically get the base URL of the Node.js backend.
String get baseUrl => ApiConfig.baseUrl;


// Create an instance of AuthController.
// It is used to get the authentication token of the logged-in user.
final AuthController authController = AuthController();


// ============================================================
// GET AUTHENTICATION HEADERS
// ============================================================

// This function creates HTTP headers containing the JWT token.
Future<Map<String, String>> _getAuthHeaders() async {

// Get the saved JWT token from SharedPreferences.
final token = await authController.getToken();


// Return the HTTP headers.
return {

// Tell the backend that the request body contains JSON.
"Content-Type": "application/json",

// If a token exists, add it to the Authorization header.
// The Bearer format is used for JWT authentication.
if (token != null)
"Authorization": "Bearer $token",
};
}


// ============================================================
// CALCULATE
// ============================================================

// Function to perform a calculator operation.
// It receives two numbers and an operator.
Future<double> calculate(
double num1,
double num2,
String operator,
) async {

// Get the authentication headers containing the JWT token.
final headers = await _getAuthHeaders();


// Send a POST request to the calculator API.
final response = await http.post(

// Create the complete calculator API URL.
Uri.parse("$baseUrl/api/calculate"),

// Send the authentication headers.
headers: headers,

// Convert the calculator values into JSON format.
body: jsonEncode({

// First number sent to the backend.
"num1": num1,

// Second number sent to the backend.
"num2": num2,

// Mathematical operator such as +, -, * or /.
"operator": operator,
}),
);


// Convert the backend JSON response into a Dart object.
dynamic data;
try {
  data = jsonDecode(response.body);
} catch (_) {
  throw Exception("Server unavailable (${response.statusCode}). Check backend URL: $baseUrl");
}


// Check whether the calculation was successful.
if (response.statusCode == 200) {

// Safely convert the result (String, int, double, or num) into a double.
final rawResult = data["result"];
if (rawResult is num) {
  return rawResult.toDouble();
} else {
  return double.tryParse(rawResult.toString()) ?? 0.0;
}

} else {

// If calculation fails, get the error message from the backend.
// If there is no error message, use the default message.
throw Exception(
data["error"] ?? "Calculation failed"
);
}
}


// ============================================================
// GET CALCULATION HISTORY
// ============================================================

// Function to retrieve the logged-in user's calculation history.
Future<List<HistoryModel>> getHistory() async {

// Get the authentication headers containing the JWT token.
final headers = await _getAuthHeaders();


// Send a GET request to the history API.
final response = await http.get(

// Create the history API URL.
Uri.parse("$baseUrl/api/history"),

// Send the JWT authentication headers.
headers: headers,
);


// Check whether the request was successful.
if (response.statusCode == 200) {

// Decode the JSON response.
// The backend returns a list of history records.
final List<dynamic> data = jsonDecode(response.body);


// Convert every JSON history item into a HistoryModel object.
return data

// Convert each item using HistoryModel.fromJson().
    .map(
(item) => HistoryModel.fromJson(item),
)

// Convert the mapped items into a List.
    .toList();

} else {

// Decode the error response from the backend.
final data = jsonDecode(response.body);


// Throw an exception containing the backend error message.
throw Exception(
data["error"] ?? "Failed to load history"
);
}
}


// ============================================================
// UPDATE CALCULATION HISTORY
// ============================================================

// Function to update an existing history record.
// It receives the history ID, two numbers and the operator, and returns updated HistoryModel with Firebase Notification details.
Future<HistoryModel> updateHistory(
int id,
double num1,
double num2,
String operator,
) async {

// Get the authentication headers containing the JWT token.
final headers = await _getAuthHeaders();


// Send a PUT request to the history update API.
final response = await http.put(

// Add the history ID to the API URL.
// Example: /api/history/5
Uri.parse("$baseUrl/api/history/$id"),

// Send the authentication headers.
headers: headers,

// Send the updated calculator values as JSON.
body: jsonEncode({

// Updated first number.
"num1": num1,

// Updated second number.
"num2": num2,

// Updated mathematical operator.
"operator": operator,
}),
);


// Decode the response from the backend.
final data = jsonDecode(response.body);


// Check whether the update was successful.
if (response.statusCode == 200) {

// Return the updated HistoryModel containing Firebase notification message tokens.
return HistoryModel.fromJson(data);

} else {

// Throw an exception if the update failed.
throw Exception(
data["error"] ?? "Failed to update history"
);
}
}


// ============================================================
// DELETE CALCULATION HISTORY
// ============================================================

// Function to delete a history record.
// It receives the ID of the history record to delete.
Future<void> deleteHistory(int id) async {

// Get the authentication headers containing the JWT token.
final headers = await _getAuthHeaders();


// Send a DELETE request to the history API.
final response = await http.delete(

// Add the history ID to the API URL.
// Example: /api/history/5
Uri.parse("$baseUrl/api/history/$id"),

// Send the authentication headers.
headers: headers,
);


// Check whether the deletion was successful.
if (response.statusCode != 200) {

// Decode the error response from the backend.
final data = jsonDecode(response.body);


// Throw an exception if deletion failed.
throw Exception(
data["error"] ?? "Failed to delete history"
);
}
}
}