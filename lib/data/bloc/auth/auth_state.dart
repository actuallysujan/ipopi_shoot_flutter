import 'package:equatable/equatable.dart';

import '../../models/health_status_model.dart';
import '../../models/user_model.dart';

enum AuthStatus {
  initial,
  checkingSession,
  authenticating,
  authenticated,
  unauthenticated,
  failure,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel? user;
  final HealthStatusModel? healthStatus;
  final bool isCheckingHealth;
  final bool isRefreshingProfile;
  final String? errorMessage;
  final String? infoMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.healthStatus,
    this.isCheckingHealth = false,
    this.isRefreshingProfile = false,
    this.errorMessage,
    this.infoMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool clearUser = false,
    HealthStatusModel? healthStatus,
    bool? isCheckingHealth,
    bool? isRefreshingProfile,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      healthStatus: healthStatus ?? this.healthStatus,
      isCheckingHealth: isCheckingHealth ?? this.isCheckingHealth,
      isRefreshingProfile: isRefreshingProfile ?? this.isRefreshingProfile,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        healthStatus,
        isCheckingHealth,
        isRefreshingProfile,
        errorMessage,
        infoMessage,
      ];
}
