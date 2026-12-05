import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/api_service.dart';
import '../../services/push_notification_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiService apiService;
  final PushNotificationService? pushNotificationService;

  AuthBloc({
    required this.apiService,
    this.pushNotificationService,
  }) : super(const AuthState()) {
    on<AuthSessionCheckRequested>(_onSessionCheckRequested);
    on<AuthServerHealthRequested>(_onServerHealthRequested);
    on<AuthLoginSubmitted>(_onLoginSubmitted);
    on<AuthProfileRefreshRequested>(_onProfileRefreshRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onSessionCheckRequested(
    AuthSessionCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthStatus.checkingSession,
        isCheckingHealth: true,
        clearError: true,
        clearInfo: true,
      ),
    );

    try {
      final health = await apiService.checkHealth();
      emit(state.copyWith(healthStatus: health, isCheckingHealth: false));
    } catch (_) {
      emit(state.copyWith(isCheckingHealth: false));
    }

    final token = await apiService.getToken();
    if (token == null || token.isEmpty) {
      emit(state.copyWith(status: AuthStatus.unauthenticated, clearUser: true));
      return;
    }

    try {
      final user = await apiService.getMe();
      // Sync device FCM token to POST /api/v1/notifications/fcm-token on session restore
      unawaited(pushNotificationService?.syncTokenToBackend());
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          clearError: true,
        ),
      );
    } catch (_) {
      await apiService.clearToken();
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          clearUser: true,
        ),
      );
    }
  }

  Future<void> _onServerHealthRequested(
    AuthServerHealthRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isCheckingHealth: true, clearError: true));
    try {
      final health = await apiService.checkHealth();
      emit(
        state.copyWith(
          healthStatus: health,
          isCheckingHealth: false,
          infoMessage:
              'Backend API online • Database: ${health.database}',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isCheckingHealth: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLoginSubmitted(
    AuthLoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        status: AuthStatus.authenticating,
        clearError: true,
        clearInfo: true,
      ),
    );

    try {
      final authResponse = await apiService.login(
        email: event.email,
        password: event.password,
      );

      var fullUser = authResponse.user;
      try {
        fullUser = await apiService.getMe();
      } catch (_) {}

      // Send device FCM token to POST /api/v1/notifications/fcm-token right after login
      unawaited(pushNotificationService?.syncTokenToBackend());

      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: fullUser,
          infoMessage: authResponse.message,
          clearError: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onProfileRefreshRequested(
    AuthProfileRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(
      state.copyWith(
        isRefreshingProfile: true,
        clearError: true,
        clearInfo: true,
      ),
    );
    try {
      final user = await apiService.getMe();
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          isRefreshingProfile: false,
          infoMessage: 'Profile synced with server',
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isRefreshingProfile: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Remove FCM token from backend BEFORE clearing the JWT access token
    await pushNotificationService?.removeTokenFromBackend();
    await apiService.clearToken();
    emit(
      state.copyWith(
        status: AuthStatus.unauthenticated,
        clearUser: true,
        clearError: true,
        clearInfo: true,
      ),
    );
  }
}
