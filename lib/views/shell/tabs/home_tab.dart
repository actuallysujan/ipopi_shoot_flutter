import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../data/bloc/auth/auth_bloc.dart';
import '../../../data/bloc/auth/auth_event.dart';
import '../../../data/bloc/auth/auth_state.dart';
import '../../../data/bloc/user/user_bloc.dart';
import '../../../data/bloc/user/user_event.dart';
import '../../../data/bloc/user/user_state.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/role_badge.dart';
import '../../widgets/status_pill.dart';
import '../widgets/create_user_sheet.dart';

class HomeTab extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeTab({
    super.key,
    required this.onNavigateTab,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthBloc, AuthState, (UserModel?, bool)>(
      selector: (state) => (
        state.user,
        state.healthStatus?.isHealthy == true,
      ),
      builder: (context, authTuple) {
        final user = authTuple.$1;
        final isHealthy = authTuple.$2;

        if (user == null) {
          return AppSizes.shrink;
        }

        final canManageUsers = user.role == AppRoles.superAdmin ||
            user.role == AppRoles.teamLeader;
        final isSuperAdmin = user.role == AppRoles.superAdmin;

        return RefreshIndicator(
          color: AppColors.textPrimary,
          backgroundColor: AppColors.primaryYellow,
          onRefresh: () async {
            context.read<AuthBloc>().add(const AuthProfileRefreshRequested());
            if (canManageUsers) {
              final uState = context.read<UserBloc>().state;
              context.read<UserBloc>().add(
                    UsersFetchRequested(
                      role: uState.selectedRoleFilter,
                      isActive: uState.selectedActiveFilter,
                    ),
                  );
            }
          },
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: AppPadding.all(AppSizes.size20),
                sliver: SliverList.list(
                  children: [
                    // 1. Welcome Hero Card
                    AppSurfaceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSizes.size10,
                            runSpacing: AppSizes.size8,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              RoleBadge(role: user.role),
                              StatusPill(
                                label: isHealthy
                                    ? 'API Online'
                                    : 'Tap to Check API',
                                color: isHealthy
                                    ? AppColors.success
                                    : AppColors.primaryYellowText,
                                backgroundColor: isHealthy
                                    ? AppColors.successLight
                                    : AppColors.primaryYellowLight,
                                onTap: () {
                                  context
                                      .read<AuthBloc>()
                                      .add(const AuthServerHealthRequested());
                                },
                              ),
                            ],
                          ),
                          AppSizes.heightSpace16,
                          Text(
                            'Welcome, ${user.name}',
                            style: AppTextThemes.headlineLarge,
                          ),
                          AppSizes.heightSpace4,
                          Text(
                            AppRoles.subtitle(user.role),
                            style: AppTextThemes.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    AppSizes.heightSpace20,

                    // 2. Role-Aware Overview Metrics
                    if (canManageUsers)
                      BlocSelector<UserBloc, UserState, List<UserModel>>(
                        selector: (s) => s.users,
                        builder: (context, users) {
                          final activeCount =
                              users.where((u) => u.isActive).length;
                          final leaderCount = users
                              .where((u) => u.role == AppRoles.teamLeader)
                              .length;
                          final activeLeaders = users
                              .where(
                                (u) =>
                                    u.role == AppRoles.teamLeader && u.isActive,
                              )
                              .toList();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _MetricTile(
                                      label: isSuperAdmin
                                          ? 'Total Users'
                                          : 'Team Size',
                                      value: '${users.length}',
                                      icon: Icons.groups_2_outlined,
                                    ),
                                  ),
                                  AppSizes.widthSpace12,
                                  Expanded(
                                    child: _MetricTile(
                                      label: 'Active Crew',
                                      value: '$activeCount',
                                      icon: Icons.verified_user_outlined,
                                    ),
                                  ),
                                  if (isSuperAdmin) ...[
                                    AppSizes.widthSpace12,
                                    Expanded(
                                      child: _MetricTile(
                                        label: 'Leaders',
                                        value: '$leaderCount',
                                        icon: Icons.supervisor_account_outlined,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              AppSizes.heightSpace20,

                              // Quick Actions Card
                              AppSurfaceCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Quick Actions',
                                      style: AppTextThemes.titleLarge,
                                    ),
                                    AppSizes.heightSpace4,
                                    const Text(
                                      'Jump directly into team setup or shoot scheduling.',
                                      style: AppTextThemes.bodySmall,
                                    ),
                                    AppSizes.heightSpace16,
                                    Row(
                                      children: [
                                        if (isSuperAdmin) ...[
                                          Expanded(
                                            child: AppButton(
                                              label: 'Add Leader',
                                              height: AppSizes.buttonHeightSm,
                                              backgroundColor: AppColors.white,
                                              borderColor: AppColors.border,
                                              icon: const Icon(
                                                Icons.person_add_alt_1_outlined,
                                                size: AppSizes.size18,
                                                color: AppColors.textPrimary,
                                              ),
                                              onPressed: () =>
                                                  CreateUserSheet.show(
                                                context,
                                                isCreatingLeader: true,
                                                currentUserRole: user.role,
                                                availableLeaders: activeLeaders,
                                              ),
                                            ),
                                          ),
                                          AppSizes.widthSpace12,
                                        ],
                                        Expanded(
                                          child: AppButton(
                                            label: 'Add Member',
                                            height: AppSizes.buttonHeightSm,
                                            icon: const Icon(
                                              Icons.group_add_outlined,
                                              size: AppSizes.size18,
                                              color: AppColors.textPrimary,
                                            ),
                                            onPressed: () =>
                                                CreateUserSheet.show(
                                              context,
                                              isCreatingLeader: false,
                                              currentUserRole: user.role,
                                              availableLeaders: activeLeaders,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    AppSizes.heightSpace12,
                                    Row(
                                      children: [
                                        Expanded(
                                          child: AppButton(
                                            label: 'View Shoots',
                                            height: AppSizes.buttonHeightSm,
                                            backgroundColor:
                                                AppColors.fieldFill,
                                            borderColor: AppColors.border,
                                            icon: const Icon(
                                              Icons.videocam_outlined,
                                              size: AppSizes.size18,
                                              color: AppColors.textPrimary,
                                            ),
                                            onPressed: () => onNavigateTab(1),
                                          ),
                                        ),
                                        AppSizes.widthSpace12,
                                        Expanded(
                                          child: AppButton(
                                            label: 'Manage Team',
                                            height: AppSizes.buttonHeightSm,
                                            backgroundColor:
                                                AppColors.fieldFill,
                                            borderColor: AppColors.border,
                                            icon: const Icon(
                                              Icons.people_outline_rounded,
                                              size: AppSizes.size18,
                                              color: AppColors.textPrimary,
                                            ),
                                            onPressed: () => onNavigateTab(2),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      )
                    else
                      AppSurfaceCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your Crew Assignment',
                              style: AppTextThemes.titleLarge,
                            ),
                            AppSizes.heightSpace8,
                            Text(
                              user.teamLeader != null
                                  ? 'Reporting to Team Leader: ${user.teamLeader!.name} (${user.teamLeader!.email})'
                                  : 'You are active in the shoot crew pool.',
                              style: AppTextThemes.bodyMedium,
                            ),
                            AppSizes.heightSpace16,
                            AppButton(
                              label: 'Open Shoot Schedule',
                              height: AppSizes.buttonHeightSm,
                              borderRadius: AppSizes.borderRadiusPill,
                              icon: const Icon(
                                Icons.videocam_outlined,
                                size: AppSizes.size18,
                                color: AppColors.textPrimary,
                              ),
                              onPressed: () => onNavigateTab(1),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: AppPadding.all(AppSizes.size16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primaryYellowLight,
              borderRadius: BorderRadius.circular(AppSizes.size10),
            ),
            child: Icon(
              icon,
              size: AppSizes.size18,
              color: AppColors.primaryYellowText,
            ),
          ),
          AppSizes.heightSpace12,
          Text(value, style: AppTextThemes.headlineMedium),
          AppSizes.heightSpace2,
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextThemes.bodySmall,
          ),
        ],
      ),
    );
  }
}
