import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/location_helper.dart';
import '../../../data/bloc/auth/auth_bloc.dart';
import '../../../data/bloc/calendar/calendar_bloc.dart';
import '../../../data/bloc/calendar/calendar_event.dart';
import '../../../data/bloc/calendar/calendar_state.dart';
import '../../../data/models/calendar_event_model.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/fullscreen_photo_viewer.dart';
import '../../widgets/status_pill.dart';
import 'event_form_sheet.dart';
import 'site_check_in_sheet.dart';

/// Organized detail bottom sheet fetching fresh event info (`GET /calendar/events/:id`),
/// displaying site location check-ins & confirmation photos, and enforcing strict RBAC.
class EventDetailSheet extends StatefulWidget {
  final CalendarEventModel initialEvent;
  final UserModel currentUser;
  final List<UserModel> assignableUsers;

  const EventDetailSheet({
    super.key,
    required this.initialEvent,
    required this.currentUser,
    required this.assignableUsers,
  });

  static Future<void> show(
    BuildContext context, {
    required CalendarEventModel event,
    required UserModel currentUser,
    required List<UserModel> assignableUsers,
  }) {
    final calendarBloc = context.read<CalendarBloc>()
      ..add(CalendarEventDetailRequested(event.id));
    final authBloc = context.read<AuthBloc>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider<CalendarBloc>.value(value: calendarBloc),
          BlocProvider<AuthBloc>.value(value: authBloc),
        ],
        child: EventDetailSheet(
          initialEvent: event,
          currentUser: currentUser,
          assignableUsers: assignableUsers,
        ),
      ),
    );
  }

  @override
  State<EventDetailSheet> createState() => _EventDetailSheetState();
}

class _EventDetailSheetState extends State<EventDetailSheet> {
  /// Only Super-Admin and Team Leader can edit/reschedule/delete shoots
  bool _canModifyShoot() =>
      AppRoles.canScheduleShoots(widget.currentUser.role);

  bool _canCheckIn(CalendarEventModel event) {
    final role = widget.currentUser.role;
    if (!AppRoles.canCheckInAtShootSite(role)) return false;
    if (role == AppRoles.superAdmin) return true;
    return event.isAssignedTo(widget.currentUser.id);
  }

