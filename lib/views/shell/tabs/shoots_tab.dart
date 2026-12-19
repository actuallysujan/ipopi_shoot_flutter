import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../data/bloc/auth/auth_bloc.dart';
import '../../../data/bloc/auth/auth_state.dart';
import '../../../data/bloc/calendar/calendar_bloc.dart';
import '../../../data/bloc/calendar/calendar_event.dart';
import '../../../data/bloc/calendar/calendar_state.dart';
import '../../../data/bloc/user/user_bloc.dart';
import '../../../data/models/calendar_event_model.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/app_surface_card.dart';
import '../widgets/event_detail_sheet.dart';
import '../widgets/event_form_sheet.dart';
import '../widgets/event_tile_card.dart';
import '../widgets/site_check_in_sheet.dart';

class ShootsTab extends StatefulWidget {
  const ShootsTab({super.key});

  @override
  State<ShootsTab> createState() => _ShootsTabState();
}

class _ShootsTabState extends State<ShootsTab> {
  static const List<(String, String?)> _statusFilters = [
    ('All Shoots', null),
    ('Scheduled', CalendarConstants.statusScheduled),
    ('In Progress', CalendarConstants.statusInProgress),
    ('Completed', CalendarConstants.statusCompleted),
    ('Cancelled', CalendarConstants.statusCancelled),
  ];

