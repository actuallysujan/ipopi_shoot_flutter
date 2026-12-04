import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/text_themes/app_text_themes.dart';
import 'app_loader.dart';

/// Unified reusable elevated button used across the entire application.
///
/// Supports optional [loadingLabel] (e.g. `'Creating...'`) so long-running
/// actions can display both a spinner and status text inside the button.
class AppButton extends StatelessWidget {
  final String label;
  final String? loadingLabel;
  final VoidCallback? onPressed;
  final double? width;
  final double height;
  final double borderRadius;
  final double elevation;
  final TextStyle? textStyle;
  final Color? shadowColor;
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;
  final Widget? icon;
  final bool isLoading;
  final Color? loadingIndicatorColor;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loadingLabel,
    this.textStyle,
    this.icon,
    this.width = double.infinity,
    this.height = AppSizes.buttonHeight,
    this.borderRadius = AppSizes.borderRadiusMd,
    this.elevation = 0,
    this.shadowColor,
    this.borderColor = AppColors.transparent,
    this.backgroundColor = AppColors.primaryYellow,
    this.textColor = AppColors.textPrimary,
    this.isLoading = false,
    this.loadingIndicatorColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = (textStyle ?? AppTextThemes.primary15Bold).copyWith(
      color: textStyle?.color ?? textColor,
    );
    final effectiveLoaderColor = loadingIndicatorColor ?? textColor;

    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: elevation,
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          disabledBackgroundColor: backgroundColor.withValues(alpha: 0.7),
          disabledForegroundColor: textColor,
          shadowColor: shadowColor ?? backgroundColor.withValues(alpha: 0.3),
          side: BorderSide(color: borderColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: isLoading
            ? (loadingLabel != null
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppLoader(
                        color: effectiveLoaderColor,
                        size: AppSizes.size18,
                        strokeWidth: 2.3,
                      ),
                      AppSizes.widthSpace10,
                      Flexible(
                        child: Text(
                          loadingLabel!,
                          overflow: TextOverflow.ellipsis,
                          style: effectiveStyle,
                        ),
                      ),
                    ],
                  )
                : AppLoader(
                    color: effectiveLoaderColor,
                    size: AppSizes.size20,
                    strokeWidth: 2.5,
                  ))
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[icon!, AppSizes.widthSpace8],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: effectiveStyle,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
