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
import '../../../data/bloc/expense/expense_bloc.dart';
import '../../../data/bloc/expense/expense_event.dart';
import '../../../data/bloc/notification/notification_bloc.dart';
import '../../../data/bloc/notification/notification_event.dart';
import '../../../data/bloc/user/user_bloc.dart';
import '../../../data/bloc/user/user_event.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/role_badge.dart';
import '../../widgets/status_pill.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  void _logout(BuildContext context) {
    context.read<NotificationBloc>().add(const NotificationStateCleared());
    context.read<ExpenseBloc>().add(const ExpenseStateCleared());
    context.read<CalendarBloc>().add(const CalendarStateCleared());
    context.read<UserBloc>().add(const UsersStateCleared());
    context.read<AuthBloc>().add(const AuthLogoutRequested());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state.user;
        if (user == null) {
          return AppSizes.shrink;
        }

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: AppPadding.all(AppSizes.size20),
              sliver: SliverList.list(
                children: [
                  // Avatar & Identity Card
                  AppSurfaceCard(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.primaryYellow,
                          foregroundColor: AppColors.textPrimary,
                          child: Text(
                            user.name.isNotEmpty
                                ? user.name[0].toUpperCase()
                                : '?',
                            style: AppTextThemes.primary28Bold,
                          ),
                        ),
                        AppSizes.heightSpace14,
                        Text(user.name, style: AppTextThemes.primary18Bold),
                        AppSizes.heightSpace4,
                        Text(
                          user.email,
                          style: AppTextThemes.secondary14Regular,
                        ),
                        AppSizes.heightSpace12,
                        Wrap(
                          spacing: AppSizes.size8,
                          runSpacing: AppSizes.size8,
                          alignment: WrapAlignment.center,
                          children: [
                            RoleBadge(role: user.role),
                            if (user.designation != null &&
                                user.designation!.isNotEmpty)
                              DesignationBadge(designation: user.designation),
                            StatusPill.active(user.isActive),
                          ],
                        ),
                      ],
                    ),
                  ),
                  AppSizes.heightSpace12,

                  // Account Details Card
                  AppSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Account Details',
                          style: AppTextThemes.primary16Bold,
                        ),
                        const Divider(height: AppSizes.size24),
                        _ProfileDetailRow(
                          icon: Icons.badge_outlined,
                          label: 'Workspace Role',
                          value: AppRoles.label(user.role),
                        ),
                        AppSizes.heightSpace14,
                        _ProfileDetailRow(
                          icon: Icons.work_outline_rounded,
                          label: 'Crew Designation',
                          value: AppDesignations.label(user.designation),
                        ),
                        AppSizes.heightSpace14,
                        _ProfileDetailRow(
                          icon: Icons.mail_outline_rounded,
                          label: 'Email Address',
                          value: user.email,
                        ),
                        if (user.phone != null && user.phone!.isNotEmpty) ...[
                          AppSizes.heightSpace14,
                          _ProfileDetailRow(
                            icon: Icons.phone_outlined,
                            label: 'Phone Number',
                            value: user.phone!,
                          ),
                        ],
                        if (user.teamLeader != null) ...[
                          AppSizes.heightSpace14,
                          _ProfileDetailRow(
                            icon: Icons.supervisor_account_outlined,
                            label: 'Team Leader',
                            value: user.teamLeader!.name,
                          ),
                        ],
                      ],
                    ),
                  ),
                  AppSizes.heightSpace12,

                  // Server Actions & Logout
                  AppSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppButton(
                          label: 'Sync Profile (/auth/me)',
                          height: AppSizes.buttonHeight,
                          borderRadius: AppSizes.borderRadiusPill,
                          backgroundColor: AppColors.fieldFill,
                          borderColor: AppColors.border,
                          isLoading: state.isRefreshingProfile,
                          icon: const Icon(
                            Icons.sync_rounded,
                            size: AppSizes.size18,
                            color: AppColors.textPrimary,
                          ),
                          onPressed: () {
                            context
                                .read<AuthBloc>()
                                .add(const AuthProfileRefreshRequested());
                          },
                        ),
                        AppSizes.heightSpace12,

                        AppButton(
                          label: 'Sign Out',
                          height: AppSizes.buttonHeight,
                          borderRadius: AppSizes.borderRadiusPill,
                          backgroundColor: AppColors.error,
                          textColor: AppColors.white,
                          icon: const Icon(
                            Icons.logout_rounded,
                            size: AppSizes.size18,
                            color: AppColors.white,
                          ),
                          onPressed: () => _logout(context),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.fieldFill,
            borderRadius: BorderRadius.circular(AppSizes.size10),
          ),
          child: Icon(
            icon,
            size: AppSizes.size18,
            color: AppColors.textSecondary,
          ),
        ),
        AppSizes.widthSpace12,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextThemes.secondary12Medium),
              AppSizes.heightSpace2,
              Text(value, style: AppTextThemes.primary14Medium),
            ],
          ),
        ),
      ],
    );
  }
}