  final TextEditingController _searchCtrl = TextEditingController();
  final ValueNotifier<String> _queryNotifier = ValueNotifier<String>('');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CalendarBloc>().add(
              const CalendarEventsFetchRequested(silent: true),
            );
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _queryNotifier.dispose();
    super.dispose();
  }

  void _openScheduleSheet(UserModel currentUser) {
    final users = context.read<UserBloc>().state.users;
    EventFormSheet.show(
      context,
      currentUser: currentUser,
      assignableUsers: users,
    );
  }

  bool _canCheckInOnEvent(UserModel user, CalendarEventModel event) {
    if (!AppRoles.canCheckInAtShootSite(user.role)) return false;
    if (user.role == AppRoles.superAdmin) return true;
    return event.isAssignedTo(user.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthBloc, AuthState, UserModel?>(
      selector: (s) => s.user,
      builder: (context, currentUser) {
        if (currentUser == null) {
          return AppSizes.shrink;
        }

        final canSchedule = AppRoles.canScheduleShoots(currentUser.role);
        final canUpdateStatus =
            AppRoles.canUpdateShootStatus(currentUser.role);

        return BlocBuilder<CalendarBloc, CalendarState>(
          builder: (context, state) {
            return RefreshIndicator(
              color: AppColors.textPrimary,
              backgroundColor: AppColors.primaryYellow,
              onRefresh: () async {
                context.read<CalendarBloc>().add(
                      CalendarEventsFetchRequested(
                        status: state.selectedStatusFilter,
                        eventType: state.selectedTypeFilter,
                      ),
                    );
              },
              child: ValueListenableBuilder<String>(
                valueListenable: _queryNotifier,
                builder: (context, query, _) {
                  final normalized = query.trim().toLowerCase();
                  final filteredEvents = normalized.isEmpty
                      ? state.events
                      : state.events.where((e) {
                          return e.title.toLowerCase().contains(normalized) ||
                              e.description
                                  .toLowerCase()
                                  .contains(normalized) ||
                              (e.location?.toLowerCase().contains(normalized) ??
                                  false) ||
                              (e.clientName
                                      ?.toLowerCase()
                                      .contains(normalized) ??
                                  false);
                        }).toList();

                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: AppPadding.ltrb(
                          AppSizes.size20,
                          AppSizes.size20,
                          AppSizes.size20,
                          AppSizes.size12,
                        ),
                        sliver: SliverList.list(
                          children: [
                            if (state.events.isNotEmpty) ...[
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Schedules (${filteredEvents.length})',
                                    style: AppTextThemes.primary16Bold,
                                  ),
                                  if (canSchedule)
                                    AppButton(
                                      width: 155,
                                      height: AppSizes.buttonHeightSm,
                                      borderRadius: AppSizes.borderRadiusPill,
                                      textStyle: AppTextThemes.primary12Bold,
                                      label: 'Schedule Shoot',
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        size: AppSizes.size18,
                                        color: AppColors.textPrimary,
                                      ),
                                      onPressed: state.isSubmitting
                                          ? null
                                          : () =>
                                              _openScheduleSheet(currentUser),
                                    ),
                                ],
                              ),
                              AppSizes.heightSpace14,
                            ],

                            AppTextField(
                              controller: _searchCtrl,
                              hintText:
                                  'Search shoots, locations, or clients...',
                              borderRadius: AppSizes.borderRadiusPill,
                              borderColor: AppColors.surfaceSubtle,
                              onChanged: (val) => _queryNotifier.value = val,
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.textSecondary,
                                size: AppSizes.size20,
                              ),
                            ),
                            AppSizes.heightSpace16,

                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: _statusFilters.map((filter) {
                                  final label = filter.$1;
                                  final value = filter.$2;
                                  final selected =
                                      state.selectedStatusFilter == value;

                                  return Padding(
                                    padding:
                                        AppPadding.only(right: AppSizes.size8),
                                    child: ChoiceChip(
                                      label: Text(label),
                                      selected: selected,
                                      selectedColor: AppColors.primaryYellow,
                                      backgroundColor: AppColors.fieldFill,
                                      side: BorderSide(
                                        color: selected
                                            ? AppColors.primaryYellow
                                            : AppColors.border,
                                      ),
                                      labelStyle: selected
                                          ? AppTextThemes.primary13Medium
                                          : AppTextThemes.secondary13Medium,
                                      onSelected: (_) {
                                        context.read<CalendarBloc>().add(
                                              CalendarEventsFetchRequested(
                                                status: value,
                                                eventType:
                                                    state.selectedTypeFilter,
                                              ),
                                            );
                                      },
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (state.isLoading)
                        const SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(child: AppLoader(size: 28)),
                        )
                      else if (filteredEvents.isEmpty)
                        SliverPadding(
                          padding: AppPadding.ltrb(
                            AppSizes.size20,
                            AppSizes.size12,
                            AppSizes.size20,
                            AppSizes.size24,
                          ),
                          sliver: SliverToBoxAdapter(
                            child: AppSurfaceCard(
                              padding: AppPadding.symmetric(
                                horizontal: AppSizes.size24,
                                vertical: AppSizes.size32,
                              ),
                              child: Column(
                                children: [
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryYellowLight,
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.size20,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.videocam_rounded,
                                      size: AppSizes.size32,
                                      color: AppColors.primaryYellowText,
                                    ),
                                  ),
                                  AppSizes.heightSpace16,
                                  const Text(
                                    'No Shoots Scheduled Yet',
                                    textAlign: TextAlign.center,
                                    style: AppTextThemes.primary20Bold,
                                  ),
                                  AppSizes.heightSpace8,
                                  Text(
                                    canSchedule
                                        ? 'Schedule your production shoots, client meetings, and crew assignments.'
                                        : 'Assigned production shoots and call-sheet details will appear here.',
                                    textAlign: TextAlign.center,
                                    style: AppTextThemes.secondary14Regular,
                                  ),
                                  if (canSchedule) ...[
                                    AppSizes.heightSpace24,
                                    AppButton(
                                      width: 200,
                                      height: AppSizes.buttonHeightSm,
                                      borderRadius: AppSizes.borderRadiusPill,
                                      label: 'Schedule Shoot',
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        size: AppSizes.size20,
                                        color: AppColors.textPrimary,
                                      ),
                                      onPressed: state.isSubmitting
                                          ? null
                                          : () =>
                                              _openScheduleSheet(currentUser),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: AppPadding.ltrb(
                            AppSizes.size20,
                            AppSizes.size4,
                            AppSizes.size20,
                            AppSizes.size24,
                          ),
                          sliver: SliverList.separated(
                            itemCount: filteredEvents.length,
                            separatorBuilder: (_, _) => AppSizes.heightSpace12,
                            itemBuilder: (context, index) {
                              final event = filteredEvents[index];
                              final isProcessing =
                                  state.processingEventId == event.id;
                              final allowCheckIn =
                                  _canCheckInOnEvent(currentUser, event);

                              return RepaintBoundary(
                                child: EventTileCard(
                                  event: event,
                                  isProcessing: isProcessing,
                                  canUpdateStatus: canUpdateStatus,
                                  onCheckIn: allowCheckIn
                                      ? () => SiteCheckInSheet.show(
                                            context,
                                            event: event,
                                          )
                                      : null,
                                  onStatusSelected: canUpdateStatus
                                      ? (nextStatus) {
                                          context.read<CalendarBloc>().add(
                                                CalendarEventStatusUpdateRequested(
                                                  eventId: event.id,
                                                  status: nextStatus,
                                                ),
                                              );
                                        }
                                      : null,
                                  onTap: () {
                                    final users =
                                        context.read<UserBloc>().state.users;
                                    EventDetailSheet.show(
                                      context,
                                      event: event,
                                      currentUser: currentUser,
                                      assignableUsers: users,
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
