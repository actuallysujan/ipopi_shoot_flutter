import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/bloc/calendar/calendar_bloc.dart';
import '../../../data/bloc/calendar/calendar_event.dart';
import '../../../data/bloc/calendar/calendar_state.dart';
import '../../../data/models/calendar_event_model.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/status_pill.dart';
import 'event_form_sheet.dart';

/// Organized detail bottom sheet fetching fresh event info (`GET /calendar/events/:id`)
/// and providing status updates, editing, and deletion.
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

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<CalendarBloc>.value(
        value: calendarBloc,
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
  bool _canModify(CalendarEventModel event) {
    final role = widget.currentUser.role;
    if (role == AppRoles.superAdmin || role == AppRoles.teamLeader) {
      return true;
    }
    return event.createdBy?.id == widget.currentUser.id;
  }

  Future<void> _confirmDelete(CalendarEventModel event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Event?'),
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
        final event = state.events
                .where((e) => e.id == widget.initialEvent.id)
                .firstOrNull ??
            (state.selectedEvent?.id == widget.initialEvent.id
                ? state.selectedEvent!
                : widget.initialEvent);

        final canModify = _canModify(event);

        return SingleChildScrollView(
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
                  if (event.location != null && event.location!.isNotEmpty) ...[
                    AppSizes.heightSpace8,
                    _DetailRow(
                      icon: Icons.location_on_outlined,
                      text: event.location!,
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
                    AppSizes.heightSpace8,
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

                  const Divider(height: AppSizes.size28),
                  const Text(
                    'Update Status',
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
                        onSelected: (val) {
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

                  if (canModify) ...[
                    AppSizes.heightSpace24,
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Edit',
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
