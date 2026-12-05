import 'package:equatable/equatable.dart';

import '../../models/notification_model.dart';

class NotificationState extends Equatable {
  final bool isLoading;
  final bool isSendingTestPush;
  final List<NotificationModel> notifications;
  final List<RegisteredDeviceModel> devices;
  final int unreadCount;
  final bool unreadOnlyFilter;
  final String? errorMessage;
  final String? successMessage;

  const NotificationState({
    this.isLoading = false,
    this.isSendingTestPush = false,
    this.notifications = const [],
    this.devices = const [],
    this.unreadCount = 0,
    this.unreadOnlyFilter = false,
    this.errorMessage,
    this.successMessage,
  });

  NotificationState copyWith({
    bool? isLoading,
    bool? isSendingTestPush,
    List<NotificationModel>? notifications,
    List<RegisteredDeviceModel>? devices,
    int? unreadCount,
    bool? unreadOnlyFilter,
    String? errorMessage,
    bool clearError = false,
    String? successMessage,
    bool clearSuccess = false,
  }) {
    return NotificationState(
      isLoading: isLoading ?? this.isLoading,
      isSendingTestPush: isSendingTestPush ?? this.isSendingTestPush,
      notifications: notifications ?? this.notifications,
      devices: devices ?? this.devices,
      unreadCount: unreadCount ?? this.unreadCount,
      unreadOnlyFilter: unreadOnlyFilter ?? this.unreadOnlyFilter,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSendingTestPush,
        notifications,
        devices,
        unreadCount,
        unreadOnlyFilter,
        errorMessage,
        successMessage,
      ];
}
