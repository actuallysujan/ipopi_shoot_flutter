import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../data/bloc/auth/auth_bloc.dart';
import '../../../data/bloc/auth/auth_event.dart';
import '../../../data/bloc/auth/auth_state.dart';
import '../../../data/bloc/calendar/calendar_bloc.dart';
import '../../../data/bloc/calendar/calendar_event.dart';
import '../../../data/bloc/calendar/calendar_state.dart';
import '../../../data/bloc/expense/expense_bloc.dart';
import '../../../data/bloc/expense/expense_event.dart';
import '../../../data/bloc/expense/expense_state.dart';
import '../../../data/bloc/notification/notification_bloc.dart';
import '../../../data/bloc/notification/notification_event.dart';
import '../../../data/bloc/user/user_bloc.dart';
import '../../../data/bloc/user/user_event.dart';
import '../../../data/bloc/user/user_state.dart';
import '../../../data/models/calendar_event_model.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/role_badge.dart';
import '../../widgets/status_pill.dart';
import '../widgets/create_user_sheet.dart';
import '../widgets/event_detail_sheet.dart';
import '../widgets/event_form_sheet.dart';
import '../widgets/event_tile_card.dart';
import '../widgets/expense_detail_sheet.dart';
import '../widgets/expense_form_sheet.dart';
import '../widgets/expense_review_dialogs.dart';
import '../widgets/expense_summary_sheet.dart';
import '../widgets/expense_tile_card.dart';
import '../widgets/site_check_in_sheet.dart';

