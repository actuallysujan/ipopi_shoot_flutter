import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/text_themes/app_text_field.dart';
import '../../../core/text_themes/app_text_themes.dart';
import '../../../core/utils/validators.dart';
import '../../../data/bloc/user/user_bloc.dart';
import '../../../data/bloc/user/user_event.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_button.dart';

/// Smooth, keyboard-aware modal bottom sheet for creating Team Leaders & Members.
class CreateUserSheet extends StatefulWidget {
  final bool isCreatingLeader;
  final String currentUserRole;
  final List<UserModel> availableLeaders;

  const CreateUserSheet({
    super.key,
    required this.isCreatingLeader,
    required this.currentUserRole,
    required this.availableLeaders,
  });

  static Future<void> show(
    BuildContext context, {
    required bool isCreatingLeader,
    required String currentUserRole,
    required List<UserModel> availableLeaders,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CreateUserSheet(
        isCreatingLeader: isCreatingLeader,
        currentUserRole: currentUserRole,
        availableLeaders: availableLeaders,
      ),
    );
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

    final userBloc = context.read<UserBloc>();
    if (widget.isCreatingLeader) {
      userBloc.add(
        TeamLeaderCreateRequested(
          name: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          phone: _phoneCtrl.text,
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
          teamLeaderId: resolvedLeaderId,
        ),
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final leaderMap = <String, String>{
      _unassignedKey: 'Unassigned',
      for (final leader in widget.availableLeaders)
        leader.id: '${leader.name} (${leader.email})',
    };

    return SingleChildScrollView(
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
                // Drag Handle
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
                      widget.isCreatingLeader
                          ? 'Add Team Leader'
                          : 'Add Team Member',
                      style: AppTextThemes.headlineMedium,
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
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
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  prefixIcon: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.textSecondary,
                    size: AppSizes.size20,
                  ),
                ),

                if (!widget.isCreatingLeader &&
                    widget.currentUserRole == AppRoles.superAdmin &&
                    widget.availableLeaders.isNotEmpty) ...[
                  AppSizes.heightSpace14,
                  AppDropdown<String>(
                    label: 'Assign Team Leader',
                    hintText: 'Select a Team Leader',
                    value: _selectedLeaderId,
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
                  label:
                      widget.isCreatingLeader ? 'Create Leader' : 'Create Member',
                  height: AppSizes.buttonHeightLg,
                  borderRadius: AppSizes.borderRadiusPill,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
