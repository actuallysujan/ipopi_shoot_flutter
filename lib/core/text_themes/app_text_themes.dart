import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../constants/app_sizes.dart';
import 'app_fonts.dart';

/// Smooth, jank-free scroll behavior applied globally across all platforms.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}

/// Centralized typography & global theme configuration.
///
/// Naming convention: `<color><fontSize><Weight>`
/// Examples:
/// - `AppTextThemes.primary16Bold`   -> `AppColors.textPrimary`, 16px, Bold (700)
/// - `AppTextThemes.primary14Medium` -> `AppColors.textPrimary`, 14px, Medium (500)
/// - `AppTextThemes.secondary14Regular` -> `AppColors.textSecondary`, 14px, Regular (400)
/// - `AppTextThemes.muted12Regular`  -> `AppColors.textMuted`, 12px, Regular (400)
class AppTextThemes {
  AppTextThemes._();

  // ---------------------------------------------------------------------------
  // Primary Text Styles (AppColors.textPrimary)
  // ---------------------------------------------------------------------------

  static const TextStyle primary32Bold = TextStyle(
    fontSize: 32,
    fontWeight: AppFonts.bold,
    letterSpacing: -0.6,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary30Bold = TextStyle(
    fontSize: 30,
    fontWeight: AppFonts.bold,
    letterSpacing: -0.5,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary28Bold = TextStyle(
    fontSize: 28,
    fontWeight: AppFonts.bold,
    letterSpacing: -0.5,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary24Bold = TextStyle(
    fontSize: 24,
    fontWeight: AppFonts.bold,
    letterSpacing: -0.4,
    height: 1.25,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary20Bold = TextStyle(
    fontSize: 20,
    fontWeight: AppFonts.bold,
    letterSpacing: -0.3,
    height: 1.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary18Bold = TextStyle(
    fontSize: 18,
    fontWeight: AppFonts.bold,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary16Bold = TextStyle(
    fontSize: 16,
    fontWeight: AppFonts.bold,
    height: 1.35,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary16Medium = TextStyle(
    fontSize: 16,
    fontWeight: AppFonts.medium,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary15Bold = TextStyle(
    fontSize: 15,
    fontWeight: AppFonts.bold,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary15Medium = TextStyle(
    fontSize: 15,
    fontWeight: AppFonts.medium,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary15Regular = TextStyle(
    fontSize: 15,
    fontWeight: AppFonts.regular,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary14Bold = TextStyle(
    fontSize: 14,
    fontWeight: AppFonts.bold,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary14Medium = TextStyle(
    fontSize: 14,
    fontWeight: AppFonts.medium,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary14Regular = TextStyle(
    fontSize: 14,
    fontWeight: AppFonts.regular,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary13Bold = TextStyle(
    fontSize: 13,
    fontWeight: AppFonts.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary13Medium = TextStyle(
    fontSize: 13,
    fontWeight: AppFonts.medium,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary12Bold = TextStyle(
    fontSize: 12,
    fontWeight: AppFonts.bold,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary12Medium = TextStyle(
    fontSize: 12,
    fontWeight: AppFonts.medium,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary12Regular = TextStyle(
    fontSize: 12,
    fontWeight: AppFonts.regular,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary11Bold = TextStyle(
    fontSize: 11,
    fontWeight: AppFonts.bold,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );

  static const TextStyle primary11Medium = TextStyle(
    fontSize: 11,
    fontWeight: AppFonts.medium,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );

  // ---------------------------------------------------------------------------
  // Secondary Text Styles (AppColors.textSecondary)
  // ---------------------------------------------------------------------------

  static const TextStyle secondary16Regular = TextStyle(
    fontSize: 16,
    fontWeight: AppFonts.regular,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static const TextStyle secondary14Medium = TextStyle(
    fontSize: 14,
    fontWeight: AppFonts.medium,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  static const TextStyle secondary14Regular = TextStyle(
    fontSize: 14,
    fontWeight: AppFonts.regular,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static const TextStyle secondary13Medium = TextStyle(
    fontSize: 13,
    fontWeight: AppFonts.medium,
    color: AppColors.textSecondary,
  );

  static const TextStyle secondary13Regular = TextStyle(
    fontSize: 13,
    fontWeight: AppFonts.regular,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  static const TextStyle secondary12Medium = TextStyle(
    fontSize: 12,
    fontWeight: AppFonts.medium,
    color: AppColors.textSecondary,
  );

  static const TextStyle secondary12Regular = TextStyle(
    fontSize: 12,
    fontWeight: AppFonts.regular,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  static const TextStyle secondary11Medium = TextStyle(
    fontSize: 11,
    fontWeight: AppFonts.medium,
    letterSpacing: 0.3,
    color: AppColors.textSecondary,
  );

  static const TextStyle secondary11Regular = TextStyle(
    fontSize: 11,
    fontWeight: AppFonts.regular,
    color: AppColors.textSecondary,
  );

  // ---------------------------------------------------------------------------
  // Hint-Only Muted Text Styles (AppColors.textMuted — strictly for hint texts)
  // ---------------------------------------------------------------------------

  static const TextStyle muted14Regular = TextStyle(
    fontSize: 14,
    fontWeight: AppFonts.regular,
    color: AppColors.textMuted,
  );

  static const TextStyle muted12Regular = TextStyle(
    fontSize: 12,
    fontWeight: AppFonts.regular,
    height: 1.4,
    color: AppColors.textMuted,
  );

  static const TextStyle muted11Regular = TextStyle(
    fontSize: 11,
    fontWeight: AppFonts.regular,
    color: AppColors.textMuted,
  );

  // ---------------------------------------------------------------------------
  // White / Brand / Semantic Text Styles
  // ---------------------------------------------------------------------------



  static const TextStyle white14Medium = TextStyle(
    fontSize: 14,
    fontWeight: AppFonts.medium,
    height: 1.4,
    color: AppColors.white,
  );
  static const TextStyle white12Regular = TextStyle(
    fontSize: 12,
    fontWeight: AppFonts.regular,
    height: 1.4,
    color: AppColors.white,
  );

  static const TextStyle yellow13Bold = TextStyle(
    fontSize: 13,
    fontWeight: AppFonts.bold,
    color: AppColors.primaryYellowText,
  );

  static const TextStyle error13Bold = TextStyle(
    fontSize: 13,
    fontWeight: AppFonts.bold,
    color: AppColors.error,
  );

  // ---------------------------------------------------------------------------
  // Material Theme Mapping
  // ---------------------------------------------------------------------------

  static TextTheme get textTheme => const TextTheme(
        displayLarge: primary32Bold,
        headlineLarge: primary28Bold,
        headlineMedium: primary20Bold,
        titleLarge: primary16Bold,
        titleMedium: primary15Medium,
        bodyLarge: primary15Regular,
        bodyMedium: secondary14Regular,
        bodySmall: secondary12Regular,
        labelLarge: primary15Bold,
        labelMedium: primary13Medium,
        labelSmall: secondary11Medium,
      ).apply(fontFamily: AppFonts.family);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        fontFamily: AppFonts.family,
        scaffoldBackgroundColor: AppColors.white,
        canvasColor: AppColors.white,
        splashFactory: InkSparkle.splashFactory,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primaryYellow,
          onPrimary: AppColors.textPrimary,
          secondary: AppColors.primaryYellowText,
          onSecondary: AppColors.white,
          surface: AppColors.white,
          onSurface: AppColors.textPrimary,
          error: AppColors.error,
          onError: AppColors.white,
        ),
        textTheme: textTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primaryYellow,
          surfaceTintColor: AppColors.transparent,
          foregroundColor: AppColors.textPrimary,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          actionsIconTheme: const IconThemeData(color: AppColors.textPrimary),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: primary16Bold.copyWith(fontFamily: AppFonts.family),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.white,
          surfaceTintColor: AppColors.transparent,
          modalBackgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSizes.size24),
            ),
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: AppColors.white,
          surfaceTintColor: AppColors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.borderRadius),
          ),
        ),
        popupMenuTheme: const PopupMenuThemeData(
          color: AppColors.white,
          surfaceTintColor: AppColors.transparent,
        ),
        dividerTheme: const DividerThemeData(
          color: AppColors.border,
          thickness: 1,
        ),
      );
}
