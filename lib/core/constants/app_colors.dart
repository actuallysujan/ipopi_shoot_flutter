import 'package:flutter/material.dart';

/// Single source of truth for application colors.
/// Do not initialize raw Color(...) or Colors.* values inside screens/widgets.
class AppColors {
  AppColors._();

  // Core Brand Palette (Yellow & White)
  static const Color primaryYellow = Color(0xFFF0E208);
  static const Color primaryYellowBorder = Color(0xFFFACC15);
  static const Color primaryYellowText = Color(0xFFCA8A04);
  static const Color primaryYellowLight = Color(0xFFFEFCE8);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  // Centralized Surfaces & Borders (App background is strictly white)
  static const Color background = white;
  static const Color surface = white;
  static const Color fieldFill = Color(0xFFF8FAFC);
  static const Color surfaceSubtle = Color(0xFFF1F5F9);
  static const Color border = Color(0xFFE2E8F0);
  static const Color checkboxBorder = Color(0xFFCBD5E1);

  // Typography Colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEF2F2);

  // Role Accent Colors
  static const Color superAdminBadge = Color(0xFF7C3AED);
  static const Color superAdminBg = Color(0xFFF5F3FF);
  static const Color hrBadge = Color(0xFFDB2777);
  static const Color hrBg = Color(0xFFFDF2F8);
  static const Color teamLeaderBadge = Color(0xFF0284C7);
  static const Color teamLeaderBg = Color(0xFFF0F9FF);
  static const Color teamMemberBadge = Color(0xFF059669);
  static const Color teamMemberBg = Color(0xFFECFDF5);
}
