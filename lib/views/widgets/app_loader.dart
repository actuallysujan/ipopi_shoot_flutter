import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Centralized loading spinner widget used inside buttons, pills, and screens.
class AppLoader extends StatelessWidget {
  final Color color;
  final double size;
  final double strokeWidth;

  const AppLoader({
    super.key,
    this.color = AppColors.textPrimary,
    this.size = 20,
    this.strokeWidth = 2.5,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size,
      width: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}
