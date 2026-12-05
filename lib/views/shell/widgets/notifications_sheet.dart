import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/bloc/notification/notification_bloc.dart';
import '../../../data/bloc/notification/notification_event.dart';
import '../../../data/bloc/notification/notification_state.dart';
import '../../../data/models/notification_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loader.dart';

/// Clean bottom sheet integrating `/api/v1/notifications`, `/read-all`, `/:id/read`,
/// `/devices`, and `/test-push`.
class NotificationsSheet extends StatelessWidget {
  const NotificationsSheet({super.key});

  static Future<void> show(BuildContext context) {
    final notifBloc = context.read<NotificationBloc>()
      ..add(const NotificationsFetchRequested())
      ..add(const NotificationDevicesFetchRequested());

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<NotificationBloc>.value(
        value: notifBloc,
        child: const NotificationsSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            return Padding(
              padding: AppPadding.symmetric(horizontal: AppSizes.size20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSizes.heightSpace12,
                  Center(
                    child: Container(
                      width: 40,
                      height: AppSizes.size4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(AppSizes.size4),
                      ),
                    ),
                  ),
                  AppSizes.heightSpace16,

                  // Header & Mark All Read
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Notifications',
                            style: AppTextThemes.primary20Bold,
                          ),
                          if (state.unreadCount > 0) ...[
                            AppSizes.widthSpace8,
                            Container(
                              padding: AppPadding.symmetric(
                                horizontal: AppSizes.size8,
                                vertical: AppSizes.size2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryYellow,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.borderRadiusPill,
                                ),
                              ),
                              child: Text(
                                '${state.unreadCount} new',
                                style: AppTextThemes.primary11Bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                      if (state.unreadCount > 0)
                        TextButton(
                          onPressed: () {
                            context.read<NotificationBloc>().add(
                                  const NotificationsMarkAllReadRequested(),
                                );
                          },
                          child: const Text(
                            'Mark all read',
                            style: AppTextThemes.primary12Bold,
                          ),
                        ),
                    ],
                  ),

                  // Filter & Test Push Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      FilterChip(
                        label: const Text('Unread Only'),
                        selected: state.unreadOnlyFilter,
                        selectedColor: AppColors.primaryYellow,
                        backgroundColor: AppColors.fieldFill,
                        checkmarkColor: AppColors.textPrimary,
                        side: BorderSide(
                          color: state.unreadOnlyFilter
                              ? AppColors.primaryYellow
                              : AppColors.border,
                        ),
                        labelStyle: state.unreadOnlyFilter
                            ? AppTextThemes.primary12Bold
                            : AppTextThemes.secondary12Medium,
                        onSelected: (selected) {
                          context.read<NotificationBloc>().add(
                                NotificationsFetchRequested(
                                  unreadOnly: selected,
                                ),
                              );
                        },
                      ),
                      AppButton(
                        width: 145,
                        height: 36,
                        borderRadius: AppSizes.borderRadiusPill,
                        backgroundColor: AppColors.fieldFill,
                        borderColor: AppColors.border,
                        textStyle: AppTextThemes.primary12Bold,
                        isLoading: state.isSendingTestPush,
                        loadingLabel: 'Sending...',
                        icon: const Icon(
                          Icons.notifications_active_outlined,
                          size: AppSizes.size16,
                          color: AppColors.textPrimary,
                        ),
                        label: 'Test Push',
                        onPressed: () {
                          context
                              .read<NotificationBloc>()
                              .add(const NotificationTestPushRequested());
                        },
                      ),
                    ],
                  ),
                  const Divider(height: AppSizes.size20),

                  Expanded(
                    child: state.isLoading
                        ? const Center(child: AppLoader(size: 28))
                        : state.notifications.isEmpty
                            ? const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.notifications_none_rounded,
                                      size: 44,
                                      color: AppColors.textSecondary,
                                    ),
                                    AppSizes.heightSpace10,
                                    Text(
                                      'You are all caught up!',
                                      style: AppTextThemes.secondary14Regular,
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                controller: scrollController,
                                padding: AppPadding.only(
                                  bottom: AppSizes.size24,
                                ),
                                itemCount: state.notifications.length,
                                separatorBuilder: (_, _) =>
                                    AppSizes.heightSpace10,
                                itemBuilder: (context, index) {
                                  final item = state.notifications[index];
                                  return _NotificationTile(item: item);
                                },
                              ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel item;

  const _NotificationTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.isRead
          ? null
          : () {
              context
                  .read<NotificationBloc>()
                  .add(NotificationMarkReadRequested(item.id));
            },
      borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
      child: Container(
        padding: AppPadding.all(AppSizes.size14),
        decoration: BoxDecoration(
          color: item.isRead ? AppColors.white : AppColors.primaryYellowLight,
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
          border: Border.all(
            color:
                item.isRead ? AppColors.border : AppColors.primaryYellowBorder,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: item.isRead
                    ? AppColors.fieldFill
                    : AppColors.primaryYellow,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_outlined,
                size: AppSizes.size18,
                color: AppColors.textPrimary,
              ),
            ),
            AppSizes.widthSpace12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: item.isRead
                              ? AppTextThemes.primary14Medium
                              : AppTextThemes.primary14Bold,
                        ),
                      ),
                      Text(
                        AppDateFormatter.formatRelative(item.createdAt),
                        style: AppTextThemes.secondary11Regular,
                      ),
                    ],
                  ),
                  AppSizes.heightSpace4,
                  Text(item.body, style: AppTextThemes.secondary13Regular),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
