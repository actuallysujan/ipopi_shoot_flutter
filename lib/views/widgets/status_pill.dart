import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/text_themes/app_text_themes.dart';
import 'app_loader.dart';

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color backgroundColor;
  final bool isLoading;
  final VoidCallback? onTap;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.isLoading = false,
    this.onTap,
  });

  factory StatusPill.active(bool isActive) {
    return StatusPill(
      label: isActive ? 'Active' : 'Deactivated',
      color: isActive ? AppColors.success : AppColors.error,
      backgroundColor:
          isActive ? AppColors.successLight : AppColors.errorLight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: AppPadding.symmetric(horizontal: AppSizes.size10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSizes.size20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            AppLoader(
              color: color,
              size: AppSizes.size10,
              strokeWidth: 1.8,
            )
          else
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          AppSizes.widthSpace6,
          Text(
            label,
            style: AppTextThemes.secondary11Medium.copyWith(color: color),
          ),
          if (onTap != null) ...[
            AppSizes.widthSpace4,
            Icon(Icons.refresh_rounded, size: 13, color: color),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return pill;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.size20),
      child: pill,
    );
  }
}
