import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../data/bloc/auth/auth_bloc.dart';
import '../../../data/bloc/auth/auth_state.dart';
import '../../../data/bloc/user/user_bloc.dart';
import '../../../data/bloc/user/user_event.dart';
import '../../../data/bloc/user/user_state.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/app_surface_card.dart';
import '../../widgets/role_badge.dart';
import '../../widgets/status_pill.dart';
import '../widgets/create_user_sheet.dart';
class TeamTab extends StatefulWidget {
  const TeamTab({super.key});

  @override
  State<TeamTab> createState() => _TeamTabState();
}

class _TeamTabState extends State<TeamTab> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ValueNotifier<String> _queryNotifier = ValueNotifier<String>('');

  @override
  void dispose() {
    _searchCtrl.dispose();
    _queryNotifier.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteUser(UserModel target) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete User Permanently?'),
        content: Text(
          'Are you sure you want to permanently delete "${target.name}" (${target.email})? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
            child: const Text('Cancel'),
          ),
          AppButton(
            width: 110,
            height: AppSizes.buttonHeightSm,
            label: 'Delete',
            backgroundColor: AppColors.error,
            textColor: AppColors.white,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      context.read<UserBloc>().add(UserDeleteRequested(target.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthBloc, AuthState, UserModel?>(
      selector: (s) => s.user,
      builder: (context, currentUser) {
        if (currentUser == null) {
          return AppSizes.shrink;
        }

        final canManageUsers =
            currentUser.role == AppRoles.superAdmin ||
            currentUser.role == AppRoles.teamLeader;

        if (!canManageUsers) {
          return _TeamMemberAssignedView(user: currentUser);
        }

        final isSuperAdmin = currentUser.role == AppRoles.superAdmin;

        return BlocBuilder<UserBloc, UserState>(
          builder: (context, state) {
            final activeLeaders = state.users
                .where((u) => u.role == AppRoles.teamLeader && u.isActive)
                .toList();

            return RefreshIndicator(
              color: AppColors.textPrimary,
              backgroundColor: AppColors.primaryYellow,
              onRefresh: () async {
                context.read<UserBloc>().add(
                  UsersFetchRequested(
                    role: state.selectedRoleFilter,
                    isActive: state.selectedActiveFilter,
                  ),
                );
              },
              child: ValueListenableBuilder<String>(
                valueListenable: _queryNotifier,
                builder: (context, query, _) {
                  final normalized = query.trim().toLowerCase();
                  final filteredUsers = normalized.isEmpty
                      ? state.users
                      : state.users.where((u) {
                          return u.name.toLowerCase().contains(normalized) ||
                              u.email.toLowerCase().contains(normalized) ||
                              (u.phone?.toLowerCase().contains(normalized) ??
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
                            // Action Header
                            Row(
                              children: [
                                if (isSuperAdmin) ...[
                                  Expanded(
                                    child: AppButton(
                                      height: AppSizes.buttonHeightSm,
                                      backgroundColor: AppColors.white,
                                      borderColor: AppColors.border,
                                      borderRadius: AppSizes.borderRadiusPill,
                                      icon: const Icon(
                                        Icons.person_add_alt_1_outlined,
                                        size: AppSizes.size18,
                                        color: AppColors.textPrimary,
                                      ),
                                      label: 'Add Leader',
                                      textStyle: AppTextThemes.primary12Bold,
                                      onPressed: state.isSubmitting
                                          ? null
                                          : () => CreateUserSheet.show(
                                              context,
                                              isCreatingLeader: true,
                                              currentUserRole: currentUser.role,
                                              availableLeaders: activeLeaders,
                                            ),
                                    ),
                                  ),
                                  AppSizes.widthSpace10,
                                ],
                                Expanded(
                                  child: AppButton(
                                    height: AppSizes.buttonHeightSm,
                                    borderRadius: AppSizes.borderRadiusPill,
                                    icon: const Icon(
                                      Icons.group_add_outlined,
                                      size: AppSizes.size18,
                                      color: AppColors.textPrimary,
                                    ),
                                    textStyle: AppTextThemes.primary12Bold,
                                    label: 'Add Member',
                                    onPressed: state.isSubmitting
                                        ? null
                                        : () => CreateUserSheet.show(
                                            context,
                                            isCreatingLeader: false,
                                            currentUserRole: currentUser.role,
                                            availableLeaders: activeLeaders,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                            AppSizes.heightSpace16,

                            // Instant Local Search Field
                            AppTextField(
                              controller: _searchCtrl,
                              hintText: 'Search by name, email, or phone...',
                              borderRadius: AppSizes.borderRadiusPill,
                              borderColor: AppColors.surfaceSubtle,
                              onChanged: (val) => _queryNotifier.value = val,
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.textSecondary,
                                size: AppSizes.size20,
                              ),
                            ),
                            AppSizes.heightSpace14,

                            // API Role & Active Filters
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  if (isSuperAdmin) ...[
                                    _FilterPill(
                                      label: 'All Roles',
                                      selected:
                                          state.selectedRoleFilter == null,
                                      onTap: () => context.read<UserBloc>().add(
                                        UsersFetchRequested(
                                          isActive: state.selectedActiveFilter,
                                        ),
                                      ),
                                    ),
                                    AppSizes.widthSpace8,
                                    _FilterPill(
                                      label: 'Leaders',
                                      selected:
                                          state.selectedRoleFilter ==
                                          AppRoles.teamLeader,
                                      onTap: () => context.read<UserBloc>().add(
                                        UsersFetchRequested(
                                          role: AppRoles.teamLeader,
                                          isActive: state.selectedActiveFilter,
                                        ),
                                      ),
                                    ),
                                    AppSizes.widthSpace8,
                                    _FilterPill(
                                      label: 'Members',
                                      selected:
                                          state.selectedRoleFilter ==
                                          AppRoles.teamMember,
                                      onTap: () => context.read<UserBloc>().add(
                                        UsersFetchRequested(
                                          role: AppRoles.teamMember,
                                          isActive: state.selectedActiveFilter,
                                        ),
                                      ),
                                    ),
                                    AppSizes.widthSpace8,
                                  ],
                                  _FilterPill(
                                    label: 'Active Only',
                                    selected:
                                        state.selectedActiveFilter == true,
                                    onTap: () => context.read<UserBloc>().add(
                                      UsersFetchRequested(
                                        role: state.selectedRoleFilter,
                                        isActive:
                                            state.selectedActiveFilter == true
                                            ? null
                                            : true,
                                      ),
                                    ),
                                  ),
                                ],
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
                      else if (filteredUsers.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: AppPadding.all(AppSizes.size24),
                              child: const Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.people_outline_rounded,
                                    size: 44,
                                    color: AppColors.textMuted,
                                  ),
                                  AppSizes.heightSpace10,
                                  Text(
                                    'No matching team members found.',
                                    style: AppTextThemes.secondary14Regular,
                                  ),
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
                            itemCount: filteredUsers.length,
                            separatorBuilder: (_, _) => AppSizes.heightSpace12,
                            itemBuilder: (context, index) {
                              final item = filteredUsers[index];
                              final isSelf = item.id == currentUser.id;
                              final isProcessing =
                                  state.processingUserId == item.id;

                              return RepaintBoundary(
                                child: _UserTileCard(
                                  item: item,
                                  isSelf: isSelf,
                                  isProcessing: isProcessing,
                                  onDelete: () => _confirmDeleteUser(item),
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

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.primaryYellow,
      backgroundColor: AppColors.fieldFill,
      side: BorderSide(
        color: selected ? AppColors.primaryYellow : AppColors.border,
      ),
      labelStyle: selected
          ? AppTextThemes.primary13Medium
          : AppTextThemes.secondary13Medium,
      onSelected: (_) => onTap(),
    );
  }
}

class _UserTileCard extends StatelessWidget {
  final UserModel item;
  final bool isSelf;
  final bool isProcessing;
  final VoidCallback onDelete;

  const _UserTileCard({
    required this.item,
    required this.isSelf,
    required this.isProcessing,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: AppPadding.all(AppSizes.size16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.primaryYellowLight,
            foregroundColor: AppColors.textPrimary,
            child: Text(
              item.name.isNotEmpty ? item.name[0].toUpperCase() : '?',
              style: AppTextThemes.primary15Medium,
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
                    Text(item.name, style: AppTextThemes.primary15Medium),
                    RoleBadge(role: item.role, compact: true),
                    StatusPill.active(item.isActive),
                  ],
                ),
                AppSizes.heightSpace4,
                Text(
                  item.email,
                  style: AppTextThemes.secondary12Regular,
                ),
                if (item.teamLeader != null) ...[
                  AppSizes.heightSpace2,
                  Text(
                    'Leader: ${item.teamLeader!.name}',
                    style: AppTextThemes.secondary12Medium,
                  ),
                ],
              ],
            ),
          ),
          if (!isSelf)
            isProcessing
                ? Padding(
                    padding: AppPadding.all(AppSizes.size8),
                    child: const AppLoader(
                      size: AppSizes.size20,
                      strokeWidth: 2,
                    ),
                  )
                : PopupMenuButton<String>(
                    tooltip: 'Manage User',
                    onSelected: (action) {
                      final bloc = context.read<UserBloc>();
                      if (action == 'deactivate') {
                        bloc.add(UserDeactivateRequested(item.id));
                      } else if (action == 'activate') {
                        bloc.add(UserActivateRequested(item.id));
                      } else if (action == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (_) => [
                      if (item.isActive)
                        const PopupMenuItem(
                          value: 'deactivate',
                          child: Row(
                            children: [
                              Icon(
                                Icons.block_rounded,
                                size: AppSizes.size18,
                                color: AppColors.warning,
                              ),
                              AppSizes.widthSpace8,
                              Text(
                                'Deactivate Account',
                                style: AppTextThemes.primary13Medium,
                              ),
                            ],
                          ),
                        )
                      else
                        const PopupMenuItem(
                          value: 'activate',
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_outline,
                                size: AppSizes.size18,
                                color: AppColors.success,
                              ),
                              AppSizes.widthSpace8,
                              Text(
                                'Activate Account',
                                style: AppTextThemes.primary13Medium,
                              ),
                            ],
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: AppSizes.size18,
                              color: AppColors.error,
                            ),
                            AppSizes.widthSpace8,
                            Text(
                              'Delete Permanently',
                              style: AppTextThemes.primary13Medium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
        ],
      ),
    );
  }
}

class _TeamMemberAssignedView extends StatelessWidget {
  final UserModel user;

  const _TeamMemberAssignedView({required this.user});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: AppPadding.all(AppSizes.size20),
          sliver: SliverList.list(
            children: [
              AppSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'My Shoot Team',
                      style: AppTextThemes.primary16Bold,
                    ),
                    AppSizes.heightSpace4,
                    const Text(
                      'Details of your reporting Team Leader from ipopi-shoot.',
                      style: AppTextThemes.secondary12Regular,
                    ),
                    AppSizes.heightSpace18,
                    Container(
                      padding: AppPadding.all(),
                      decoration: BoxDecoration(
                        color: AppColors.fieldFill,
                        borderRadius: BorderRadius.circular(
                          AppSizes.borderRadiusMd,
                        ),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.supervisor_account_outlined,
                            color: AppColors.primaryYellowText,
                            size: AppSizes.size28,
                          ),
                          AppSizes.widthSpace14,
                          Expanded(
                            child: user.teamLeader != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.teamLeader!.name,
                                        style: AppTextThemes.primary15Medium,
                                      ),
                                      AppSizes.heightSpace2,
                                      Text(
                                        user.teamLeader!.email,
                                        style: AppTextThemes.secondary12Regular,
                                      ),
                                    ],
                                  )
                                : const Text(
                                    'No specific Team Leader assigned yet.',
                                    style: AppTextThemes.secondary14Regular,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
