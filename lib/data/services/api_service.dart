import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../models/auth_response_model.dart';
import '../models/health_status_model.dart';
import '../models/user_model.dart';

/// Unified API Service calling all ipopi-shoot backend endpoints
class ApiService {
  final ApiClient apiClient;
  final FlutterSecureStorage storage;

  ApiService({
    required this.apiClient,
    required this.storage,
  });

  // ---------------------------------------------------------------------------
  // Token Persistence Helpers
  // ---------------------------------------------------------------------------

  Future<void> saveToken(String token) async {
    apiClient.setMemoryToken(token);
    try {
      await storage.write(key: AppConstants.accessTokenKey, value: token);
    } catch (_) {
      // In-memory token remains active for the current session
    }
  }

  Future<String?> getToken() async {
    try {
      final token = await storage.read(key: AppConstants.accessTokenKey);
      apiClient.setMemoryToken(token);
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearToken() async {
    apiClient.setMemoryToken(null);
    try {
      await storage.delete(key: AppConstants.accessTokenKey);
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // 1. Health Endpoint: GET /health
  // ---------------------------------------------------------------------------

  Future<HealthStatusModel> checkHealth() async {
    final response = await apiClient.get(ApiEndpoints.health);
    final map = Map<String, dynamic>.from(response.data as Map);
    return HealthStatusModel.fromJson(map);
  }

  // ---------------------------------------------------------------------------
  // 2. Auth Endpoints: POST /api/v1/auth/login & GET /api/v1/auth/me
  // ---------------------------------------------------------------------------

  /// Unified login for Super Admin, Team Leader, and Team Member
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.post(
      ApiEndpoints.login,
      data: {
        'email': email.trim().toLowerCase(),
        'password': password.trim(),
      },
    );

    final map = Map<String, dynamic>.from(response.data as Map);
    final authResponse = AuthResponseModel.fromJson(map);

    if (authResponse.token.isNotEmpty) {
      await saveToken(authResponse.token);
    }

    return authResponse;
  }

  /// Fetch currently authenticated user profile (with populated teamLeader)
  Future<UserModel> getMe() async {
    final response = await apiClient.get(ApiEndpoints.me);
    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final userMap = Map<String, dynamic>.from((data['user'] as Map?) ?? {});
    return UserModel.fromJson(userMap);
  }

  // ---------------------------------------------------------------------------
  // 3. Users Management Endpoints (/api/v1/users)
  // ---------------------------------------------------------------------------

  /// List users (Super Admin sees all with optional filters; Team Leader sees own team)
  Future<List<UserModel>> listUsers({
    String? role,
    bool? isActive,
    String? teamLeaderId,
  }) async {
    final queryParams = <String, dynamic>{};
    if (role != null && role.isNotEmpty) {
      queryParams['role'] = role;
    }
    if (isActive != null) {
      queryParams['isActive'] = isActive.toString();
    }
    if (teamLeaderId != null && teamLeaderId.isNotEmpty) {
      queryParams['teamLeaderId'] = teamLeaderId;
    }

    final response = await apiClient.get(
      ApiEndpoints.users,
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final rawUsers = (data['users'] as List?) ?? const [];

    return rawUsers
        .map((e) => UserModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Create Team Leader (Super Admin only) — POST /api/v1/users/team-leaders
  Future<UserModel> createTeamLeader({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final payload = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password.trim(),
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
    };

    final response = await apiClient.post(
      ApiEndpoints.createTeamLeader,
      data: payload,
    );

    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final userMap = Map<String, dynamic>.from((data['user'] as Map?) ?? {});
    return UserModel.fromJson(userMap);
  }

  /// Create Team Member (Super Admin or Team Leader) — POST /api/v1/users/team-members
  Future<UserModel> createTeamMember({
    required String name,
    required String email,
    required String password,
    String? phone,
    String? teamLeaderId,
  }) async {
    final payload = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'password': password.trim(),
      if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
      if (teamLeaderId != null && teamLeaderId.trim().isNotEmpty)
        'teamLeaderId': teamLeaderId.trim(),
    };

    final response = await apiClient.post(
      ApiEndpoints.createTeamMember,
      data: payload,
    );

    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final userMap = Map<String, dynamic>.from((data['user'] as Map?) ?? {});
    return UserModel.fromJson(userMap);
  }

  /// Deactivate User — PATCH /api/v1/users/:id/deactivate
  Future<UserModel> deactivateUser(String userId) async {
    final response = await apiClient.patch(
      ApiEndpoints.deactivateUser(userId),
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final userMap = Map<String, dynamic>.from((data['user'] as Map?) ?? {});
    return UserModel.fromJson(userMap);
  }

  /// Activate (Reactivate) User — PATCH /api/v1/users/:id/activate
  Future<UserModel> activateUser(String userId) async {
    final response = await apiClient.patch(
      ApiEndpoints.activateUser(userId),
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final userMap = Map<String, dynamic>.from((data['user'] as Map?) ?? {});
    return UserModel.fromJson(userMap);
  }

  /// Delete User Permanently — DELETE /api/v1/users/:id
  Future<String> deleteUser(String userId) async {
    final response = await apiClient.delete(
      ApiEndpoints.deleteUser(userId),
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    return (map['message'] ?? 'User deleted permanently').toString();
  }
}
