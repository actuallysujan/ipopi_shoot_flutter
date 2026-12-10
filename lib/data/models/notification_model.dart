import 'package:equatable/equatable.dart';

class NotificationEventSummary extends Equatable {
  final String id;
  final String title;
  final String eventType;
  final DateTime? startAt;
  final String? location;
  final String status;

  const NotificationEventSummary({
    required this.id,
    required this.title,
    required this.eventType,
    this.startAt,
    this.location,
    required this.status,
  });

  factory NotificationEventSummary.fromJson(Map<String, dynamic> json) {
    return NotificationEventSummary(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      eventType: (json['eventType'] ?? 'shoot').toString(),
      startAt: json['startAt'] != null
          ? DateTime.tryParse(json['startAt'].toString())?.toLocal()
          : null,
      location: json['location']?.toString(),
      status: (json['status'] ?? 'scheduled').toString(),
    );
  }

  @override
  List<Object?> get props => [id, title, eventType, startAt, location, status];
}

class NotificationExpenseSummary extends Equatable {
  final String id;
  final String title;
  final double amount;
  final String currency;
  final String status;

  const NotificationExpenseSummary({
    required this.id,
    required this.title,
    required this.amount,
    required this.currency,
    required this.status,
  });

  factory NotificationExpenseSummary.fromJson(Map<String, dynamic> json) {
    return NotificationExpenseSummary(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] ?? 'INR').toString(),
      status: (json['status'] ?? 'pending').toString(),
    );
  }

  @override
  List<Object?> get props => [id, title, amount, currency, status];
}

class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String body;
  final String type;
  final bool isRead;
  final DateTime? readAt;
  final DateTime? createdAt;
  final String? eventId;
  final NotificationEventSummary? event;
  final String? expenseId;
  final NotificationExpenseSummary? expense;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    this.readAt,
    this.createdAt,
    this.eventId,
    this.event,
    this.expenseId,
    this.expense,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    String? resolvedEventId;
    NotificationEventSummary? eventSummary;

    final rawEvent = json['event'];
    if (rawEvent is Map) {
      eventSummary = NotificationEventSummary.fromJson(
        Map<String, dynamic>.from(rawEvent),
      );
      resolvedEventId = eventSummary.id;
    } else if (rawEvent is String && rawEvent.isNotEmpty) {
      resolvedEventId = rawEvent;
    }

    String? resolvedExpenseId;
    NotificationExpenseSummary? expenseSummary;
    final rawExpense = json['expense'];
    if (rawExpense is Map) {
      expenseSummary = NotificationExpenseSummary.fromJson(
        Map<String, dynamic>.from(rawExpense),
      );
      resolvedExpenseId = expenseSummary.id;
    } else if (rawExpense is String && rawExpense.isNotEmpty) {
      resolvedExpenseId = rawExpense;
    }

    return NotificationModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      type: (json['type'] ?? 'event_reminder').toString(),
      isRead: json['isRead'] == true,
      readAt: json['readAt'] != null
          ? DateTime.tryParse(json['readAt'].toString())?.toLocal()
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())?.toLocal()
          : null,
      eventId: resolvedEventId,
      event: eventSummary,
      expenseId: resolvedExpenseId,
      expense: expenseSummary,
    );
  }

  NotificationModel copyAsRead() {
    return NotificationModel(
      id: id,
      title: title,
      body: body,
      type: type,
      isRead: true,
      readAt: DateTime.now(),
      createdAt: createdAt,
      eventId: eventId,
      event: event,
      expenseId: expenseId,
      expense: expense,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        body,
        type,
        isRead,
        readAt,
        createdAt,
        eventId,
        event,
        expenseId,
        expense,
      ];
}

class RegisteredDeviceModel extends Equatable {
  final String platform;
  final String? deviceId;
  final String? deviceName;
  final String tokenPreview;
  final DateTime? updatedAt;

  const RegisteredDeviceModel({
    required this.platform,
    this.deviceId,
    this.deviceName,
    required this.tokenPreview,
    this.updatedAt,
  });

  factory RegisteredDeviceModel.fromJson(Map<String, dynamic> json) {
    return RegisteredDeviceModel(
      platform: (json['platform'] ?? 'other').toString(),
      deviceId: json['deviceId']?.toString(),
      deviceName: json['deviceName']?.toString(),
      tokenPreview: (json['tokenPreview'] ?? '***').toString(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())?.toLocal()
          : null,
    );
  }

  @override
  List<Object?> get props => [
        platform,
        deviceId,
        deviceName,
        tokenPreview,
        updatedAt,
      ];
}

class NotificationsPageResult extends Equatable {
  final List<NotificationModel> notifications;
  final int unreadCount;
  final int page;
  final int totalPages;
  final int total;

  const NotificationsPageResult({
    required this.notifications,
    required this.unreadCount,
    required this.page,
    required this.totalPages,
    required this.total,
  });

  @override
  List<Object?> get props => [
        notifications,
        unreadCount,
        page,
        totalPages,
        total,
      ];
}
