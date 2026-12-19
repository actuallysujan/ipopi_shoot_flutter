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

/// Centralized RBAC matrix aligned 1-to-1 with `ipopi-shoot` backend routes.
class AppRoles {
  AppRoles._();

  static const String superAdmin = 'super_admin';
  static const String hr = 'hr';
  static const String teamLeader = 'team_leader';
  static const String teamMember = 'team_member';

  static const List<String> all = [
    superAdmin,
    hr,
    teamLeader,
    teamMember,
  ];

  /// Add users (`POST /users/team-members`, plus `/hr` & `/team-leaders` for Super-Admin)
  static bool canAddUsers(String role) =>
      role == superAdmin || role == teamLeader;

  /// Backward-compatible alias for adding users
  static bool canCreateOrManageUsers(String role) => canAddUsers(role);

  /// Deactivate, reactivate, or permanently delete users — Super-Admin ONLY
  static bool canDeactivateOrDeleteUsers(String role) => role == superAdmin;

  /// View team directory (`GET /users` — Super-Admin & HR see all; Team Leader sees added users)
  static bool canViewTeamDirectory(String role) =>
      role == superAdmin || role == hr || role == teamLeader;

  /// Track crew shoot locations & live status (`GET /users/locations`)
  static bool canTrackCrewLocations(String role) =>
      role == superAdmin || role == hr || role == teamLeader;

  /// Update crew designations (`PATCH /users/:id/designation`)
  static bool canUpdateDesignations(String role) =>
      role == superAdmin || role == hr || role == teamLeader;

  /// Schedule, edit, or delete shoots (`POST/PATCH/DELETE /calendar/events`) — Super-Admin & Team Leader ONLY
  static bool canScheduleShoots(String role) =>
      role == superAdmin || role == teamLeader;

  /// Update shoot status (`PATCH /calendar/events/:id/status`) — HR cannot modify shoot status
  static bool canUpdateShootStatus(String role) =>
      role == superAdmin || role == teamLeader || role == teamMember;

  /// Add shoot location & site confirmation photo (`POST /calendar/events/:id/check-in`, `PATCH /users/me/location`)
  static bool canCheckInAtShootSite(String role) =>
      role == superAdmin || role == teamMember;

  /// Approve or reject bills/expenses (`PATCH /expenses/:id/approve` & `/reject`) — Super-Admin & HR ONLY
  static bool canReviewExpenses(String role) =>
      role == superAdmin || role == hr;

  /// Submit / edit expenses (`POST/PATCH /expenses`) — Super-Admin, Team Leader & User (HR cannot add expenses)
  static bool canSubmitExpenses(String role) =>
      role == superAdmin || role == teamLeader || role == teamMember;

  static String label(String role) {
    switch (role) {
      case superAdmin:
        return 'Super-Admin';
      case hr:
        return 'HR';
      case teamLeader:
        return 'Team Leader';
      case teamMember:
        return 'User';
      default:
        return role;
    }
  }

  static String subtitle(String role) {
    switch (role) {
      case superAdmin:
        return 'Full system access across users, shoots, site check-ins & expense approvals';
      case hr:
        return 'Approve crew expenses, track live user locations/status & view team data';
      case teamLeader:
        return 'Add users, schedule team shoots & track added users\' locations and expenses';
      case teamMember:
        return 'View assigned shoots, confirm shoot site location with photo & submit bills';
      default:
        return 'IPOPI Shoot Workspace';
    }
  }
}

/// Crew designations matching `ipopi-shoot/src/constants/roles.js`.
class AppDesignations {
  AppDesignations._();

  static const String photographerVideographer = 'photographer_videographer';
  static const String models = 'models';
  static const String editor = 'editor';
  static const String assistant = 'assistant';
  static const String crew = 'crew';

  static const List<String> all = [
    photographerVideographer,
    models,
    editor,
    assistant,
    crew,
  ];

