import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/bloc/auth/auth_bloc.dart';
import '../../data/bloc/calendar/calendar_bloc.dart';
import '../../data/bloc/expense/expense_bloc.dart';
import '../../data/bloc/notification/notification_bloc.dart';
import '../../data/bloc/user/user_bloc.dart';
import '../../data/services/api_service.dart';
import '../../data/services/push_notification_service.dart';
import '../network/api_client.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  if (sl.isRegistered<ApiService>()) {
    return;
  }

  // Pre-warm SharedPreferences at startup so Remember Me reads with zero lag
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  // Core Secure Storage & Network
  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(storage: sl<FlutterSecureStorage>()),
  );

  // Unified API Service
  sl.registerLazySingleton<ApiService>(
    () => ApiService(
      apiClient: sl<ApiClient>(),
      storage: sl<FlutterSecureStorage>(),
    ),
  );

  // Push Notification / FCM Service
  sl.registerLazySingleton<PushNotificationService>(
    () => PushNotificationService(apiService: sl<ApiService>()),
  );

  // BLoCs
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      apiService: sl<ApiService>(),
      pushNotificationService: sl<PushNotificationService>(),
    ),
  );

  sl.registerLazySingleton<UserBloc>(
    () => UserBloc(apiService: sl<ApiService>()),
  );

  sl.registerLazySingleton<CalendarBloc>(
    () => CalendarBloc(apiService: sl<ApiService>()),
  );

  sl.registerLazySingleton<ExpenseBloc>(
    () => ExpenseBloc(apiService: sl<ApiService>()),
  );

  sl.registerLazySingleton<NotificationBloc>(
    () => NotificationBloc(apiService: sl<ApiService>()),
  );
}
