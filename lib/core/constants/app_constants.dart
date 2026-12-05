class AppConstants {
  AppConstants._();

  static const String appName = 'IPOPI Shoot';
  static const String appTagline =
      'Unified Production & Shoot Management Portal';

  // Auth & Remember-Me Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String fcmTokenKey = 'fcm_token';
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

class CalendarConstants {
  CalendarConstants._();

  // Event Types
  static const String typeShoot = 'shoot';
  static const String typeMeeting = 'meeting';
  static const String typeEditing = 'editing';
  static const String typeDelivery = 'delivery';
  static const String typeDeadline = 'deadline';
  static const String typeReminder = 'reminder';
  static const String typeOther = 'other';

  static const List<String> eventTypes = [
    typeShoot,
    typeMeeting,
    typeEditing,
    typeDelivery,
    typeDeadline,
    typeReminder,
    typeOther,
  ];

  // Event Statuses
  static const String statusScheduled = 'scheduled';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';

  static const List<String> statuses = [
    statusScheduled,
    statusInProgress,
    statusCompleted,
    statusCancelled,
  ];

  // Event Priorities
  static const String priorityLow = 'low';
  static const String priorityMedium = 'medium';
  static const String priorityHigh = 'high';
  static const String priorityUrgent = 'urgent';

  static const List<String> priorities = [
    priorityLow,
    priorityMedium,
    priorityHigh,
    priorityUrgent,
  ];

  static String typeLabel(String type) {
    switch (type) {
      case typeShoot:
        return 'Shoot';
      case typeMeeting:
        return 'Meeting';
      case typeEditing:
        return 'Editing';
      case typeDelivery:
        return 'Delivery';
      case typeDeadline:
        return 'Deadline';
      case typeReminder:
        return 'Reminder';
      case typeOther:
        return 'Other';
      default:
        return type;
    }
  }

  static String statusLabel(String status) {
    switch (status) {
      case statusScheduled:
        return 'Scheduled';
      case statusInProgress:
        return 'In Progress';
      case statusCompleted:
        return 'Completed';
      case statusCancelled:
        return 'Cancelled';
      default:
        return status;
    }
  }

  static String priorityLabel(String priority) {
    switch (priority) {
      case priorityLow:
        return 'Low';
      case priorityMedium:
        return 'Medium';
      case priorityHigh:
        return 'High';
      case priorityUrgent:
        return 'Urgent';
      default:
        return priority;
    }
  }
}
