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

  // 3. Users Management (/api/v1/users)
  static const String users = '/users';
  static const String createTeamLeader = '/users/team-leaders';
  static const String createTeamMember = '/users/team-members';

  static String deactivateUser(String id) => '/users/$id/deactivate';
  static String activateUser(String id) => '/users/$id/activate';
  static String deleteUser(String id) => '/users/$id';
}
