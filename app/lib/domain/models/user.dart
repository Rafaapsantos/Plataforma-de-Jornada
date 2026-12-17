import '../../enums/user_role.dart';

class User {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String timeZoneId;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.timeZoneId,
  });

  factory User.fromJson(Map<String, Object?> json) {
    return User(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      role: UserRole.fromValue(json['role'] as String?),
      timeZoneId: json['timeZoneId'] as String,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role.value,
      'timeZoneId': timeZoneId,
    };
  }
}
