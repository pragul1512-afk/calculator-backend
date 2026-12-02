// Model representing a User entity in the system.
class UserModel {
  final int id;
  final String username;
  final String email;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.createdAt,
  });

  // Factory constructor to create a UserModel from JSON data.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      createdAt: json['created_at'],
    );
  }

  // Convert UserModel instance into a Map for JSON encoding/storage.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      if (createdAt != null) 'created_at': createdAt,
    };
  }
}
