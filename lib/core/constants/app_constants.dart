class AppConstants {
  AppConstants._();

  static const String appName = 'IPOPI Shoot';
  static const String appTagline =
      'Unified Production & Shoot Management Portal';

  // Auth & Remember-Me Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String rememberMeStatusKey = 'remember_me_status';
  static const String rememberedUsernameKey = 'remembered_username';
  static const String rememberedPasswordKey = 'remembered_password';
}

class AppRoles {
  AppRoles._();

  static const String superAdmin = 'super_admin';
  static const String teamLeader = 'team_leader';
  static const String teamMember = 'team_member';

  static const List<String> all = [
    superAdmin,
    teamLeader,
    teamMember,
  ];

  static String label(String role) {
    switch (role) {
      case superAdmin:
        return 'Super Admin';
      case teamLeader:
        return 'Team Leader';
      case teamMember:
        return 'Team Member';
      default:
        return role;
    }
  }

  static String subtitle(String role) {
    switch (role) {
      case superAdmin:
        return 'Full access to leaders, crew & shoot operations';
      case teamLeader:
        return 'Manage your assigned shoot team & crew members';
      case teamMember:
        return 'Access your shoot assignments & team workspace';
      default:
        return 'IPOPI Shoot Workspace';
    }
  }
}