  /// Normalizes legacy or alias strings to a valid backend enum value.
  static String normalize(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'photographer_videographer':
      case 'photographer/videographer':
      case 'photographer':
      case 'videographer':
        return photographerVideographer;
      case 'models':
      case 'model':
        return models;
      case 'editor':
        return editor;
      case 'assistant':
        return assistant;
      case 'crew':
      default:
        return crew;
    }
  }

  static String label(String? designation) {
    switch (designation?.trim().toLowerCase()) {
      case photographerVideographer:
      case 'photographer':
      case 'videographer':
        return 'Photographer/Videographer';
      case models:
      case 'model':
        return 'Models';
      case editor:
        return 'Editor';
      case assistant:
        return 'Assistant';
      case 'hr':
        return 'HR';
      case 'manager':
        return 'Manager';
      case crew:
      case 'other':
      case null:
      case '':
        return 'Crew';
      default:
        return designation!;
    }
  }
}

/// Live crew presence statuses matching `USER_PRESENCE_STATUSES` in `ipopi-shoot`.
class PresenceConstants {
  PresenceConstants._();

  static const String available = 'available';
  static const String enRoute = 'en_route';
  static const String onSite = 'on_site';
  static const String onBreak = 'on_break';
  static const String completed = 'completed';
  static const String offDuty = 'off_duty';

  static const List<String> all = [
    onSite,
    enRoute,
    available,
    onBreak,
    completed,
    offDuty,
  ];

  static const int maxSitePhotosPerCheckIn = 3;

  static String label(String? status) {
    switch (status) {
      case onSite:
        return 'On Site';
      case enRoute:
        return 'En Route';
      case available:
        return 'Available';
      case onBreak:
        return 'On Break';
      case completed:
        return 'Completed';
      case offDuty:
      case null:
      case '':
        return 'Off Duty';
      default:
        return status;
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

class ExpenseConstants {
  ExpenseConstants._();

  // Categories
  static const String catTravel = 'travel';
  static const String catFood = 'food';
  static const String catAccommodation = 'accommodation';
  static const String catEquipment = 'equipment';
  static const String catProps = 'props';
  static const String catWardrobe = 'wardrobe';
  static const String catMakeup = 'makeup';
  static const String catStudio = 'studio';
  static const String catOther = 'other';

  static const List<String> categories = [
    catTravel,
    catFood,
    catAccommodation,
    catEquipment,
    catProps,
    catWardrobe,
    catMakeup,
    catStudio,
    catOther,
  ];

  // Statuses
  static const String statusPending = 'pending';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';

  static const List<String> statuses = [
    statusPending,
    statusApproved,
    statusRejected,
  ];

  static const int maxBillsPerExpense = 5;
  static const String defaultCurrency = 'INR';

  static String categoryLabel(String category) {
    switch (category) {
      case catTravel:
        return 'Travel';
      case catFood:
        return 'Food';
      case catAccommodation:
        return 'Accommodation';
      case catEquipment:
        return 'Equipment';
      case catProps:
        return 'Props';
      case catWardrobe:
        return 'Wardrobe';
      case catMakeup:
        return 'Makeup';
      case catStudio:
        return 'Studio';
      case catOther:
        return 'Other';
      default:
        return category;
    }
  }

  static String statusLabel(String status) {
    switch (status) {
      case statusPending:
        return 'Pending';
      case statusApproved:
        return 'Approved';
      case statusRejected:
        return 'Rejected';
      default:
        return status;
    }
  }

  static String formatAmount(num amount, {String currency = defaultCurrency}) {
    final symbol = currency.toUpperCase() == 'INR' ? '₹' : '$currency ';
    final value = amount.toDouble();
    final isWhole = value == value.roundToDouble();
    final raw = isWhole ? value.toInt().toString() : value.toStringAsFixed(2);
    final parts = raw.split('.');
    final digits = parts[0];
    final formattedInt = _formatIndianDigits(digits);
    return parts.length > 1
        ? '$symbol$formattedInt.${parts[1]}'
        : '$symbol$formattedInt';
  }

  static String _formatIndianDigits(String digits) {
    final negative = digits.startsWith('-');
    final clean = negative ? digits.substring(1) : digits;
    if (clean.length <= 3) {
      return negative ? '-$clean' : clean;
    }
    final lastThree = clean.substring(clean.length - 3);
    String rest = clean.substring(0, clean.length - 3);
    final groups = <String>[];
    while (rest.length > 2) {
      groups.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) {
      groups.insert(0, rest);
    }
    final joined = '${groups.join(',')},$lastThree';
    return negative ? '-$joined' : joined;
  }
}