  Future<void> _confirmDelete(CalendarEventModel event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Shoot / Event?'),
        content: Text(
          'Are you sure you want to permanently delete "${event.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          AppButton(
            width: 110,
            height: AppSizes.buttonHeightSm,
            label: 'Delete',
            backgroundColor: AppColors.error,
            textColor: AppColors.white,
            onPressed: () => Navigator.of(dialogCtx).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<CalendarBloc>().add(CalendarEventDeleteRequested(event.id));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalendarBloc, CalendarState>(
      builder: (context, state) {
        final event = (state.selectedEvent?.id == widget.initialEvent.id)
            ? state.selectedEvent!
            : (state.events
                    .where((e) => e.id == widget.initialEvent.id)
                    .firstOrNull ??
                widget.initialEvent);

        final canModify = _canModifyShoot();
        final canUpdateStatus =
            AppRoles.canUpdateShootStatus(widget.currentUser.role);
        final canCheckIn = _canCheckIn(event) &&
            event.status != CalendarConstants.statusCancelled;

        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.5,
          maxChildSize: 0.94,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: AppPadding.ltrb(
                AppSizes.size24,
                AppSizes.size16,
                AppSizes.size24,
                AppSizes.size28,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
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
                      AppSizes.heightSpace20,

                      Wrap(
                        spacing: AppSizes.size8,
                        runSpacing: AppSizes.size8,
                        children: [
                          StatusPill(
                            label: CalendarConstants.typeLabel(event.eventType),
                            color: AppColors.primaryYellowText,
                            backgroundColor: AppColors.primaryYellowLight,
                          ),
                          StatusPill(
                            label: CalendarConstants.statusLabel(event.status),
                            color: AppColors.teamLeaderBadge,
                            backgroundColor: AppColors.teamLeaderBg,
                          ),
                          StatusPill(
                            label:
                                'Priority: ${CalendarConstants.priorityLabel(event.priority)}',
                            color: AppColors.textPrimary,
                            backgroundColor: AppColors.fieldFill,
                          ),
                        ],
                      ),
                      AppSizes.heightSpace12,

                      Text(event.title, style: AppTextThemes.primary20Bold),
                      AppSizes.heightSpace12,

                      _DetailRow(
                        icon: Icons.schedule_rounded,
                        text: AppDateFormatter.formatRange(
                          event.startAt,
                          event.endAt,
                          isAllDay: event.isAllDay,
                        ),
                      ),
                      if (event.location != null &&
                          event.location!.isNotEmpty) ...[
                        AppSizes.heightSpace8,
                        Row(
                          children: [
                            Expanded(
                              child: _DetailRow(
                                icon: Icons.location_on_outlined,
                                text: event.location!,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => LocationHelper.openInMaps(
                                locationQuery: event.location,
                              ),
                              icon: const Icon(
                                Icons.map_outlined,
                                size: 15,
                                color: AppColors.textPrimary,
                              ),
                              label: const Text(
                                'Maps',
                                style: AppTextThemes.primary12Bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (event.clientName != null &&
                          event.clientName!.isNotEmpty) ...[
                        AppSizes.heightSpace8,
                        _DetailRow(
                          icon: Icons.business_center_outlined,
                          text: event.clientPhone != null &&
                                  event.clientPhone!.isNotEmpty
                              ? '${event.clientName!} • ${event.clientPhone!}'
                              : event.clientName!,
                        ),
                      ],

                      // Site Check-In CTA for Assigned User / Super-Admin
                      if (canCheckIn) ...[
                        AppSizes.heightSpace16,
                        AppButton(
                          height: AppSizes.buttonHeight,
                          borderRadius: AppSizes.borderRadiusPill,
                          icon: const Icon(
                            Icons.add_a_photo_outlined,
                            size: AppSizes.size18,
                            color: AppColors.textPrimary,
                          ),
                          label: 'Add Shoot Location & Site Photo',
                          onPressed: () => SiteCheckInSheet.show(
                            context,
                            event: event,
                          ),
                        ),
                      ],

                      if (event.description.isNotEmpty) ...[
                        const Divider(height: AppSizes.size28),
                        const Text(
                          'Notes & Call Sheet',
                          style: AppTextThemes.primary14Bold,
                        ),
                        AppSizes.heightSpace6,
                        Text(
                          event.description,
                          style: AppTextThemes.secondary14Regular,
                        ),
                      ],

                      if (event.assignees.isNotEmpty) ...[
                        const Divider(height: AppSizes.size28),
                        const Text(
                          'Assigned Crew',
                          style: AppTextThemes.primary14Bold,
                        ),
                        AppSizes.heightSpace10,
                        Wrap(
                          spacing: AppSizes.size8,
                          runSpacing: AppSizes.size8,
                          children: event.assignees.map((u) {
                            return Container(
                              padding: AppPadding.symmetric(
                                horizontal: AppSizes.size10,
                                vertical: AppSizes.size6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.fieldFill,
                                borderRadius: BorderRadius.circular(
                                  AppSizes.borderRadiusPill,
                                ),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                u.name.isNotEmpty ? u.name : u.email,
                                style: AppTextThemes.primary12Medium,
                              ),
                            );
                          }).toList(),
                        ),
                      ],

                      // Site Location Check-Ins & Confirmation Photos Section
                      const Divider(height: AppSizes.size28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Site Location Check-Ins (${event.siteCheckIns.length})',
                            style: AppTextThemes.primary14Bold,
                          ),
                        ],
                      ),
                      AppSizes.heightSpace10,

                      if (event.siteCheckIns.isEmpty)
                        Container(
                          padding: AppPadding.all(AppSizes.size14),
                          decoration: BoxDecoration(
                            color: AppColors.fieldFill,
                            borderRadius: BorderRadius.circular(
                              AppSizes.borderRadiusMd,
                            ),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Text(
                            'No crew site confirmation photos uploaded for this shoot yet.',
                            style: AppTextThemes.secondary12Regular,
                          ),
                        )
                      else
                        ...event.siteCheckIns.reversed.map(
                          (checkIn) => Padding(
                            padding: AppPadding.only(bottom: AppSizes.size10),
                            child: _SiteCheckInCard(checkIn: checkIn),
                          ),
                        ),

                      if (canUpdateStatus) ...[
                        const Divider(height: AppSizes.size28),
                        const Text(
                          'Update Shoot Status',
                          style: AppTextThemes.primary14Bold,
                        ),
                        AppSizes.heightSpace10,
                        Wrap(
                          spacing: AppSizes.size8,
                          runSpacing: AppSizes.size8,
                          children: CalendarConstants.statuses.map((status) {
                            final isSelected = event.status == status;
                            return ChoiceChip(
                              label: Text(CalendarConstants.statusLabel(status)),
                              selected: isSelected,
                              selectedColor: AppColors.primaryYellow,
                              backgroundColor: AppColors.fieldFill,
                              side: BorderSide(
                                color: isSelected
                                    ? AppColors.primaryYellow
                                    : AppColors.border,
                              ),
                              labelStyle: isSelected
                                  ? AppTextThemes.primary12Bold
                                  : AppTextThemes.secondary12Medium,
                              onSelected: (_) {
                                if (!isSelected) {
                                  context.read<CalendarBloc>().add(
                                        CalendarEventStatusUpdateRequested(
                                          eventId: event.id,
                                          status: status,
                                        ),
                                      );
                                }
                              },
                            );
                          }).toList(),
                        ),
                      ],

                      if (canModify) ...[
                        AppSizes.heightSpace24,
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: 'Edit Shoot',
                                height: AppSizes.buttonHeightSm,
                                borderRadius: AppSizes.borderRadiusPill,
                                backgroundColor: AppColors.fieldFill,
                                borderColor: AppColors.border,
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: AppSizes.size18,
                                  color: AppColors.textPrimary,
                                ),
                                onPressed: () async {
                                  final parentCtx = context;
                                  Navigator.of(parentCtx).pop();
                                  await EventFormSheet.show(
                                    parentCtx,
                                    existingEvent: event,
                                    currentUser: widget.currentUser,
                                    assignableUsers: widget.assignableUsers,
                                  );
                                },
                              ),
                            ),
                            AppSizes.widthSpace12,
                            Expanded(
                              child: AppButton(
                                label: 'Delete',
                                height: AppSizes.buttonHeightSm,
                                borderRadius: AppSizes.borderRadiusPill,
                                backgroundColor: AppColors.error,
                                textColor: AppColors.white,
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: AppSizes.size18,
                                  color: AppColors.white,
                                ),
                                onPressed: () => _confirmDelete(event),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SiteCheckInCard extends StatelessWidget {
  final SiteCheckInModel checkIn;

  const _SiteCheckInCard({required this.checkIn});

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: AppPadding.all(AppSizes.size14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSizes.size8,
                  runSpacing: AppSizes.size4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      checkIn.user.name.isNotEmpty
                          ? checkIn.user.name
                          : 'Assigned User',
                      style: AppTextThemes.primary13Bold,
                    ),
                    const StatusPill(
                      label: 'Site Photo Verified',
                      color: AppColors.success,
                      backgroundColor: AppColors.successLight,
                    ),
                  ],
                ),
              ),
              Text(
                AppDateFormatter.formatRelative(checkIn.checkedInAt),
                style: AppTextThemes.secondary11Regular,
              ),
            ],
          ),
          AppSizes.heightSpace6,
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: AppColors.primaryYellowText,
              ),
              AppSizes.widthSpace4,
              Expanded(
                child: Text(
                  checkIn.locationName,
                  style: AppTextThemes.primary12Medium,
                ),
              ),
              TextButton(
                onPressed: () => LocationHelper.openInMaps(
                  mapsUrl: checkIn.mapsUrl,
                  latitude: checkIn.latitude,
                  longitude: checkIn.longitude,
                  locationQuery: checkIn.locationName,
                ),
                child: const Text(
                  'Open Map',
                  style: AppTextThemes.primary11Bold,
                ),
              ),
            ],
          ),
          if (checkIn.notes.isNotEmpty) ...[
            AppSizes.heightSpace4,
            Text(checkIn.notes, style: AppTextThemes.secondary12Regular),
          ],
          if (checkIn.photos.isNotEmpty) ...[
            AppSizes.heightSpace8,
            SizedBox(
              height: 92,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: checkIn.photos.length,
                separatorBuilder: (_, _) => AppSizes.widthSpace8,
                itemBuilder: (context, index) {
                  final photo = checkIn.photos[index];
                  return GestureDetector(
                    onTap: () => FullscreenPhotoViewer.show(
                      context,
                      imageUrl: photo.url,
                      caption:
                          '${checkIn.user.name} • ${checkIn.locationName}',
                    ),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadiusSm),
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: AppColors.fieldFill,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Image.network(
                          photo.url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.broken_image_outlined,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _DetailRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppSizes.size18, color: AppColors.textSecondary),
        AppSizes.widthSpace8,
        Expanded(child: Text(text, style: AppTextThemes.secondary14Regular)),
      ],
    );
  }
}
