import 'package:flutter_bloc/flutter_bloc.dart';

import '../../services/api_service.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final ApiService apiService;

  NotificationBloc({required this.apiService})
      : super(const NotificationState()) {
    on<NotificationsFetchRequested>(_onFetchNotifications);
    on<NotificationMarkReadRequested>(_onMarkRead);
    on<NotificationsMarkAllReadRequested>(_onMarkAllRead);
    on<NotificationTestPushRequested>(_onTestPush);
    on<NotificationFcmSaveRequested>(_onSaveFcmToken);
    on<NotificationFcmRemoveRequested>(_onRemoveFcmToken);
    on<NotificationDevicesFetchRequested>(_onFetchDevices);
    on<NotificationStateCleared>(_onClearState);
  }

  Future<void> _onFetchNotifications(
    NotificationsFetchRequested event,
    Emitter<NotificationState> emit,
  ) async {
    final nextUnreadOnly = event.unreadOnly ?? state.unreadOnlyFilter;
    emit(
      state.copyWith(
        isLoading: !event.silent,
        unreadOnlyFilter: nextUnreadOnly,
        clearError: true,
        clearSuccess: true,
      ),
    );

    try {
      final result = await apiService.listNotifications(
        unreadOnly: nextUnreadOnly ? true : null,
        page: event.page,
      );
      emit(
        state.copyWith(
          isLoading: false,
          notifications: result.notifications,
          unreadCount: result.unreadCount,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: event.silent ? null : e.toString(),
        ),
      );
    }
  }

  Future<void> _onMarkRead(
    NotificationMarkReadRequested event,
    Emitter<NotificationState> emit,
  ) async {
    emit(state.copyWith(clearError: true, clearSuccess: true));
    try {
      await apiService.markNotificationRead(event.notificationId);
      final updated = state.notifications
          .map((n) => n.id == event.notificationId ? n.copyAsRead() : n)
          .toList();
      final filtered = state.unreadOnlyFilter
          ? updated.where((n) => !n.isRead).toList()
          : updated;
      final nextUnread = (state.unreadCount - 1).clamp(0, 9999);

      emit(
        state.copyWith(
          notifications: filtered,
          unreadCount: nextUnread,
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onMarkAllRead(
    NotificationsMarkAllReadRequested event,
    Emitter<NotificationState> emit,
  ) async {
    emit(state.copyWith(clearError: true, clearSuccess: true));
    try {
      await apiService.markAllNotificationsRead();
      final updated = state.unreadOnlyFilter
          ? const <Never>[]
          : state.notifications.map((n) => n.copyAsRead()).toList();
      emit(
        state.copyWith(
          notifications: updated,
          unreadCount: 0,
          successMessage: 'All notifications marked as read',
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onTestPush(
    NotificationTestPushRequested event,
    Emitter<NotificationState> emit,
  ) async {
    emit(
      state.copyWith(
        isSendingTestPush: true,
        clearError: true,
        clearSuccess: true,
      ),
    );
    try {
      final msg = await apiService.sendTestPush();
      final refreshed = await apiService.listNotifications(
        unreadOnly: state.unreadOnlyFilter ? true : null,
      );
      emit(
        state.copyWith(
          isSendingTestPush: false,
          notifications: refreshed.notifications,
          unreadCount: refreshed.unreadCount,
          successMessage: msg,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSendingTestPush: false,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onSaveFcmToken(
    NotificationFcmSaveRequested event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await apiService.saveFcmToken(
        fcmToken: event.fcmToken,
        platform: event.platform,
        deviceId: event.deviceId,
        deviceName: event.deviceName,
      );
      final devices = await apiService.listRegisteredDevices();
      emit(
        state.copyWith(
          devices: devices,
          successMessage: 'Push device registered',
        ),
      );
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> _onRemoveFcmToken(
    NotificationFcmRemoveRequested event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await apiService.deleteFcmToken(event.fcmToken);
    } catch (_) {}
  }

  Future<void> _onFetchDevices(
    NotificationDevicesFetchRequested event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final devices = await apiService.listRegisteredDevices();
      emit(state.copyWith(devices: devices));
    } catch (_) {}
  }

  void _onClearState(
    NotificationStateCleared event,
    Emitter<NotificationState> emit,
  ) {
    emit(const NotificationState());
  }
}
