import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import '../text_themes/app_text_themes.dart';

class AppSnackbar {
  AppSnackbar._();

  static void success(String message, {String title = 'Success'}) {
    _show(
      title: title,
      message: message,
      backgroundColor: AppColors.success,
      icon: Icons.check_circle_outline_rounded,
    );
  }

  static void error(String message, {String title = 'Error'}) {
    _show(
      title: title,
      message: message,
      backgroundColor: AppColors.error,
      icon: Icons.error_outline_rounded,
    );
  }

  static void info(String message, {String title = 'Notice'}) {
    _show(
      title: title,
      message: message,
      backgroundColor: AppColors.textPrimary,
      icon: Icons.info_outline_rounded,
    );
  }

  static void _show({
    required String title,
    required String message,
    required Color backgroundColor,
    required IconData icon,
  }) {
    if (Get.isSnackbarOpen) {
      Get.closeCurrentSnackbar();
    }
    Get.snackbar(
      title,
      message,
      titleText: Text(
        title,
        style: AppTextThemes.titleMedium.copyWith(color: AppColors.white),
      ),
      messageText: Text(
        message,
        style: AppTextThemes.bodyMedium.copyWith(color: AppColors.white),
      ),
      snackPosition: SnackPosition.TOP,
      backgroundColor: backgroundColor,
      colorText: AppColors.white,
      icon: Icon(icon, color: AppColors.white),
      margin: AppPadding.all(),
      borderRadius: AppSizes.borderRadiusMd,
      duration: const Duration(seconds: 3),
    );
  }
}
