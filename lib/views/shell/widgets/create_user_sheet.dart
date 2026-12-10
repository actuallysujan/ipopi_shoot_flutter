import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/utils/validators.dart';
import '../../../data/bloc/user/user_bloc.dart';
import '../../../data/bloc/user/user_event.dart';
import '../../../data/bloc/user/user_state.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';

/// Smooth, keyboard-aware modal bottom sheet for creating HR, Team Leaders & Team Members.
/// Shows `"Creating..."` loading state inside [AppButton], then closes the sheet
/// and displays the confirmation snackbar upon completion.
class CreateUserSheet extends StatefulWidget {
  final bool isCreatingLeader;
  final String? targetRole;
  final String currentUserRole;
  final List<UserModel> availableLeaders;

  const CreateUserSheet({
    super.key,
    this.isCreatingLeader = false,
    this.targetRole,
    required this.currentUserRole,
    required this.availableLeaders,
  });

  String get resolvedRole =>
      targetRole ??
      (isCreatingLeader ? AppRoles.teamLeader : AppRoles.teamMember);

  static Future<void> show(
    BuildContext context, {
    bool isCreatingLeader = false,
    String? targetRole,
    required String currentUserRole,
    required List<UserModel> availableLeaders,
  }) async {
    final userBloc = context.read<UserBloc>();
    final successMessage = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<UserBloc>.value(
        value: userBloc,
        child: CreateUserSheet(
          isCreatingLeader: isCreatingLeader,
          targetRole: targetRole,
          currentUserRole: currentUserRole,
          availableLeaders: availableLeaders,
        ),
      ),
    );

    if (successMessage != null && successMessage.isNotEmpty) {
      AppSnackbar.success(successMessage);
    }
  }

  @override
  State<CreateUserSheet> createState() => _CreateUserSheetState();
}

class _CreateUserSheetState extends State<CreateUserSheet> {
  static const String _unassignedKey = '__unassigned__';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();

  String? _selectedLeaderId = _unassignedKey;
  late String _selectedDesignation;
  bool _hasSubmitted = false;

