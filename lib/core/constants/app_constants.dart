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
  static const String hr = 'hr';
  static const String teamLeader = 'team_leader';
  static const String teamMember = 'team_member';

  static const List<String> all = [
    superAdmin,
    hr,
    teamLeader,
    teamMember,
  ];

  static bool canReviewExpenses(String role) =>
      role == superAdmin || role == hr;

  static bool canSubmitExpenses(String role) =>
      role == teamLeader || role == teamMember;

  static bool canViewTeamDirectory(String role) =>
      role == superAdmin || role == hr || role == teamLeader;

  static bool canCreateOrManageUsers(String role) =>
      role == superAdmin || role == teamLeader;

  static bool canUpdateDesignations(String role) =>
      role == superAdmin || role == hr || role == teamLeader;

  static String label(String role) {
    switch (role) {
      case superAdmin:
        return 'Super Admin';
      case hr:
        return 'HR';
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
        return 'Full oversight across shoots, crew, HR & expense approvals';
      case hr:
        return 'Review crew expense bills, approvals, ledgers & shoot schedules';
      case teamLeader:
        return 'Manage assigned shoot schedules, crew members & team expenses';
      case teamMember:
        return 'Track your shoot assignments & submit production bill expenses';
      default:
        return 'IPOPI Shoot Workspace';
    }
  }
}

class AppDesignations {
  AppDesignations._();

  static const String photographer = 'photographer';
  static const String model = 'model';
  static const String videographer = 'videographer';
  static const String editor = 'editor';
  static const String stylist = 'stylist';
  static const String makeupArtist = 'makeup_artist';
  static const String assistant = 'assistant';
  static const String hr = 'hr';
  static const String manager = 'manager';
  static const String other = 'other';

  static const List<String> all = [
    photographer,
    model,
    videographer,
    editor,
    stylist,
    makeupArtist,
    assistant,
    hr,
    manager,
    other,
  ];

  static String label(String? designation) {
    switch (designation) {
      case photographer:
        return 'Photographer';
      case model:
        return 'Model';
      case videographer:
        return 'Videographer';
      case editor:
        return 'Editor';
      case stylist:
        return 'Stylist';
      case makeupArtist:
        return 'Makeup Artist';
      case assistant:
        return 'Assistant';
      case hr:
        return 'HR';
      case manager:
        return 'Manager';
      case other:
      case null:
      case '':
        return 'Crew';
      default:
        return designation;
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
