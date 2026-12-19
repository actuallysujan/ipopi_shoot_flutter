class ApiEndpoints {
  ApiEndpoints._();

  /// Deployed ipopi-shoot backend host (override for local dev e.g. http://10.0.2.2:5000)
  static const String baseHost = 'https://ipopi-shoot.onrender.com';
  static const String baseUrl = '$baseHost/api/v1';

  // 1. Health (mounted at root /health on ipopi-shoot)
  static const String health = '$baseHost/health';

  // 2. Auth (/api/v1/auth)
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  // 3. Users Management & Location Tracking (/api/v1/users)
  static const String users = '/users';
  static const String userLocations = '/users/locations';
  static const String updateMyLocation = '/users/me/location';
  static const String createHr = '/users/hr';
  static const String createTeamLeader = '/users/team-leaders';
  static const String createTeamMember = '/users/team-members';

  static String updateUserDesignation(String id) => '/users/$id/designation';
  static String deactivateUser(String id) => '/users/$id/deactivate';
  static String activateUser(String id) => '/users/$id/activate';
  static String deleteUser(String id) => '/users/$id';

  // 4. Calendar, Shoot Schedule & Site Check-Ins (/api/v1/calendar)
  static const String calendarEvents = '/calendar/events';
  static String calendarEventById(String id) => '/calendar/events/$id';
  static String calendarEventStatus(String id) =>
      '/calendar/events/$id/status';
  static String calendarEventCheckIn(String id) =>
      '/calendar/events/$id/check-in';
  static String calendarEventCheckIns(String id) =>
      '/calendar/events/$id/check-ins';

  // 5. Notifications & Push (/api/v1/notifications)
  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';
  static String notificationMarkRead(String id) => '/notifications/$id/read';
  static const String notificationsFcmToken = '/notifications/fcm-token';
  static const String notificationsDevices = '/notifications/devices';
  static const String notificationsTestPush = '/notifications/test-push';

  // 6. Expenses, Bill Uploads & Approvals (/api/v1/expenses)
  static const String expenses = '/expenses';
  static const String expensesSummary = '/expenses/summary';
  static String expenseById(String id) => '/expenses/$id';
  static String approveExpense(String id) => '/expenses/$id/approve';
  static String rejectExpense(String id) => '/expenses/$id/reject';
  static String userExpenseLedger(String userId) => '/expenses/users/$userId';
}
