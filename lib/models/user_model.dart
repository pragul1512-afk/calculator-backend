class UserModel {
  final int id;
  final String username;
  final String email;
  final String role;
  final String? createdAt;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.role = 'user',
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'user',
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'role': role,
      if (createdAt != null) 'created_at': createdAt,
    };
  }
}
