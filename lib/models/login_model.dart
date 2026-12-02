// Model representing Login Request parameters.
class LoginModel {
  final String emailOrUsername;
  final String password;

  LoginModel({
    required this.emailOrUsername,
    required this.password,
  });

  // Convert LoginModel into a Map for HTTP request body payload.
  Map<String, dynamic> toJson() {
    return {
      'email': emailOrUsername,
      'password': password,
    };
  }

  // Factory constructor to create a LoginModel from JSON map.
  factory LoginModel.fromJson(Map<String, dynamic> json) {
    return LoginModel(
      emailOrUsername: json['email'] ?? json['username'] ?? '',
      password: json['password'] ?? '',
    );
  }
}
