import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/routes/app_routes.dart';
import '../../core/text_themes/app_text_themes.dart';
import '../../core/utils/app_snackbar.dart';
import '../../core/utils/validators.dart';
import '../../data/bloc/auth/auth_bloc.dart';
import '../../data/bloc/auth/auth_event.dart';
import '../../data/bloc/auth/auth_state.dart';
import '../../data/bloc/user/user_bloc.dart';
import '../../data/bloc/user/user_event.dart';
import '../../data/bloc/user/user_state.dart';
import '../../data/models/user_model.dart';
import '../widgets/app_button.dart';
import '../widgets/app_loader.dart';
import '../widgets/app_surface_card.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/role_badge.dart';
import '../widgets/status_pill.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialRoleData();
    });
  }

  void _loadInitialRoleData() {
    final user = context.read<AuthBloc>().state.user;
    if (user == null) {
      Get.offAllNamed(AppRoutes.login);
      return;
    }

    if (user.role == AppRoles.superAdmin || user.role == AppRoles.teamLeader) {
      context.read<UserBloc>().add(const UsersFetchRequested());
    }
  }

  void _logout() {
    context.read<UserBloc>().add(const UsersStateCleared());
    context.read<AuthBloc>().add(const AuthLogoutRequested());
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> _showCreateUserDialog({
    required bool isCreatingLeader,
    required String currentUserRole,
    required List<UserModel> availableLeaders,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    String? selectedLeaderId;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              title: Text(
                isCreatingLeader ? 'Create Team Leader' : 'Create Team Member',
                style: AppTextThemes.headlineMedium,
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomTextField(
                          label: 'Full Name',
                          hintText: 'e.g. Rahul Sharma',
                          controller: nameCtrl,
                          prefixIcon: Icons.person_outline_rounded,
                          validator: AppValidators.name,
                        ),
                        AppSizes.heightSpace14,
                        CustomTextField(
                          label: 'Email Address',
                          hintText: 'e.g. rahul@ipopi.com',
                          controller: emailCtrl,
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          validator: AppValidators.email,
                        ),
                        AppSizes.heightSpace14,
                        CustomTextField(
                          label: 'Temporary Password',
                          hintText: 'Minimum 6 characters',
                          controller: passwordCtrl,
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          validator: AppValidators.createPassword,
                        ),
                        AppSizes.heightSpace14,
                        CustomTextField(
                          label: 'Phone Number (Optional)',
                          hintText: 'e.g. 9876543210',
                          controller: phoneCtrl,
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          validator: AppValidators.optionalPhone,
                        ),
                        if (!isCreatingLeader &&
                            currentUserRole == AppRoles.superAdmin &&
                            availableLeaders.isNotEmpty) ...[
                          AppSizes.heightSpace14,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Assign Team Leader (Optional)',
                                style: AppTextThemes.titleMedium.copyWith(
                                  fontSize: 13.5,
                                ),
                              ),
                              AppSizes.heightSpace8,
                              DropdownButtonFormField<String?>(
                                initialValue: selectedLeaderId,
                                dropdownColor: AppColors.white,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: AppColors.fieldFill,
                                  contentPadding: AppPadding.symmetric(
                                    horizontal: AppSizes.size14,
                                    vertical: AppSizes.size14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.borderRadiusMd,
                                    ),
                                    borderSide: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                ),
                                items: [
                                  const DropdownMenuItem<String?>(
                                    value: null,
                                    child: Text('Unassigned'),
                                  ),
                                  ...availableLeaders.map(
                                    (leader) => DropdownMenuItem<String?>(
                                      value: leader.id,
                                      child: Text(
                                        '${leader.name} (${leader.email})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                                onChanged: (val) {
                                  setModalState(() {
                                    selectedLeaderId = val;
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                  ),
                  child: const Text('Cancel'),
                ),
                AppButton(
                  width: 150,
                  height: 44,
                  label: isCreatingLeader ? 'Create Leader' : 'Create Member',
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) {
                      return;
                    }
                    final userBloc = this.context.read<UserBloc>();
                    if (isCreatingLeader) {
                      userBloc.add(
                        TeamLeaderCreateRequested(
                          name: nameCtrl.text,
                          email: emailCtrl.text,
                          password: passwordCtrl.text,
                          phone: phoneCtrl.text,
                        ),
                      );
                    } else {
                      userBloc.add(
                        TeamMemberCreateRequested(
                          name: nameCtrl.text,
                          email: emailCtrl.text,
                          password: passwordCtrl.text,
                          phone: phoneCtrl.text,
                          teamLeaderId: selectedLeaderId,
                        ),
                      );
                    }
                    Navigator.of(dialogContext).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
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
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state.status == AuthStatus.unauthenticated) {
              Get.offAllNamed(AppRoutes.login);
            } else if (state.errorMessage != null) {
              AppSnackbar.error(state.errorMessage!);
            } else if (state.infoMessage != null) {
              AppSnackbar.info(state.infoMessage!);
            }
          },
        ),
        BlocListener<UserBloc, UserState>(
          listener: (context, state) {
            if (state.errorMessage != null) {
              AppSnackbar.error(state.errorMessage!);
            } else if (state.successMessage != null) {
              AppSnackbar.success(state.successMessage!);
            }
          },
        ),
      ],
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, authState) {
          final currentUser = authState.user;
          if (currentUser == null) {
            return const Scaffold(
              body: Center(child: AppLoader(size: 28)),
            );
          }

          final canManageUsers = currentUser.role == AppRoles.superAdmin ||
              currentUser.role == AppRoles.teamLeader;

          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.primaryYellow,
                      borderRadius: BorderRadius.circular(AppSizes.size10),
                    ),
                    child: const Icon(
                      Icons.camera_enhance_rounded,
                      color: AppColors.textPrimary,
                      size: 19,
                    ),
                  ),
                  AppSizes.widthSpace10,
                  const Text(AppConstants.appName),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Check /health API',
                  onPressed: () {
                    context
                        .read<AuthBloc>()
                        .add(const AuthServerHealthRequested());
                  },
                  icon: const Icon(Icons.monitor_heart_outlined),
                ),
                IconButton(
                  tooltip: 'Sync /auth/me Profile',
                  onPressed: authState.isRefreshingProfile
                      ? null
                      : () {
                          context
                              .read<AuthBloc>()
                              .add(const AuthProfileRefreshRequested());
                        },
                  icon: authState.isRefreshingProfile
                      ? const AppLoader(
                          size: AppSizes.size18,
                          strokeWidth: 2,
                        )
                      : const Icon(Icons.sync_rounded),
                ),
                IconButton(
                  tooltip: 'Sign Out',
                  onPressed: _logout,
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.error,
                  ),
                ),
                AppSizes.widthSpace8,
              ],
            ),
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: RefreshIndicator(
                  color: AppColors.textPrimary,
                  backgroundColor: AppColors.primaryYellow,
                  onRefresh: () async {
                    context
                        .read<AuthBloc>()
                        .add(const AuthProfileRefreshRequested());
                    if (canManageUsers) {
                      final userState = context.read<UserBloc>().state;
                      context.read<UserBloc>().add(
                            UsersFetchRequested(
                              role: userState.selectedRoleFilter,
                              isActive: userState.selectedActiveFilter,
                            ),
                          );
                    }
                  },
                  child: ListView(
                    padding: AppPadding.all(AppSizes.size20),
                    children: [
                      _ProfileSummaryCard(
                        user: currentUser,
                        isHealthy: authState.healthStatus?.isHealthy == true,
                      ),
                      AppSizes.heightSpace20,
                      if (canManageUsers)
                        _UserManagementSection(
                          currentUser: currentUser,
                          onCreateLeader: (leaders) => _showCreateUserDialog(
                            isCreatingLeader: true,
                            currentUserRole: currentUser.role,
                            availableLeaders: leaders,
                          ),
                          onCreateMember: (leaders) => _showCreateUserDialog(
                            isCreatingLeader: false,
                            currentUserRole: currentUser.role,
                            availableLeaders: leaders,
                          ),
                          onDeleteUser: _confirmDeleteUser,
                        )
                      else
                        _TeamMemberWorkspaceCard(user: currentUser),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProfileSummaryCard extends StatelessWidget {
  final UserModel user;
  final bool isHealthy;

  const _ProfileSummaryCard({
    required this.user,
    required this.isHealthy,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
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
                label: isHealthy ? 'Backend Connected' : 'API Ready',
                color: isHealthy
                    ? AppColors.success
                    : AppColors.primaryYellowText,
                backgroundColor: isHealthy
                    ? AppColors.successLight
                    : AppColors.primaryYellowLight,
              ),
            ],
          ),
          AppSizes.heightSpace14,
          Text(
            'Hello, ${user.name}',
            style: AppTextThemes.headlineLarge,
          ),
          AppSizes.heightSpace4,
          Text(
            AppRoles.subtitle(user.role),
            style: AppTextThemes.bodyMedium,
          ),
          const Divider(height: AppSizes.size28),
          Wrap(
            spacing: AppSizes.size24,
            runSpacing: AppSizes.size10,
            children: [
              _InfoChip(icon: Icons.mail_outline_rounded, text: user.email),
              if (user.phone != null && user.phone!.isNotEmpty)
                _InfoChip(
                  icon: Icons.phone_outlined,
                  text: user.phone!,
                ),
              if (user.teamLeader != null)
                _InfoChip(
                  icon: Icons.supervisor_account_outlined,
                  text: 'Team Leader: ${user.teamLeader!.name}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: AppColors.textSecondary),
        AppSizes.widthSpace6,
        Flexible(child: Text(text, style: AppTextThemes.bodyMedium)),
      ],
    );
  }
}

class _UserManagementSection extends StatelessWidget {
  final UserModel currentUser;
  final void Function(List<UserModel> leaders) onCreateLeader;
  final void Function(List<UserModel> leaders) onCreateMember;
  final void Function(UserModel target) onDeleteUser;

  const _UserManagementSection({
    required this.currentUser,
    required this.onCreateLeader,
    required this.onCreateMember,
    required this.onDeleteUser,
  });

  @override
  Widget build(BuildContext context) {
    final isSuperAdmin = currentUser.role == AppRoles.superAdmin;

    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        final activeLeaders = state.users
            .where((u) => u.role == AppRoles.teamLeader && u.isActive)
            .toList();

        return AppSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSizes.size12,
                runSpacing: AppSizes.size12,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSuperAdmin
                            ? 'Organization Users (${state.users.length})'
                            : 'My Shoot Team (${state.users.length})',
                        style: AppTextThemes.headlineMedium,
                      ),
                      AppSizes.heightSpace2,
                      Text(
                        isSuperAdmin
                            ? 'Manage Team Leaders and Team Members via /api/v1/users'
                            : 'Create and manage Team Members assigned to your team',
                        style: AppTextThemes.bodySmall,
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: AppSizes.size10,
                    runSpacing: AppSizes.size10,
                    children: [
                      if (isSuperAdmin)
                        AppButton(
                          width: 165,
                          height: AppSizes.buttonHeightSm,
                          backgroundColor: AppColors.white,
                          borderColor: AppColors.border,
                          icon: const Icon(
                            Icons.person_add_alt_1_outlined,
                            size: AppSizes.size18,
                            color: AppColors.textPrimary,
                          ),
                          label: 'Add Leader',
                          isLoading: state.isSubmitting,
                          onPressed: () => onCreateLeader(activeLeaders),
                        ),
                      AppButton(
                        width: 170,
                        height: AppSizes.buttonHeightSm,
                        icon: const Icon(
                          Icons.group_add_outlined,
                          size: AppSizes.size18,
                          color: AppColors.textPrimary,
                        ),
                        label: 'Add Member',
                        isLoading: state.isSubmitting,
                        onPressed: () => onCreateMember(activeLeaders),
                      ),
                    ],
                  ),
                ],
              ),
              AppSizes.heightSpace16,
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (isSuperAdmin) ...[
                      ChoiceChip(
                        label: const Text('All Roles'),
                        selected: state.selectedRoleFilter == null,
                        onSelected: (_) {
                          context.read<UserBloc>().add(
                                UsersFetchRequested(
                                  isActive: state.selectedActiveFilter,
                                ),
                              );
                        },
                      ),
                      AppSizes.widthSpace8,
                      ChoiceChip(
                        label: const Text('Leaders'),
                        selected:
                            state.selectedRoleFilter == AppRoles.teamLeader,
                        onSelected: (_) {
                          context.read<UserBloc>().add(
                                UsersFetchRequested(
                                  role: AppRoles.teamLeader,
                                  isActive: state.selectedActiveFilter,
                                ),
                              );
                        },
                      ),
                      AppSizes.widthSpace8,
                      ChoiceChip(
                        label: const Text('Members'),
                        selected:
                            state.selectedRoleFilter == AppRoles.teamMember,
                        onSelected: (_) {
                          context.read<UserBloc>().add(
                                UsersFetchRequested(
                                  role: AppRoles.teamMember,
                                  isActive: state.selectedActiveFilter,
                                ),
                              );
                        },
                      ),
                      AppSizes.widthSpace12,
                    ],
                    FilterChip(
                      label: const Text('Active Only'),
                      selected: state.selectedActiveFilter == true,
                      onSelected: (selected) {
                        context.read<UserBloc>().add(
                              UsersFetchRequested(
                                role: state.selectedRoleFilter,
                                isActive: selected ? true : null,
                              ),
                            );
                      },
                    ),
                    AppSizes.widthSpace8,
                    IconButton(
                      tooltip: 'Refresh Users List',
                      onPressed: () {
                        context.read<UserBloc>().add(
                              UsersFetchRequested(
                                role: state.selectedRoleFilter,
                                isActive: state.selectedActiveFilter,
                              ),
                            );
                      },
                      icon: const Icon(
                        Icons.refresh_rounded,
                        size: AppSizes.size20,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: AppSizes.size24),
              if (state.isLoading)
                Padding(
                  padding: AppPadding.symmetric(vertical: 36),
                  child: const Center(
                    child: AppLoader(size: 28),
                  ),
                )
              else if (state.users.isEmpty)
                Padding(
                  padding: AppPadding.symmetric(vertical: AppSizes.size32),
                  child: const Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.people_outline_rounded,
                          size: 42,
                          color: AppColors.textMuted,
                        ),
                        AppSizes.heightSpace10,
                        Text(
                          'No users found for the current filter.',
                          style: AppTextThemes.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.users.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: AppSizes.size20),
                  itemBuilder: (context, index) {
                    final item = state.users[index];
                    final isSelf = item.id == currentUser.id;
                    final isProcessing = state.processingUserId == item.id;

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 21,
                          backgroundColor: AppColors.primaryYellowLight,
                          foregroundColor: AppColors.textPrimary,
                          child: Text(
                            item.name.isNotEmpty
                                ? item.name[0].toUpperCase()
                                : '?',
                            style: AppTextThemes.titleMedium,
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
                                    item.name,
                                    style: AppTextThemes.titleMedium,
                                  ),
                                  RoleBadge(role: item.role, compact: true),
                                  StatusPill.active(item.isActive),
                                ],
                              ),
                              AppSizes.heightSpace4,
                              Text(
                                item.email,
                                style: AppTextThemes.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (item.teamLeader != null) ...[
                                AppSizes.heightSpace2,
                                Text(
                                  'Assigned Leader: ${item.teamLeader!.name}',
                                  style: AppTextThemes.bodySmall,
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
                                      bloc.add(
                                        UserDeactivateRequested(item.id),
                                      );
                                    } else if (action == 'activate') {
                                      bloc.add(UserActivateRequested(item.id));
                                    } else if (action == 'delete') {
                                      onDeleteUser(item);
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
                                            Text('Deactivate Account'),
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
                                            Text('Activate Account'),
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
                                          Text('Delete Permanently'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TeamMemberWorkspaceCard extends StatelessWidget {
  final UserModel user;

  const _TeamMemberWorkspaceCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Shoot Crew Workspace',
            style: AppTextThemes.headlineMedium,
          ),
          AppSizes.heightSpace8,
          const Text(
            'Your account is authenticated via the unified IPOPI Shoot API (/api/v1/auth/me). Below are your active team assignment details.',
            style: AppTextThemes.bodyMedium,
          ),
          AppSizes.heightSpace18,
          Container(
            padding: AppPadding.all(),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.groups_2_outlined,
                  color: AppColors.primaryYellowText,
                  size: AppSizes.size28,
                ),
                AppSizes.widthSpace14,
                Expanded(
                  child: user.teamLeader != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Reporting Team Leader: ${user.teamLeader!.name}',
                              style: AppTextThemes.titleMedium,
                            ),
                            AppSizes.heightSpace2,
                            Text(
                              user.teamLeader!.email,
                              style: AppTextThemes.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        )
                      : const Text(
                          'You are currently not assigned to a specific Team Leader.',
                          style: AppTextThemes.bodyMedium,
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
