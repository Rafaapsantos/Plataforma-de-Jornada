import 'user.dart';

class LoginResponse {
  final String token;
  final User user;

  const LoginResponse({required this.token, required this.user});

  factory LoginResponse.fromJson(Map<String, Object?> json) {
    return LoginResponse(
      token: json['token'] as String,
      user: User.fromJson(json['user'] as Map<String, Object?>),
    );
  }

  Map<String, Object?> toJson() => {'token': token, 'user': user.toJson()};
}
