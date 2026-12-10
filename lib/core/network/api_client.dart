import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/api_endpoints.dart';
import '../constants/app_constants.dart';

class ApiClient {
  late final Dio _dio;
  final FlutterSecureStorage _storage;
  final String _baseUrl;

  /// In-memory token fallback so requests work even if platform secure storage throws
  String? _memoryToken;

  ApiClient({
    String? baseUrl,
    FlutterSecureStorage? storage,
  })  : _baseUrl = baseUrl ?? ApiEndpoints.baseUrl,
        _storage = storage ?? const FlutterSecureStorage() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 45),
        receiveTimeout: const Duration(seconds: 45),
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    // 1. Add Auth Token Interceptor (skip public /auth/login & /health routes)
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.data is FormData) {
            options.headers.remove('Content-Type');
            options.headers.remove('content-type');
          }

          final isPublicRoute = options.path.contains(ApiEndpoints.login) ||
              options.path == ApiEndpoints.health;

          if (!isPublicRoute) {
            String? token = _memoryToken;
            if (token == null || token.isEmpty) {
              try {
                token = await _storage.read(key: AppConstants.accessTokenKey);
                _memoryToken = token;
              } catch (_) {
                token = _memoryToken;
              }
            }

            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }

          return handler.next(options);
        },
      ),
    );

    // 2. Add Logging Interceptor
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
      ),
    );
  }

  /// Syncs the in-memory token cache with secure storage updates
  void setMemoryToken(String? token) {
    _memoryToken = token;
  }

  /// Expose the base URL string
  String get baseUrl => _baseUrl;

  /// Formats relative image or asset paths with the baseUrl prefix
  String getImageUrl(String? relativeOrFullUrl) {
    if (relativeOrFullUrl == null || relativeOrFullUrl.trim().isEmpty) {
      return '';
    }

    String clean = relativeOrFullUrl.trim().replaceAll('\\', '/');

    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return clean;
    }

    final cleanBase = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;

    final cleanPath = clean.startsWith('/') ? clean : '/$clean';

    return '$cleanBase$cleanPath';
  }

  /// Generic POST request
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    Options? options,
  }) async {
    try {
      final requestOptions = options ?? Options();
      if (headers != null) {
        requestOptions.headers = {
          ...?requestOptions.headers,
          ...headers,
        };
      }

      final response = await _dio.post(
        path,
        data: data,
        options: requestOptions,
      );

      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Generic PUT request
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    Options? options,
  }) async {
    try {
      final requestOptions = options ?? Options();
      if (headers != null) {
        requestOptions.headers = {
          ...?requestOptions.headers,
          ...headers,
        };
      }

      final response = await _dio.put(
        path,
        data: data,
        options: requestOptions,
      );

      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Generic PATCH request
  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    Options? options,
  }) async {
    try {
      final requestOptions = options ?? Options();
      if (headers != null) {
        requestOptions.headers = {
          ...?requestOptions.headers,
          ...headers,
        };
      }

      final response = await _dio.patch(
        path,
        data: data,
        options: requestOptions,
      );

      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Generic GET request
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: options,
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Generic DELETE request
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Options? options,
  }) async {
    try {
      final requestOptions = options ?? Options();
      if (headers != null) {
        requestOptions.headers = {
          ...?requestOptions.headers,
          ...headers,
        };
      }

      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: requestOptions,
      );

      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Centralized error handling tailored for ipopi-shoot & standard REST payloads
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please try again.';

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;

        String? message;
        if (data is Map) {
          if (data['errors'] is List && (data['errors'] as List).isNotEmpty) {
            final firstErr = (data['errors'] as List).first;
            if (firstErr is Map && firstErr['message'] != null) {
              message = firstErr['message'].toString();
            }
          }

          if (message == null && data['messages'] is Map) {
            message = data['messages']['error']?.toString();
          }
          message ??= data['message']?.toString();
          message ??= data['error']?.toString();
        }

        return message ?? 'Server error ($statusCode)';

      case DioExceptionType.connectionError:
        return 'No internet connection or unable to reach server.';

      default:
        return 'Unexpected error occurred: ${error.message}';
    }
  }
}