  @override
  void initState() {
    super.initState();
    _selectedDesignation = switch (widget.resolvedRole) {
      AppRoles.hr => AppDesignations.hr,
      AppRoles.teamLeader => AppDesignations.manager,
      _ => AppDesignations.photographer,
    };
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    _hasSubmitted = true;
    final userBloc = context.read<UserBloc>();
    final role = widget.resolvedRole;

    if (role == AppRoles.hr) {
      userBloc.add(
        HrUserCreateRequested(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          phone: _phoneCtrl.text,
          designation: _selectedDesignation,
        ),
      );
    } else if (role == AppRoles.teamLeader) {
      userBloc.add(
        TeamLeaderCreateRequested(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          phone: _phoneCtrl.text,
          designation: _selectedDesignation,
        ),
      );
    } else {
      final resolvedLeaderId =
          (_selectedLeaderId == null || _selectedLeaderId == _unassignedKey)
              ? null
              : _selectedLeaderId;
      userBloc.add(
        TeamMemberCreateRequested(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          phone: _phoneCtrl.text,
          designation: _selectedDesignation,
          teamLeaderId: resolvedLeaderId,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final role = widget.resolvedRole;
    final leaderMap = <String, String>{
      _unassignedKey: 'Unassigned',
      for (final leader in widget.availableLeaders)
        leader.id: '${leader.name} (${leader.email})',
    };

    final (String sheetTitle, String buttonLabel) = switch (role) {
      AppRoles.hr => ('Add HR Reviewer', 'Create HR Account'),
      AppRoles.teamLeader => ('Add Team Leader', 'Create Leader'),
      _ => ('Add Team Member', 'Create Member'),
    };

    return BlocConsumer<UserBloc, UserState>(
      listenWhen: (prev, curr) =>
          _hasSubmitted && prev.isSubmitting && !curr.isSubmitting,
      listener: (context, state) {
        _hasSubmitted = false;
        if (state.successMessage != null && state.errorMessage == null) {
          Navigator.of(context).pop(state.successMessage);
        } else if (state.errorMessage != null) {
          AppSnackbar.error(state.errorMessage!);
        }
      },
      builder: (context, state) {
        final isSubmitting = state.isSubmitting;

        return PopScope(
          canPop: !isSubmitting,
          child: SingleChildScrollView(
            padding: AppPadding.bottomInset(
              bottomInset,
              h: AppSizes.size24,
              top: AppSizes.size16,
              extraBottom: AppSizes.size24,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Form(
                  key: _formKey,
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

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            sheetTitle,
                            style: AppTextThemes.primary20Bold,
                          ),
                          IconButton(
                            onPressed: isSubmitting
                                ? null
                                : () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      AppSizes.heightSpace16,

                      AppTextField(
                        label: 'Full Name',
                        hintText: 'e.g. Rahul Sharma',
                        controller: _nameCtrl,
                        isRequired: true,
                        enabled: !isSubmitting,
                        prefixIcon: const Icon(
                          Icons.person_outline_rounded,
                          color: AppColors.textSecondary,
                          size: AppSizes.size20,
                        ),
                        validator: AppValidators.name,
                      ),
                      AppSizes.heightSpace14,

                      AppTextField(
                        label: 'Email Address',
                        hintText: 'e.g. rahul@ipopi.com',
                        controller: _emailCtrl,
                        fieldType: AppFieldType.email,
                        isRequired: true,
                        enabled: !isSubmitting,
                        prefixIcon: const Icon(
                          Icons.mail_outline_rounded,
                          color: AppColors.textSecondary,
                          size: AppSizes.size20,
                        ),
                      ),
                      AppSizes.heightSpace14,

                      AppTextField(
                        label: 'Temporary Password',
                        hintText: 'Minimum 6 characters',
                        controller: _passwordCtrl,
                        fieldType: AppFieldType.password,
                        isRequired: true,
                        enabled: !isSubmitting,
                        prefixIcon: const Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.textSecondary,
                          size: AppSizes.size20,
                        ),
                        validator: AppValidators.createPassword,
                      ),
                      AppSizes.heightSpace14,

                      AppTextField(
                        label: 'Phone Number',
                        hintText: 'e.g. 9876543210',
                        controller: _phoneCtrl,
                        fieldType: AppFieldType.phone,
                        enabled: !isSubmitting,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        prefixIcon: const Icon(
                          Icons.phone_outlined,
                          color: AppColors.textSecondary,
                          size: AppSizes.size20,
                        ),
                      ),
                      AppSizes.heightSpace14,

                      AppDropdown<String>(
                        label: 'Crew Designation',
                        hintText: 'Select designation',
                        value: _selectedDesignation,
                        enabled: !isSubmitting,
                        items: AppDesignations.all,
                        itemLabelBuilder: AppDesignations.label,
                        prefixIcon: const Icon(
                          Icons.work_outline_rounded,
                          color: AppColors.textSecondary,
                          size: AppSizes.size20,
                        ),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _selectedDesignation = val);
                          }
                        },
                      ),

                      if (role == AppRoles.teamMember &&
                          widget.currentUserRole == AppRoles.superAdmin &&
                          widget.availableLeaders.isNotEmpty) ...[
                        AppSizes.heightSpace14,
                        AppDropdown<String>(
                          label: 'Assign Team Leader',
                          hintText: 'Select a Team Leader',
                          value: _selectedLeaderId,
                          enabled: !isSubmitting,
                          items: leaderMap.keys.toList(),
                          itemLabelBuilder: (id) => leaderMap[id] ?? id,
                          prefixIcon: const Icon(
                            Icons.supervisor_account_outlined,
                            color: AppColors.textSecondary,
                            size: AppSizes.size20,
                          ),
                          onChanged: (val) {
                            setState(() {
                              _selectedLeaderId = val;
                            });
                          },
                        ),
                      ],

                      AppSizes.heightSpace24,
                      AppButton(
                        label: buttonLabel,
                        loadingLabel: 'Creating...',
                        isLoading: isSubmitting,
                        height: AppSizes.buttonHeightLg,
                        borderRadius: AppSizes.borderRadiusPill,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
