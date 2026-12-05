import 'package:equatable/equatable.dart';

sealed class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class NotificationsFetchRequested extends NotificationEvent {
  final bool? unreadOnly;
  final int page;
  final bool silent;

  const NotificationsFetchRequested({
    this.unreadOnly,
    this.page = 1,
    this.silent = false,
  });

  @override
  List<Object?> get props => [unreadOnly, page, silent];
}

class NotificationMarkReadRequested extends NotificationEvent {
  final String notificationId;

  const NotificationMarkReadRequested(this.notificationId);

  @override
  List<Object?> get props => [notificationId];
}

class NotificationsMarkAllReadRequested extends NotificationEvent {
  const NotificationsMarkAllReadRequested();
}

class NotificationTestPushRequested extends NotificationEvent {
  const NotificationTestPushRequested();
}

class NotificationFcmSaveRequested extends NotificationEvent {
  final String fcmToken;
  final String platform;
  final String? deviceId;
  final String? deviceName;

  const NotificationFcmSaveRequested({
    required this.fcmToken,
    this.platform = 'android',
    this.deviceId,
    this.deviceName,
  });

  @override
  List<Object?> get props => [fcmToken, platform, deviceId, deviceName];
}

class NotificationFcmRemoveRequested extends NotificationEvent {
  final String? fcmToken;

  const NotificationFcmRemoveRequested([this.fcmToken]);

  @override
  List<Object?> get props => [fcmToken];
}

class NotificationDevicesFetchRequested extends NotificationEvent {
  const NotificationDevicesFetchRequested();
}

class NotificationStateCleared extends NotificationEvent {
  const NotificationStateCleared();
}
