import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/calendar_event_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/status_pill.dart';

class EventTileCard extends StatelessWidget {
  final CalendarEventModel event;
  final bool isProcessing;
  final bool canUpdateStatus;
  final VoidCallback onTap;
  final ValueChanged<String>? onStatusSelected;
  final VoidCallback? onCheckIn;

  const EventTileCard({
    super.key,
    required this.event,
    required this.isProcessing,
    this.canUpdateStatus = true,
    required this.onTap,
    this.onStatusSelected,
    this.onCheckIn,
  });

  (Color, Color) _statusPalette(String status) {
    switch (status) {
      case CalendarConstants.statusCompleted:
        return (AppColors.success, AppColors.successLight);
      case CalendarConstants.statusInProgress:
        return (AppColors.teamLeaderBadge, AppColors.teamLeaderBg);
      case CalendarConstants.statusCancelled:
        return (AppColors.error, AppColors.errorLight);
      default:
        return (AppColors.primaryYellowText, AppColors.primaryYellowLight);
    }
  }

  IconData _typeIcon(String eventType) {
    switch (eventType) {
      case CalendarConstants.typeShoot:
        return Icons.videocam_outlined;
      case CalendarConstants.typeMeeting:
        return Icons.groups_2_outlined;
      case CalendarConstants.typeEditing:
        return Icons.movie_edit;
      case CalendarConstants.typeDelivery:
        return Icons.cloud_done_outlined;
      case CalendarConstants.typeDeadline:
        return Icons.flag_outlined;
      case CalendarConstants.typeReminder:
        return Icons.notifications_active_outlined;
      default:
        return Icons.event_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final (statusColor, statusBg) = _statusPalette(event.status);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      child: AppSurfaceCard(
        padding: AppPadding.all(AppSizes.size16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primaryYellowLight,
                    borderRadius:
                        BorderRadius.circular(AppSizes.borderRadiusMd),
                  ),
                  child: Icon(
                    _typeIcon(event.eventType),
                    color: AppColors.primaryYellowText,
                    size: AppSizes.size20,
                  ),
                ),
                AppSizes.widthSpace12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSizes.size8,
                        runSpacing: AppSizes.size6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            CalendarConstants.typeLabel(event.eventType)
                                .toUpperCase(),
                            style: AppTextThemes.secondary11Medium,
                          ),
                          StatusPill(
                            label: CalendarConstants.statusLabel(event.status),
                            color: statusColor,
                            backgroundColor: statusBg,
                          ),
                          if (event.priority ==
                                  CalendarConstants.priorityHigh ||
                              event.priority ==
                                  CalendarConstants.priorityUrgent)
                            StatusPill(
                              label: CalendarConstants.priorityLabel(
                                event.priority,
                              ),
                              color: AppColors.error,
                              backgroundColor: AppColors.errorLight,
                            ),
                          if (event.siteCheckIns.isNotEmpty)
                            StatusPill(
                              label:
                                  'Site Photo Verified (${event.siteCheckIns.length})',
                              color: AppColors.success,
                              backgroundColor: AppColors.successLight,
                            )
                          else if (event.eventType ==
                                  CalendarConstants.typeShoot &&
                              event.status != CalendarConstants.statusCancelled)
                            const StatusPill(
                              label: 'Awaiting Site Photo',
                              color: AppColors.warning,
                              backgroundColor: AppColors.warningLight,
                            ),
                        ],
                      ),
                      AppSizes.heightSpace6,
                      Text(
                        event.title,
                        style: AppTextThemes.primary16Bold,
                      ),
                    ],
                  ),
                ),
                if (isProcessing)
                  Padding(
                    padding: AppPadding.all(AppSizes.size8),
                    child:
                        const AppLoader(size: AppSizes.size18, strokeWidth: 2),
                  )
                else if (canUpdateStatus && onStatusSelected != null)
                  PopupMenuButton<String>(
                    tooltip: 'Update Status',
                    onSelected: onStatusSelected,
                    itemBuilder: (_) => CalendarConstants.statuses
                        .where((s) => s != event.status)
                        .map(
                          (status) => PopupMenuItem<String>(
                            value: status,
                            child: Text(
                              'Mark ${CalendarConstants.statusLabel(status)}',
                              style: AppTextThemes.primary13Medium,
                            ),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
            AppSizes.heightSpace12,
            Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: AppSizes.size16,
                  color: AppColors.textSecondary,
                ),
                AppSizes.widthSpace6,
                Expanded(
                  child: Text(
                    AppDateFormatter.formatRange(
                      event.startAt,
                      event.endAt,
                      isAllDay: event.isAllDay,
                    ),
                    style: AppTextThemes.secondary12Medium,
                  ),
                ),
              ],
            ),
            if (event.location != null && event.location!.isNotEmpty) ...[
              AppSizes.heightSpace6,
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: AppSizes.size16,
                    color: AppColors.textSecondary,
                  ),
                  AppSizes.widthSpace6,
                  Expanded(
                    child: Text(
                      event.location!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextThemes.secondary12Regular,
                    ),
                  ),
                ],
              ),
            ],
            if (event.clientName != null && event.clientName!.isNotEmpty) ...[
              AppSizes.heightSpace6,
              Row(
                children: [
                  const Icon(
                    Icons.business_center_outlined,
                    size: AppSizes.size16,
                    color: AppColors.textSecondary,
                  ),
                  AppSizes.widthSpace6,
                  Expanded(
                    child: Text(
                      'Client: ${event.clientName!}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextThemes.secondary12Regular,
                    ),
                  ),
                ],
              ),
            ],
            if (event.assignees.isNotEmpty) ...[
              AppSizes.heightSpace10,
              Wrap(
                spacing: AppSizes.size6,
                runSpacing: AppSizes.size6,
                children: event.assignees
                    .take(4)
                    .map(
                      (u) => Container(
                        padding: AppPadding.symmetric(
                          horizontal: AppSizes.size8,
                          vertical: AppSizes.size4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.fieldFill,
                          borderRadius: BorderRadius.circular(AppSizes.size12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          u.name.isNotEmpty ? u.name : 'Assigned Crew',
                          style: AppTextThemes.secondary11Medium,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
            if (onCheckIn != null &&
                event.status != CalendarConstants.statusCancelled) ...[
              AppSizes.heightSpace12,
              const Divider(height: 1),
              AppSizes.heightSpace10,
              AppButton(
                height: 36,
                borderRadius: AppSizes.borderRadiusPill,
                backgroundColor: AppColors.primaryYellowLight,
                borderColor: AppColors.primaryYellowBorder,
                textStyle: AppTextThemes.primary12Bold,
                icon: const Icon(
                  Icons.add_location_alt_outlined,
                  size: AppSizes.size16,
                  color: AppColors.textPrimary,
                ),
                label: 'Confirm Site Location & Photo',
                onPressed: onCheckIn,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
