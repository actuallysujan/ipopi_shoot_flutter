import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../data/bloc/auth/auth_bloc.dart';
import '../../data/bloc/user/user_bloc.dart';
import '../../data/services/api_service.dart';
import '../network/api_client.dart';

final GetIt sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  if (sl.isRegistered<ApiService>()) {
    return;
  }

  // Core Storage & Network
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

  // BLoCs
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(apiService: sl<ApiService>()),
  );

  sl.registerLazySingleton<UserBloc>(
    () => UserBloc(apiService: sl<ApiService>()),
  );
}
