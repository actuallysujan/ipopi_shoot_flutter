import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/text_themes/app_text_themes.dart';

class RoleBadge extends StatelessWidget {
  final String role;
  final bool compact;

  const RoleBadge({
    super.key,
    required this.role,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg, IconData icon) = switch (role) {
      AppRoles.superAdmin => (
          AppColors.superAdminBadge,
          AppColors.superAdminBg,
          Icons.shield_outlined,
        ),
      AppRoles.hr => (
          AppColors.hrBadge,
          AppColors.hrBg,
          Icons.fact_check_outlined,
        ),
      AppRoles.teamLeader => (
          AppColors.teamLeaderBadge,
          AppColors.teamLeaderBg,
          Icons.groups_2_outlined,
        ),
      _ => (
          AppColors.teamMemberBadge,
          AppColors.teamMemberBg,
          Icons.camera_alt_outlined,
        ),
    };

    return Container(
      padding: AppPadding.symmetric(
        horizontal: compact ? AppSizes.size8 : AppSizes.size10,
        vertical: compact ? AppSizes.size4 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSizes.size20),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 13 : 15, color: fg),
          AppSizes.widthSpace6,
          Text(
            AppRoles.label(role),
            style: (compact
                    ? AppTextThemes.secondary11Medium
                    : AppTextThemes.secondary12Medium)
                .copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

class DesignationBadge extends StatelessWidget {
  final String? designation;

  const DesignationBadge({
    super.key,
    required this.designation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppPadding.symmetric(
        horizontal: AppSizes.size8,
        vertical: AppSizes.size4,
      ),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(AppSizes.size20),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        AppDesignations.label(designation),
        style: AppTextThemes.secondary11Medium,
      ),
    );
  }
}
