import 'package:equatable/equatable.dart';
import 'user_model.dart';

class AuthResponseModel extends Equatable {
  final bool success;
  final String message;
  final String token;
  final UserModel user;

  const AuthResponseModel({
    required this.success,
    required this.message,
    required this.token,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] as Map<String, dynamic>?) ?? {};
    return AuthResponseModel(
      success: json['success'] == true,
      message: (json['message'] ?? 'Login successful').toString(),
      token: (data['token'] ?? '').toString(),
      user: UserModel.fromJson(
        (data['user'] as Map<String, dynamic>?) ?? {},
      ),
    );
  }

  @override
  List<Object?> get props => [success, message, token, user];
}
