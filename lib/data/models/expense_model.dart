import 'dart:typed_data';

import 'package:equatable/equatable.dart';

import '../../core/constants/app_constants.dart';

/// Local picked bill file ready for `multipart/form-data` upload.
class PickedBillFile extends Equatable {
  final String fileName;
  final String mimeType;
  final Uint8List bytes;

  const PickedBillFile({
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  int get sizeBytes => bytes.length;

  bool get isImage => mimeType.toLowerCase().startsWith('image/');

  @override
  List<Object?> get props => [fileName, mimeType, bytes.length];
}

class ExpenseUserSummary extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String designation;
  final bool isActive;

  const ExpenseUserSummary({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.role,
    this.designation = AppDesignations.other,
    this.isActive = true,
  });

  factory ExpenseUserSummary.fromJson(Map<String, dynamic> json) {
    return ExpenseUserSummary(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      role: (json['role'] ?? AppRoles.teamMember).toString(),
      designation: (json['designation'] ?? AppDesignations.other).toString(),
      isActive: json['isActive'] ?? true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        role,
        designation,
        isActive,
      ];
}

class ExpenseShootSummary extends Equatable {
  final String id;
  final String title;
  final String eventType;
  final DateTime? startAt;
  final DateTime? endAt;
  final String? location;

  const ExpenseShootSummary({
    required this.id,
    required this.title,
    this.eventType = CalendarConstants.typeShoot,
    this.startAt,
    this.endAt,
    this.location,
  });

  factory ExpenseShootSummary.fromJson(Map<String, dynamic> json) {
    return ExpenseShootSummary(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      eventType: (json['eventType'] ?? CalendarConstants.typeShoot).toString(),
      startAt: json['startAt'] != null
          ? DateTime.tryParse(json['startAt'].toString())?.toLocal()
          : null,
      endAt: json['endAt'] != null
          ? DateTime.tryParse(json['endAt'].toString())?.toLocal()
          : null,
      location: json['location']?.toString(),
    );
  }

  @override
  List<Object?> get props => [id, title, eventType, startAt, endAt, location];
}

class ExpenseBillAttachment extends Equatable {
  final String id;
  final String url;
  final String storagePath;
  final String fileName;
  final String mimeType;
  final int sizeBytes;
  final DateTime? uploadedAt;

  const ExpenseBillAttachment({
    required this.id,
    required this.url,
    required this.storagePath,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    this.uploadedAt,
  });

  bool get isPdf =>
      mimeType.toLowerCase().contains('pdf') ||
      fileName.toLowerCase().endsWith('.pdf');

  factory ExpenseBillAttachment.fromJson(Map<String, dynamic> json) {
    return ExpenseBillAttachment(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
      storagePath: (json['storagePath'] ?? '').toString(),
      fileName: (json['fileName'] ?? 'bill.jpg').toString(),
      mimeType: (json['mimeType'] ?? 'image/jpeg').toString(),
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      uploadedAt: json['uploadedAt'] != null
          ? DateTime.tryParse(json['uploadedAt'].toString())?.toLocal()
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        url,
        storagePath,
        fileName,
        mimeType,
        sizeBytes,
        uploadedAt,
      ];
}

class ExpenseTimestampParts extends Equatable {
  final String date;
  final String time;
  final String formatted;
  final String timezone;

  const ExpenseTimestampParts({
    required this.date,
    required this.time,
    required this.formatted,
    required this.timezone,
  });

  factory ExpenseTimestampParts.fromJson(Map<String, dynamic> json) {
    return ExpenseTimestampParts(
      date: (json['date'] ?? '').toString(),
      time: (json['time'] ?? '').toString(),
      formatted: (json['formatted'] ?? '').toString(),
      timezone: (json['timezone'] ?? 'Asia/Kolkata').toString(),
    );
  }

  @override
  List<Object?> get props => [date, time, formatted, timezone];
}

class ExpenseModel extends Equatable {
  final String id;
  final String userId;
  final ExpenseUserSummary? user;
  final String userDesignation;
  final String title;
  final String description;
  final String category;
  final double amount;
  final String currency;
  final DateTime expenseDate;
  final String timezone;
  final String? shootEventId;
  final ExpenseShootSummary? shootEvent;
  final List<ExpenseBillAttachment> bills;
  final String status;
  final DateTime? submittedAt;
  final ExpenseUserSummary? reviewedBy;
  final DateTime? reviewedAt;
  final String? reviewComment;
  final ExpenseTimestampParts? expenseDateTime;
  final ExpenseTimestampParts? submittedDateTime;
  final ExpenseTimestampParts? reviewedDateTime;
  final DateTime? createdAt;

  const ExpenseModel({
    required this.id,
    required this.userId,
    this.user,
    this.userDesignation = AppDesignations.other,
    required this.title,
    this.description = '',
    this.category = ExpenseConstants.catOther,
    required this.amount,
    this.currency = ExpenseConstants.defaultCurrency,
    required this.expenseDate,
    this.timezone = 'Asia/Kolkata',
    this.shootEventId,
    this.shootEvent,
    this.bills = const [],
    this.status = ExpenseConstants.statusPending,
    this.submittedAt,
    this.reviewedBy,
    this.reviewedAt,
    this.reviewComment,
    this.expenseDateTime,
    this.submittedDateTime,
    this.reviewedDateTime,
    this.createdAt,
  });

  bool get isPending => status == ExpenseConstants.statusPending;
  bool get isApproved => status == ExpenseConstants.statusApproved;
  bool get isRejected => status == ExpenseConstants.statusRejected;

  factory ExpenseModel.fromJson(Map<String, dynamic> json) {
    String parsedUserId = '';
    ExpenseUserSummary? parsedUser;
    final rawUser = json['user'];
    if (rawUser is Map) {
      parsedUser = ExpenseUserSummary.fromJson(
        Map<String, dynamic>.from(rawUser),
      );
      parsedUserId = parsedUser.id;
    } else if (rawUser != null) {
      parsedUserId = rawUser.toString();
    }

    String? parsedShootId;
    ExpenseShootSummary? parsedShoot;
    final rawShoot = json['shootEvent'];
    if (rawShoot is Map) {
      parsedShoot = ExpenseShootSummary.fromJson(
        Map<String, dynamic>.from(rawShoot),
      );
      parsedShootId = parsedShoot.id;
    } else if (rawShoot is String && rawShoot.isNotEmpty) {
      parsedShootId = rawShoot;
    }

    ExpenseUserSummary? parsedReviewer;
    final rawReviewer = json['reviewedBy'];
    if (rawReviewer is Map) {
      parsedReviewer = ExpenseUserSummary.fromJson(
        Map<String, dynamic>.from(rawReviewer),
      );
    }

    final rawBills = (json['bills'] as List?) ?? const [];

    return ExpenseModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      userId: parsedUserId,
      user: parsedUser,
      userDesignation: (json['userDesignation'] ??
              parsedUser?.designation ??
              AppDesignations.other)
          .toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      category: (json['category'] ?? ExpenseConstants.catOther).toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency:
          (json['currency'] ?? ExpenseConstants.defaultCurrency).toString(),
      expenseDate:
          DateTime.tryParse((json['expenseDate'] ?? '').toString())?.toLocal() ??
              DateTime.now(),
      timezone: (json['timezone'] ?? 'Asia/Kolkata').toString(),
      shootEventId: parsedShootId,
      shootEvent: parsedShoot,
      bills: rawBills
          .whereType<Map>()
          .map(
            (b) =>
                ExpenseBillAttachment.fromJson(Map<String, dynamic>.from(b)),
          )
          .toList(),
      status: (json['status'] ?? ExpenseConstants.statusPending).toString(),
      submittedAt: json['submittedAt'] != null
          ? DateTime.tryParse(json['submittedAt'].toString())?.toLocal()
          : null,
      reviewedBy: parsedReviewer,
      reviewedAt: json['reviewedAt'] != null
          ? DateTime.tryParse(json['reviewedAt'].toString())?.toLocal()
          : null,
      reviewComment: json['reviewComment']?.toString(),
      expenseDateTime: json['expenseDateTime'] is Map
          ? ExpenseTimestampParts.fromJson(
              Map<String, dynamic>.from(json['expenseDateTime'] as Map),
            )
          : null,
      submittedDateTime: json['submittedDateTime'] is Map
          ? ExpenseTimestampParts.fromJson(
              Map<String, dynamic>.from(json['submittedDateTime'] as Map),
            )
          : null,
      reviewedDateTime: json['reviewedDateTime'] is Map
          ? ExpenseTimestampParts.fromJson(
              Map<String, dynamic>.from(json['reviewedDateTime'] as Map),
            )
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())?.toLocal()
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        user,
        userDesignation,
        title,
        description,
        category,
        amount,
        currency,
        expenseDate,
        timezone,
        shootEventId,
        shootEvent,
        bills,
        status,
        submittedAt,
        reviewedBy,
        reviewedAt,
        reviewComment,
      ];
}

class ExpensesPageResult extends Equatable {
  final List<ExpenseModel> expenses;
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  const ExpensesPageResult({
    required this.expenses,
    this.page = 1,
    this.limit = 30,
    this.total = 0,
    this.totalPages = 1,
  });

  @override
  List<Object?> get props => [expenses, page, limit, total, totalPages];
}

class ExpenseAggregateStats extends Equatable {
  final double totalAmount;
  final double approvedAmount;
  final double pendingAmount;
  final double rejectedAmount;
  final int totalCount;
  final int approvedCount;
  final int pendingCount;
  final int rejectedCount;

  const ExpenseAggregateStats({
    this.totalAmount = 0,
    this.approvedAmount = 0,
    this.pendingAmount = 0,
    this.rejectedAmount = 0,
    this.totalCount = 0,
    this.approvedCount = 0,
    this.pendingCount = 0,
    this.rejectedCount = 0,
  });

  factory ExpenseAggregateStats.fromJson(Map<String, dynamic> json) {
    return ExpenseAggregateStats(
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      approvedAmount: (json['approvedAmount'] as num?)?.toDouble() ?? 0.0,
      pendingAmount: (json['pendingAmount'] as num?)?.toDouble() ?? 0.0,
      rejectedAmount: (json['rejectedAmount'] as num?)?.toDouble() ?? 0.0,
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
      approvedCount: (json['approvedCount'] as num?)?.toInt() ?? 0,
      pendingCount: (json['pendingCount'] as num?)?.toInt() ?? 0,
      rejectedCount: (json['rejectedCount'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        totalAmount,
        approvedAmount,
        pendingAmount,
        rejectedAmount,
        totalCount,
        approvedCount,
        pendingCount,
        rejectedCount,
      ];
}

class UserExpenseBreakdown extends Equatable {
  final ExpenseUserSummary user;
  final ExpenseAggregateStats stats;
  final DateTime? lastExpenseAt;

  const UserExpenseBreakdown({
    required this.user,
    required this.stats,
    this.lastExpenseAt,
  });

  factory UserExpenseBreakdown.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : <String, dynamic>{};
    return UserExpenseBreakdown(
      user: ExpenseUserSummary.fromJson(userMap),
      stats: ExpenseAggregateStats.fromJson(json),
      lastExpenseAt: json['lastExpenseAt'] != null
          ? DateTime.tryParse(json['lastExpenseAt'].toString())?.toLocal()
          : null,
    );
  }

  @override
  List<Object?> get props => [user, stats, lastExpenseAt];
}

class DesignationExpenseBreakdown extends Equatable {
  final String designation;
  final ExpenseAggregateStats stats;

  const DesignationExpenseBreakdown({
    required this.designation,
    required this.stats,
  });

  factory DesignationExpenseBreakdown.fromJson(Map<String, dynamic> json) {
    return DesignationExpenseBreakdown(
      designation:
          (json['designation'] ?? AppDesignations.other).toString(),
      stats: ExpenseAggregateStats.fromJson(json),
    );
  }

  @override
  List<Object?> get props => [designation, stats];
}

class CategoryExpenseBreakdown extends Equatable {
  final String category;
  final ExpenseAggregateStats stats;

  const CategoryExpenseBreakdown({
    required this.category,
    required this.stats,
  });

  factory CategoryExpenseBreakdown.fromJson(Map<String, dynamic> json) {
    return CategoryExpenseBreakdown(
      category: (json['category'] ?? ExpenseConstants.catOther).toString(),
      stats: ExpenseAggregateStats.fromJson(json),
    );
  }

  @override
  List<Object?> get props => [category, stats];
}

class ExpenseSummaryModel extends Equatable {
  final ExpenseAggregateStats totals;
  final List<UserExpenseBreakdown> byUser;
  final List<DesignationExpenseBreakdown> byDesignation;
  final List<CategoryExpenseBreakdown> byCategory;

  const ExpenseSummaryModel({
    this.totals = const ExpenseAggregateStats(),
    this.byUser = const [],
    this.byDesignation = const [],
    this.byCategory = const [],
  });

  factory ExpenseSummaryModel.fromJson(Map<String, dynamic> json) {
    final totalsMap = json['totals'] is Map
        ? Map<String, dynamic>.from(json['totals'] as Map)
        : <String, dynamic>{};
    final rawByUser = (json['byUser'] as List?) ?? const [];
    final rawByDesig = (json['byDesignation'] as List?) ?? const [];
    final rawByCat = (json['byCategory'] as List?) ?? const [];

    return ExpenseSummaryModel(
      totals: ExpenseAggregateStats.fromJson(totalsMap),
      byUser: rawByUser
          .whereType<Map>()
          .map(
            (e) => UserExpenseBreakdown.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList(),
      byDesignation: rawByDesig
          .whereType<Map>()
          .map(
            (e) => DesignationExpenseBreakdown.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
      byCategory: rawByCat
          .whereType<Map>()
          .map(
            (e) => CategoryExpenseBreakdown.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
    );
  }

  @override
  List<Object?> get props => [totals, byUser, byDesignation, byCategory];
}

class UserExpenseLedgerModel extends Equatable {
  final ExpenseUserSummary user;
  final ExpenseAggregateStats summary;
  final List<ExpenseModel> expenses;

  const UserExpenseLedgerModel({
    required this.user,
    required this.summary,
    required this.expenses,
  });

  factory UserExpenseLedgerModel.fromJson(Map<String, dynamic> json) {
    final userMap = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'] as Map)
        : <String, dynamic>{};
    final summaryMap = json['summary'] is Map
        ? Map<String, dynamic>.from(json['summary'] as Map)
        : <String, dynamic>{};
    final rawExpenses = (json['expenses'] as List?) ?? const [];

    return UserExpenseLedgerModel(
      user: ExpenseUserSummary.fromJson(userMap),
      summary: ExpenseAggregateStats.fromJson(summaryMap),
      expenses: rawExpenses
          .whereType<Map>()
          .map((e) => ExpenseModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [user, summary, expenses];
}
