import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../models/auth_response_model.dart';
import '../models/calendar_event_model.dart';
import '../models/health_status_model.dart';
import '../models/notification_model.dart';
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

  // ---------------------------------------------------------------------------
  // 4. Calendar & Shoot Schedule Endpoints (/api/v1/calendar)
  // ---------------------------------------------------------------------------

  /// List shoots / calendar events & grouped timeline — GET /api/v1/calendar/events
  Future<CalendarEventsResult> listCalendarEvents({
    DateTime? from,
    DateTime? to,
    String? eventType,
    String? status,
    String? priority,
    String? assigneeId,
    String? search,
  }) async {
    final queryParams = <String, dynamic>{
      if (from != null) 'from': from.toUtc().toIso8601String(),
      if (to != null) 'to': to.toUtc().toIso8601String(),
      if (eventType != null && eventType.isNotEmpty) 'eventType': eventType,
      if (status != null && status.isNotEmpty) 'status': status,
      if (priority != null && priority.isNotEmpty) 'priority': priority,
      if (assigneeId != null && assigneeId.isNotEmpty) 'assigneeId': assigneeId,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    };

    final response = await apiClient.get(
      ApiEndpoints.calendarEvents,
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final rawEvents = (data['events'] as List?) ?? const [];
    final rawTimeline = (data['timeline'] as Map?) ?? const {};

    final events = rawEvents
        .whereType<Map>()
        .map((e) => CalendarEventModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final timeline = <String, List<CalendarEventModel>>{};
    rawTimeline.forEach((key, value) {
      if (value is List) {
        timeline[key.toString()] = value
            .whereType<Map>()
            .map(
              (e) => CalendarEventModel.fromJson(Map<String, dynamic>.from(e)),
            )
            .toList();
      }
    });

    return CalendarEventsResult(events: events, timeline: timeline);
  }

  /// Create shoot / calendar event — POST /api/v1/calendar/events
  Future<CalendarEventModel> createCalendarEvent({
    required String title,
    String? description,
    String eventType = CalendarConstants.typeShoot,
    String status = CalendarConstants.statusScheduled,
    String priority = CalendarConstants.priorityMedium,
    required DateTime startAt,
    DateTime? endAt,
    bool isAllDay = false,
    String timezone = 'Asia/Kolkata',
    String? location,
    String? color,
    String? clientName,
    String? clientPhone,
    List<String>? assignees,
    List<int>? reminders,
  }) async {
    final payload = <String, dynamic>{
      'title': title.trim(),
      if (description != null && description.trim().isNotEmpty)
        'description': description.trim(),
      'eventType': eventType,
      'status': status,
      'priority': priority,
      'startAt': startAt.toUtc().toIso8601String(),
      if (endAt != null) 'endAt': endAt.toUtc().toIso8601String(),
      'isAllDay': isAllDay,
      'timezone': timezone,
      if (location != null && location.trim().isNotEmpty)
        'location': location.trim(),
      if (color != null && color.trim().isNotEmpty) 'color': color.trim(),
      if (clientName != null && clientName.trim().isNotEmpty)
        'clientName': clientName.trim(),
      if (clientPhone != null && clientPhone.trim().isNotEmpty)
        'clientPhone': clientPhone.trim(),
      if (assignees != null && assignees.isNotEmpty) 'assignees': assignees,
      'reminders': ?reminders,
    };

    final response = await apiClient.post(
      ApiEndpoints.calendarEvents,
      data: payload,
    );

    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final eventMap = Map<String, dynamic>.from((data['event'] as Map?) ?? {});
    return CalendarEventModel.fromJson(eventMap);
  }

  /// Get single calendar event details — GET /api/v1/calendar/events/:id
  Future<CalendarEventModel> getCalendarEventById(String eventId) async {
    final response = await apiClient.get(
      ApiEndpoints.calendarEventById(eventId),
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final eventMap = Map<String, dynamic>.from((data['event'] as Map?) ?? {});
    return CalendarEventModel.fromJson(eventMap);
  }

  /// Update calendar event — PATCH /api/v1/calendar/events/:id
  Future<CalendarEventModel> updateCalendarEvent(
    String eventId,
    Map<String, dynamic> updates,
  ) async {
    final response = await apiClient.patch(
      ApiEndpoints.calendarEventById(eventId),
      data: updates,
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final eventMap = Map<String, dynamic>.from((data['event'] as Map?) ?? {});
    return CalendarEventModel.fromJson(eventMap);
  }

  /// Quick status update — PATCH /api/v1/calendar/events/:id/status
  Future<CalendarEventModel> updateCalendarEventStatus(
    String eventId,
    String status,
  ) async {
    final response = await apiClient.patch(
      ApiEndpoints.calendarEventStatus(eventId),
      data: {'status': status},
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final eventMap = Map<String, dynamic>.from((data['event'] as Map?) ?? {});
    return CalendarEventModel.fromJson(eventMap);
  }

  /// Delete calendar event — DELETE /api/v1/calendar/events/:id
  Future<String> deleteCalendarEvent(String eventId) async {
    final response = await apiClient.delete(
      ApiEndpoints.calendarEventById(eventId),
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    return (map['message'] ?? 'Calendar event deleted successfully').toString();
  }

  // ---------------------------------------------------------------------------
  // 5. Notifications & Push Endpoints (/api/v1/notifications)
  // ---------------------------------------------------------------------------

  /// List logged-in user's notifications — GET /api/v1/notifications
  Future<NotificationsPageResult> listNotifications({
    bool? unreadOnly,
    int page = 1,
    int limit = 30,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (unreadOnly != null) 'unreadOnly': unreadOnly.toString(),
    };

    final response = await apiClient.get(
      ApiEndpoints.notifications,
      queryParameters: queryParams,
    );

    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final rawList = (data['notifications'] as List?) ?? const [];
    final pagination =
        Map<String, dynamic>.from((data['pagination'] as Map?) ?? {});

    final notifications = rawList
        .whereType<Map>()
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return NotificationsPageResult(
      notifications: notifications,
      unreadCount: (data['unreadCount'] as num?)?.toInt() ?? 0,
      page: (pagination['page'] as num?)?.toInt() ?? page,
      totalPages: (pagination['totalPages'] as num?)?.toInt() ?? 1,
      total: (pagination['total'] as num?)?.toInt() ?? notifications.length,
    );
  }

  /// Mark single notification as read — PATCH /api/v1/notifications/:id/read
  Future<NotificationModel> markNotificationRead(String notificationId) async {
    final response = await apiClient.patch(
      ApiEndpoints.notificationMarkRead(notificationId),
    );
    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final notifMap =
        Map<String, dynamic>.from((data['notification'] as Map?) ?? {});
    return NotificationModel.fromJson(notifMap);
  }

  /// Mark all notifications as read — PATCH /api/v1/notifications/read-all
  Future<int> markAllNotificationsRead() async {
    final response = await apiClient.patch(ApiEndpoints.notificationsReadAll);
    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    return (data['updatedCount'] as num?)?.toInt() ?? 0;
  }

  /// Save or update FCM token — POST /api/v1/notifications/fcm-token
  Future<void> saveFcmToken({
    required String fcmToken,
    String platform = 'android',
    String? deviceId,
    String? deviceName,
  }) async {
    await apiClient.post(
      ApiEndpoints.notificationsFcmToken,
      data: {
        'fcmToken': fcmToken.trim(),
        'platform': platform,
        if (deviceId != null && deviceId.trim().isNotEmpty)
          'deviceId': deviceId.trim(),
        if (deviceName != null && deviceName.trim().isNotEmpty)
          'deviceName': deviceName.trim(),
      },
    );
    try {
      await storage.write(key: AppConstants.fcmTokenKey, value: fcmToken.trim());
    } catch (_) {}
  }

  /// Remove FCM token (e.g. on logout) — DELETE /api/v1/notifications/fcm-token
  Future<void> deleteFcmToken([String? explicitToken]) async {
    String? token = explicitToken;
    if (token == null || token.isEmpty) {
      try {
        token = await storage.read(key: AppConstants.fcmTokenKey);
      } catch (_) {}
    }
    if (token == null || token.isEmpty) {
      return;
    }

    await apiClient.delete(
      ApiEndpoints.notificationsFcmToken,
      data: {'fcmToken': token},
    );
    try {
      await storage.delete(key: AppConstants.fcmTokenKey);
    } catch (_) {}
  }

  /// List registered push devices — GET /api/v1/notifications/devices
  Future<List<RegisteredDeviceModel>> listRegisteredDevices() async {
    final response = await apiClient.get(ApiEndpoints.notificationsDevices);
    final map = Map<String, dynamic>.from(response.data as Map);
    final data = Map<String, dynamic>.from((map['data'] as Map?) ?? {});
    final rawDevices = (data['devices'] as List?) ?? const [];

    return rawDevices
        .whereType<Map>()
        .map(
          (e) => RegisteredDeviceModel.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
  }

  /// Trigger test push notification — POST /api/v1/notifications/test-push
  Future<String> sendTestPush() async {
    final response = await apiClient.post(ApiEndpoints.notificationsTestPush);
    final map = Map<String, dynamic>.from(response.data as Map);
    return (map['message'] ?? 'Test notification processed').toString();
  }
}