/// Live Role-Aware Dashboard strictly adhering to the `ipopi-shoot` RBAC Matrix:
/// - **Super-Admin**: Full access across users, shoots, site check-ins & expense approvals.
/// - **Team Leader**: Add users, schedule shoots, view added users' expenses & shoot site check-in photos/locations (cannot approve bills or deactivate/delete users).
/// - **HR**: Approve expenses, view team data & shoot site check-ins (cannot schedule shoots or add expenses).
/// - **User (`team_member`)**: View own shoots, confirm shoot location & mandatory site photo when assigned a shoot, submit expenses (cannot schedule shoots or approve bills).
class HomeTab extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<String?>? onOpenExpensesWithStatus;

  const HomeTab({
    super.key,
    required this.onNavigateTab,
    this.onOpenExpensesWithStatus,
  });

  void _navigateToExpenses(String? status) {
    if (onOpenExpensesWithStatus != null) {
      onOpenExpensesWithStatus!(status);
    } else {
      onNavigateTab(2);
    }
  }

  List<CalendarEventModel> _selectFeaturedShoots(
    List<CalendarEventModel> allEvents,
  ) {
    final now = DateTime.now();
    final activeOrUpcoming = allEvents.where((e) {
      if (e.status == CalendarConstants.statusCancelled ||
          e.status == CalendarConstants.statusCompleted) {
        return false;
      }
      return e.status == CalendarConstants.statusInProgress ||
          e.endAt.isAfter(now.subtract(const Duration(hours: 6)));
    }).toList();

    activeOrUpcoming.sort((a, b) {
      final aInProg = a.status == CalendarConstants.statusInProgress ? 0 : 1;
      final bInProg = b.status == CalendarConstants.statusInProgress ? 0 : 1;
      if (aInProg != bInProg) return aInProg.compareTo(bInProg);
      return a.startAt.compareTo(b.startAt);
    });

    if (activeOrUpcoming.isNotEmpty) {
      return activeOrUpcoming;
    }

    return allEvents
        .where(
          (e) =>
              e.status != CalendarConstants.statusCancelled &&
              e.status != CalendarConstants.statusCompleted,
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthBloc, AuthState, UserModel?>(
      selector: (state) => state.user,
      builder: (context, user) {
        if (user == null) {
          return AppSizes.shrink;
        }

        final isSuperAdmin = user.role == AppRoles.superAdmin;
        final isHr = user.role == AppRoles.hr;
        final isTeamLeader = user.role == AppRoles.teamLeader;
        final isTeamMember = user.role == AppRoles.teamMember;
        final canScheduleShoots = AppRoles.canScheduleShoots(user.role);
        final canUpdateShootStatus = AppRoles.canUpdateShootStatus(user.role);
        final canCheckIn = AppRoles.canCheckInAtShootSite(user.role);
        final canReviewExpenses = AppRoles.canReviewExpenses(user.role);
        final canViewDirectory = AppRoles.canViewTeamDirectory(user.role);

        return RefreshIndicator(
          color: AppColors.textPrimary,
          backgroundColor: AppColors.primaryYellow,
          onRefresh: () async {
            context.read<AuthBloc>().add(const AuthProfileRefreshRequested());
            context
                .read<NotificationBloc>()
                .add(const NotificationsFetchRequested(silent: true));

            final cState = context.read<CalendarBloc>().state;
            context.read<CalendarBloc>().add(
                  CalendarEventsFetchRequested(
                    status: cState.selectedStatusFilter,
                    eventType: cState.selectedTypeFilter,
                    silent: true,
                  ),
                );

            final eState = context.read<ExpenseBloc>().state;
            context.read<ExpenseBloc>().add(
                  ExpensesFetchRequested(
                    status: eState.selectedStatusFilter,
                    category: eState.selectedCategoryFilter,
                    silent: true,
                  ),
                );

            if (canViewDirectory) {
              final uState = context.read<UserBloc>().state;
              context.read<UserBloc>().add(
                    UsersFetchRequested(
                      role: uState.selectedRoleFilter,
                      designation: uState.selectedDesignationFilter,
                      isActive: uState.selectedActiveFilter,
                    ),
                  );
            }
          },
          child: BlocBuilder<ExpenseBloc, ExpenseState>(
            builder: (context, expenseState) {
              return BlocBuilder<CalendarBloc, CalendarState>(
                builder: (context, calendarState) {
                  return BlocBuilder<UserBloc, UserState>(
                    builder: (context, userState) {
                      final totals = expenseState.summary.totals;
                      final pendingList = expenseState.pendingExpenses;
                      final pendingCount = totals.pendingCount > 0
                          ? totals.pendingCount
                          : pendingList.length;

                      final featuredShoots =
                          _selectFeaturedShoots(calendarState.events);
                      final inProgressCount = calendarState.events
                          .where(
                            (e) =>
                                e.status == CalendarConstants.statusInProgress,
                          )
                          .length;

                      final users = userState.users;
                      final activeCrewCount =
                          users.where((u) => u.isActive).length;
                      final activeLeaders = users
                          .where(
                            (u) => u.role == AppRoles.teamLeader && u.isActive,
                          )
                          .toList();

                      final assignedActiveShoots = isSuperAdmin
                          ? featuredShoots
                          : featuredShoots
                              .where((s) => s.isAssignedTo(user.id))
                              .toList();

                      return CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: AppPadding.all(AppSizes.size20),
                            sliver: SliverList.list(
                              children: [
                                // 1. Welcome & Identity Hero Card
                                AppSurfaceCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: AppSizes.size8,
                                        runSpacing: AppSizes.size8,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          RoleBadge(role: user.role),
                                          if (user.designation != null &&
                                              user.designation!.isNotEmpty)
                                            DesignationBadge(
                                              designation: user.designation,
                                            ),
                                          if (pendingCount > 0)
                                            StatusPill(
                                              label:
                                                  '$pendingCount Pending ${pendingCount == 1 ? 'Approval' : 'Approvals'}',
                                              color: AppColors.warning,
                                              backgroundColor:
                                                  AppColors.warningLight,
                                              onTap: () => _navigateToExpenses(
                                                ExpenseConstants.statusPending,
                                              ),
                                            ),
                                        ],
                                      ),
                                      AppSizes.heightSpace14,
                                      Text(
                                        'Welcome, ${user.name}',
                                        style: AppTextThemes.primary20Bold,
                                      ),
                                      AppSizes.heightSpace4,
                                      Text(
                                        AppRoles.subtitle(user.role),
                                        style: AppTextThemes.secondary12Regular,
                                      ),
                                      if (!canViewDirectory &&
                                          user.teamLeader != null) ...[
                                        AppSizes.heightSpace10,
                                        Container(
                                          padding: AppPadding.symmetric(
                                            horizontal: AppSizes.size10,
                                            vertical: AppSizes.size6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.fieldFill,
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.borderRadiusSm,
                                            ),
                                            border: Border.all(
                                              color: AppColors.border,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons
                                                    .supervisor_account_outlined,
                                                size: AppSizes.size16,
                                                color:
                                                    AppColors.primaryYellowText,
                                              ),
                                              AppSizes.widthSpace6,
                                              Flexible(
                                                child: Text(
                                                  'Team Leader: ${user.teamLeader!.name}',
                                                  style: AppTextThemes
                                                      .primary12Medium,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                AppSizes.heightSpace12,

                                // 2. Shoot-Scoped Mandatory Location & Photo Check-In Banner
                                // ONLY shown when an assigned User actually has an active/scheduled shoot
                                if (isTeamMember &&
                                    assignedActiveShoots.isNotEmpty) ...[
                                  AppSurfaceCard(
                                    padding: AppPadding.all(AppSizes.size16),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryYellowLight,
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.borderRadiusMd,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.add_a_photo_outlined,
                                            size: AppSizes.size20,
                                            color: AppColors.primaryYellowText,
                                          ),
                                        ),
                                        AppSizes.widthSpace12,
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Assigned Shoot • Confirm Location & Photo',
                                                style:
                                                    AppTextThemes.primary14Bold,
                                              ),
                                              AppSizes.heightSpace2,
                                              Text(
                                                'Mandatory site photo & location required for "${assignedActiveShoots.first.title}"',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTextThemes
                                                    .secondary12Regular,
                                              ),
                                            ],
                                          ),
                                        ),
                                        AppSizes.widthSpace8,
                                        AppButton(
                                          width: 108,
                                          height: 36,
                                          borderRadius:
                                              AppSizes.borderRadiusPill,
                                          textStyle:
                                              AppTextThemes.primary12Bold,
                                          label: 'Check In',
                                          onPressed: () =>
                                              SiteCheckInSheet.show(
                                            context,
                                            candidateShoots:
                                                assignedActiveShoots,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  AppSizes.heightSpace12,
                                ],

                                // 3. Live 2x2 KPI Overview Grid
                                Row(
                                  children: [
                                    Expanded(
                                      child: _DashboardKpiCard(
                                        label: canReviewExpenses
                                            ? 'Pending Approvals'
                                            : 'Pending Bills',
                                        value: '$pendingCount',
                                        subtitle: ExpenseConstants.formatAmount(
                                          totals.pendingAmount,
                                        ),
                                        icon: Icons.pending_actions_rounded,
                                        accentColor: pendingCount > 0
                                            ? AppColors.warning
                                            : AppColors.primaryYellowText,
                                        accentBg: pendingCount > 0
                                            ? AppColors.warningLight
                                            : AppColors.primaryYellowLight,
                                        onTap: () => _navigateToExpenses(
                                          ExpenseConstants.statusPending,
                                        ),
                                      ),
                                    ),
                                    AppSizes.widthSpace12,
                                    Expanded(
                                      child: _DashboardKpiCard(
                                        label: 'Active Shoots',
                                        value: '${featuredShoots.length}',
                                        subtitle: inProgressCount > 0
                                            ? '$inProgressCount live now'
                                            : '${calendarState.events.length} total logged',
                                        icon: Icons.videocam_outlined,
                                        accentColor:
                                            AppColors.primaryYellowText,
                                        accentBg: AppColors.primaryYellowLight,
                                        onTap: () => onNavigateTab(1),
                                      ),
                                    ),
                                  ],
                                ),
                                AppSizes.heightSpace12,
                                Row(
                                  children: [
                                    Expanded(
                                      child: _DashboardKpiCard(
                                        label: 'Approved Spend',
                                        value: ExpenseConstants.formatAmount(
                                          totals.approvedAmount,
                                        ),
                                        subtitle:
                                            '${totals.approvedCount} approved bills',
                                        icon: Icons.verified_outlined,
                                        accentColor: AppColors.success,
                                        accentBg: AppColors.successLight,
                                        onTap: () => ExpenseSummarySheet.show(
                                          context,
                                          currentUser: user,
                                        ),
                                      ),
                                    ),
                                    AppSizes.widthSpace12,
                                    Expanded(
                                      child: canViewDirectory
                                          ? _DashboardKpiCard(
                                              label: isSuperAdmin || isHr
                                                  ? 'Active Crew'
                                                  : 'Added Users',
                                              value: '$activeCrewCount',
                                              subtitle:
                                                  '${users.length} total in directory',
                                              icon: Icons.groups_2_outlined,
                                              accentColor:
                                                  AppColors.teamLeaderBadge,
                                              accentBg: AppColors.teamLeaderBg,
                                              onTap: () => onNavigateTab(3),
                                            )
                                          : _DashboardKpiCard(
                                              label: 'Total Claims',
                                              value: '${totals.totalCount}',
                                              subtitle:
                                                  ExpenseConstants.formatAmount(
                                                totals.totalAmount,
                                              ),
                                              icon: Icons.receipt_long_outlined,
                                              accentColor:
                                                  AppColors.teamMemberBadge,
                                              accentBg: AppColors.teamMemberBg,
                                              onTap: () =>
                                                  _navigateToExpenses(null),
                                            ),
                                    ),
                                  ],
                                ),
                                AppSizes.heightSpace14,

                                // 4. Strictly Role-Scoped Quick Actions Card
                                AppSurfaceCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Quick Actions',
                                        style: AppTextThemes.primary16Bold,
                                      ),
                                      AppSizes.heightSpace4,
                                      Text(
                                        AppRoles.subtitle(user.role),
                                        style: AppTextThemes.secondary12Regular,
                                      ),
                                      AppSizes.heightSpace14,

                                      // SUPER-ADMIN Quick Actions (Full System Access)
                                      if (isSuperAdmin) ...[
                                        Row(
                                          children: [
                                            Expanded(
                                              child: AppButton(
                                                label: 'Schedule Shoot',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                icon: const Icon(
                                                  Icons.videocam_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    EventFormSheet.show(
                                                  context,
                                                  currentUser: user,
                                                  assignableUsers: users,
                                                ),
                                              ),
                                            ),
                                            AppSizes.widthSpace10,
                                            Expanded(
                                              child: AppButton(
                                                label: 'Submit Expense',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.white,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons.add_a_photo_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    ExpenseFormSheet.show(
                                                  context,
                                                  currentUser: user,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        AppSizes.heightSpace10,
                                        Row(
                                          children: [
                                            Expanded(
                                              child: AppButton(
                                                label: 'Add HR',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.fieldFill,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons.fact_check_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    CreateUserSheet.show(
                                                  context,
                                                  targetRole: AppRoles.hr,
                                                  currentUserRole: user.role,
                                                  availableLeaders:
                                                      activeLeaders,
                                                ),
                                              ),
                                            ),
                                            AppSizes.widthSpace8,
                                            Expanded(
                                              child: AppButton(
                                                label: 'Add Leader',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.fieldFill,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons
                                                      .person_add_alt_1_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    CreateUserSheet.show(
                                                  context,
                                                  isCreatingLeader: true,
                                                  currentUserRole: user.role,
                                                  availableLeaders:
                                                      activeLeaders,
                                                ),
                                              ),
                                            ),
                                            AppSizes.widthSpace8,
                                            Expanded(
                                              child: AppButton(
                                                label: 'Add Member',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.fieldFill,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons.group_add_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    CreateUserSheet.show(
                                                  context,
                                                  isCreatingLeader: false,
                                                  currentUserRole: user.role,
                                                  availableLeaders:
                                                      activeLeaders,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ]
                                      // HR Quick Actions (NO Schedule Shoot, NO Submit Expense)
                                      else if (isHr) ...[
                                        Row(
                                          children: [
                                            Expanded(
                                              child: AppButton(
                                                label: 'Review Pending',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                icon: const Icon(
                                                  Icons.pending_actions_rounded,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    _navigateToExpenses(
                                                  ExpenseConstants
                                                      .statusPending,
                                                ),
                                              ),
                                            ),
                                            AppSizes.widthSpace10,
                                            Expanded(
                                              child: AppButton(
                                                label: 'View Shoots',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.white,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons.videocam_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    onNavigateTab(1),
                                              ),
                                            ),
                                          ],
                                        ),
                                        AppSizes.heightSpace10,
                                        Row(
                                          children: [
                                            Expanded(
                                              child: AppButton(
                                                label: 'Crew Ledger',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.fieldFill,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons.analytics_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    ExpenseSummarySheet.show(
                                                  context,
                                                  currentUser: user,
                                                ),
                                              ),
                                            ),
                                            AppSizes.widthSpace10,
                                            Expanded(
                                              child: AppButton(
                                                label: 'Team Directory',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.fieldFill,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons.people_outline_rounded,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    onNavigateTab(3),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ]
                                      // TEAM LEADER Quick Actions (Add Users, Schedule Shoots, View Shoots & Site Photos, Submit Expense)
                                      else if (isTeamLeader) ...[
                                        Row(
                                          children: [
                                            Expanded(
                                              child: AppButton(
                                                label: 'Schedule Shoot',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                icon: const Icon(
                                                  Icons.videocam_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    EventFormSheet.show(
                                                  context,
                                                  currentUser: user,
                                                  assignableUsers: users,
                                                ),
                                              ),
                                            ),
                                            AppSizes.widthSpace10,
                                            Expanded(
                                              child: AppButton(
                                                label: 'Add Member',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.white,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons.group_add_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    CreateUserSheet.show(
                                                  context,
                                                  isCreatingLeader: false,
                                                  currentUserRole: user.role,
                                                  availableLeaders:
                                                      activeLeaders,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        AppSizes.heightSpace10,
                                        Row(
                                          children: [
                                            Expanded(
                                              child: AppButton(
                                                label: 'View Shoots',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.fieldFill,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons.calendar_month_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    onNavigateTab(1),
                                              ),
                                            ),
                                            AppSizes.widthSpace10,
                                            Expanded(
                                              child: AppButton(
                                                label: 'Submit Expense',
                                                height: AppSizes.buttonHeightSm,
                                                textStyle:
                                                    AppTextThemes.primary12Bold,
                                                backgroundColor:
                                                    AppColors.fieldFill,
                                                borderColor: AppColors.border,
                                                icon: const Icon(
                                                  Icons.add_a_photo_outlined,
                                                  size: AppSizes.size16,
                                                  color: AppColors.textPrimary,
                                                ),
                                                onPressed: () =>
                                                    ExpenseFormSheet.show(
                                                  context,
                                                  currentUser: user,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ]
                                      // USER (team_member) Quick Actions:
                                      // Site Check-In & Photo ONLY when assigned an active shoot!
                                      else ...[
                                        if (assignedActiveShoots
                                            .isNotEmpty) ...[
                                          Row(
                                            children: [
                                              Expanded(
                                                child: AppButton(
                                                  label: 'Site Check-In',
                                                  height:
                                                      AppSizes.buttonHeightSm,
                                                  textStyle: AppTextThemes
                                                      .primary12Bold,
                                                  icon: const Icon(
                                                    Icons
                                                        .add_location_alt_outlined,
                                                    size: AppSizes.size16,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                  onPressed: () =>
                                                      SiteCheckInSheet.show(
                                                    context,
                                                    candidateShoots:
                                                        assignedActiveShoots,
                                                  ),
                                                ),
                                              ),
                                              AppSizes.widthSpace10,
                                              Expanded(
                                                child: AppButton(
                                                  label: 'Submit Expense',
                                                  height:
                                                      AppSizes.buttonHeightSm,
                                                  textStyle: AppTextThemes
                                                      .primary12Bold,
                                                  backgroundColor:
                                                      AppColors.white,
                                                  borderColor: AppColors.border,
                                                  icon: const Icon(
                                                    Icons.add_a_photo_outlined,
                                                    size: AppSizes.size16,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                  onPressed: () =>
                                                      ExpenseFormSheet.show(
                                                    context,
                                                    currentUser: user,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          AppSizes.heightSpace10,
                                          AppButton(
                                            label: 'View Shoots',
                                            height: AppSizes.buttonHeightSm,
                                            textStyle:
                                                AppTextThemes.primary12Bold,
                                            backgroundColor:
                                                AppColors.fieldFill,
                                            borderColor: AppColors.border,
                                            icon: const Icon(
                                              Icons.calendar_month_outlined,
                                              size: AppSizes.size16,
                                              color: AppColors.textPrimary,
                                            ),
                                            onPressed: () => onNavigateTab(1),
                                          ),
                                        ] else
                                          Row(
                                            children: [
                                              Expanded(
                                                child: AppButton(
                                                  label: 'View Shoots',
                                                  height:
                                                      AppSizes.buttonHeightSm,
                                                  textStyle: AppTextThemes
                                                      .primary12Bold,
                                                  icon: const Icon(
                                                    Icons
                                                        .calendar_month_outlined,
                                                    size: AppSizes.size16,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                  onPressed: () =>
                                                      onNavigateTab(1),
                                                ),
                                              ),
                                              AppSizes.widthSpace10,
                                              Expanded(
                                                child: AppButton(
                                                  label: 'Submit Expense',
                                                  height:
                                                      AppSizes.buttonHeightSm,
                                                  textStyle: AppTextThemes
                                                      .primary12Bold,
                                                  backgroundColor:
                                                      AppColors.white,
                                                  borderColor: AppColors.border,
                                                  icon: const Icon(
                                                    Icons.add_a_photo_outlined,
                                                    size: AppSizes.size16,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                  onPressed: () =>
                                                      ExpenseFormSheet.show(
                                                    context,
                                                    currentUser: user,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                                AppSizes.heightSpace20,

                                // 5. Pending Approvals Queue Section
                                _SectionHeader(
                                  title: canReviewExpenses
                                      ? 'Pending Approvals'
                                      : (isTeamLeader
                                          ? 'Team Pending Expenses'
                                          : 'My Pending Expenses'),
                                  badgeCount: pendingCount,
                                  badgeColor: pendingCount > 0
                                      ? AppColors.warningLight
                                      : AppColors.fieldFill,
                                  actionLabel: 'View All',
                                  onAction: () => _navigateToExpenses(
                                    ExpenseConstants.statusPending,
                                  ),
                                ),
                                AppSizes.heightSpace10,

                                if (expenseState.isLoading &&
                                    pendingList.isEmpty)
                                  Padding(
                                    padding: AppPadding.symmetric(
                                      vertical: AppSizes.size20,
                                    ),
                                    child: const Center(
                                      child: AppLoader(size: 24),
                                    ),
                                  )
                                else if (pendingList.isEmpty)
                                  AppSurfaceCard(
                                    padding: AppPadding.all(AppSizes.size18),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color: AppColors.successLight,
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.borderRadiusMd,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.task_alt_rounded,
                                            color: AppColors.success,
                                            size: AppSizes.size20,
                                          ),
                                        ),
                                        AppSizes.widthSpace12,
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'All Approvals Clear',
                                                style:
                                                    AppTextThemes.primary14Bold,
                                              ),
                                              AppSizes.heightSpace2,
                                              Text(
                                                canReviewExpenses
                                                    ? 'No pending crew expense bills waiting for HR review.'
                                                    : 'No pending expense bills awaiting approval.',
                                                style: AppTextThemes
                                                    .secondary12Regular,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  ...pendingList.take(3).map(
                                        (exp) => Padding(
                                          padding: AppPadding.only(
                                            bottom: AppSizes.size12,
                                          ),
                                          child: ExpenseTileCard(
                                            expense: exp,
                                            // Strictly Super-Admin & HR ONLY can approve/reject
                                            canReview: canReviewExpenses,
                                            isProcessing: expenseState
                                                    .processingExpenseId ==
                                                exp.id,
                                            onTap: () =>
                                                ExpenseDetailSheet.show(
                                              context,
                                              expense: exp,
                                              currentUser: user,
                                            ),
                                            onApprove: () =>
                                                ExpenseReviewDialogs
                                                    .promptApprove(
                                              context,
                                              exp,
                                            ),
                                            onReject: () => ExpenseReviewDialogs
                                                .promptReject(
                                              context,
                                              exp,
                                            ),
                                          ),
                                        ),
                                      ),

                                AppSizes.heightSpace16,

                                // 6. Upcoming & Active Shoots Section
                                _SectionHeader(
                                  title: 'Upcoming & Active Shoots',
                                  badgeCount: featuredShoots.length,
                                  badgeColor: AppColors.primaryYellowLight,
                                  actionLabel: 'View Schedule',
                                  onAction: () => onNavigateTab(1),
                                ),
                                AppSizes.heightSpace10,

                                if (calendarState.isLoading &&
                                    calendarState.events.isEmpty)
                                  Padding(
                                    padding: AppPadding.symmetric(
                                      vertical: AppSizes.size20,
                                    ),
                                    child: const Center(
                                      child: AppLoader(size: 24),
                                    ),
                                  )
                                else if (featuredShoots.isEmpty)
                                  AppSurfaceCard(
                                    padding: AppPadding.all(AppSizes.size18),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryYellowLight,
                                            borderRadius: BorderRadius.circular(
                                              AppSizes.borderRadiusMd,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.videocam_outlined,
                                            color: AppColors.primaryYellowText,
                                            size: AppSizes.size20,
                                          ),
                                        ),
                                        AppSizes.widthSpace12,
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'No Active or Upcoming Shoots',
                                                style:
                                                    AppTextThemes.primary14Bold,
                                              ),
                                              AppSizes.heightSpace2,
                                              Text(
                                                canScheduleShoots
                                                    ? 'Schedule a new production shoot to notify assigned crew.'
                                                    : 'Assigned production shoots will appear here once scheduled.',
                                                style: AppTextThemes
                                                    .secondary12Regular,
                                              ),
                                            ],
                                          ),
                                        ),
                                        if (canScheduleShoots) ...[
                                          AppSizes.widthSpace8,
                                          AppButton(
                                            width: 105,
                                            height: 36,
                                            borderRadius:
                                                AppSizes.borderRadiusPill,
                                            textStyle:
                                                AppTextThemes.primary12Bold,
                                            label: 'Schedule',
                                            onPressed: () =>
                                                EventFormSheet.show(
                                              context,
                                              currentUser: user,
                                              assignableUsers: users,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  )
                                else
                                  ...featuredShoots.take(4).map(
                                    (shoot) {
                                      final allowCheckIn = canCheckIn &&
                                          (isSuperAdmin ||
                                              shoot.isAssignedTo(user.id));
                                      return Padding(
                                        padding: AppPadding.only(
                                          bottom: AppSizes.size12,
                                        ),
                                        child: EventTileCard(
                                          event: shoot,
                                          isProcessing: calendarState
                                                  .processingEventId ==
                                              shoot.id,
                                          canUpdateStatus: canUpdateShootStatus,
                                          onCheckIn: allowCheckIn
                                              ? () => SiteCheckInSheet.show(
                                                    context,
                                                    event: shoot,
                                                  )
                                              : null,
                                          onStatusSelected: canUpdateShootStatus
                                              ? (nextStatus) {
                                                  context
                                                      .read<CalendarBloc>()
                                                      .add(
                                                        CalendarEventStatusUpdateRequested(
                                                          eventId: shoot.id,
                                                          status: nextStatus,
                                                        ),
                                                      );
                                                }
                                              : null,
                                          onTap: () => EventDetailSheet.show(
                                            context,
                                            event: shoot,
                                            currentUser: user,
                                            assignableUsers: users,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int badgeCount;
  final Color badgeColor;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.badgeCount,
    required this.badgeColor,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextThemes.primary16Bold,
                ),
              ),
              AppSizes.widthSpace8,
              Container(
                padding: AppPadding.symmetric(
                  horizontal: AppSizes.size8,
                  vertical: AppSizes.size2,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius:
                      BorderRadius.circular(AppSizes.borderRadiusPill),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  '$badgeCount',
                  style: AppTextThemes.primary11Bold,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(actionLabel, style: AppTextThemes.primary12Bold),
              AppSizes.widthSpace4,
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 11,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color accentBg;
  final VoidCallback onTap;

  const _DashboardKpiCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.accentBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      child: AppSurfaceCard(
        padding: AppPadding.all(AppSizes.size16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accentBg,
                    borderRadius: BorderRadius.circular(AppSizes.size10),
                  ),
                  child: Icon(
                    icon,
                    size: AppSizes.size18,
                    color: accentColor,
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: AppSizes.size18,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
            AppSizes.heightSpace12,
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextThemes.primary20Bold,
            ),
            AppSizes.heightSpace2,
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextThemes.primary12Medium,
            ),
            AppSizes.heightSpace2,
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextThemes.secondary11Regular,
            ),
          ],
        ),
      ),
    );
  }
}
