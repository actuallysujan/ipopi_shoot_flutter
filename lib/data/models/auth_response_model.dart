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
    final rawData = json['data'];
    final data = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : <String, dynamic>{};
    final rawUser = data['user'];
    final userMap = rawUser is Map
        ? Map<String, dynamic>.from(rawUser)
        : <String, dynamic>{};

    return AuthResponseModel(
      success: json['success'] == true,
      message: (json['message'] ?? 'Login successful').toString(),
      token: (data['token'] ?? '').toString(),
      user: UserModel.fromJson(userMap),
    );
  }

  @override
  List<Object?> get props => [success, message, token, user];
}
