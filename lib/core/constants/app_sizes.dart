import 'package:flutter/material.dart';

/// Centralized spacing, radii, dimensions, and structural [SizedBox] constants.
/// Prefer [AppSizes.heightSpace*] / [AppSizes.widthSpace*] for compile-time `const`
/// spacers, and [SpacingExtension] (`14.hGap`, `18.wGap`) for custom dynamic values.
class AppSizes {
  AppSizes._();

  // Base Spacing Scale (sorted ascending)
  static const double size2 = 2.0;
  static const double size4 = 4.0;
  static const double size6 = 6.0;
  static const double size8 = 8.0;
  static const double size10 = 10.0;
  static const double size12 = 12.0;
  static const double size14 = 14.0;
  static const double size16 = 16.0;
  static const double size18 = 18.0;
  static const double size20 = 20.0;
  static const double size24 = 24.0;
  static const double size28 = 28.0;
  static const double size30 = 30.0;
  static const double size32 = 32.0;

  // Component Specific Dimensions & Radii
  static const double borderRadiusSm = 8.0;
  static const double borderRadiusMd = 12.0;
  static const double borderRadius = 16.0;
  static const double borderRadiusPill = 30.0;
  static const double borderWidth = 1.0;
  static const double borderWidthFocused = 1.5;
  static const double buttonHeight = 50.0;
  static const double buttonHeightLg = 54.0;
  static const double buttonHeightSm = 42.0;

  // Empty Box
  static const SizedBox shrink = SizedBox.shrink();

  // Horizontal Structural Spacers (const)
  static const SizedBox widthSpace4 = SizedBox(width: size4);
  static const SizedBox widthSpace6 = SizedBox(width: size6);
  static const SizedBox widthSpace8 = SizedBox(width: size8);
  static const SizedBox widthSpace10 = SizedBox(width: size10);
  static const SizedBox widthSpace12 = SizedBox(width: size12);
  static const SizedBox widthSpace14 = SizedBox(width: size14);
  static const SizedBox widthSpace16 = SizedBox(width: size16);
  static const SizedBox widthSpace18 = SizedBox(width: size18);
  static const SizedBox widthSpace20 = SizedBox(width: size20);
  static const SizedBox widthSpace24 = SizedBox(width: size24);

  // Vertical Structural Spacers (const)
  static const SizedBox heightSpace2 = SizedBox(height: size2);
  static const SizedBox heightSpace4 = SizedBox(height: size4);
  static const SizedBox heightSpace6 = SizedBox(height: size6);
  static const SizedBox heightSpace8 = SizedBox(height: size8);
  static const SizedBox heightSpace10 = SizedBox(height: size10);
  static const SizedBox heightSpace12 = SizedBox(height: size12);
  static const SizedBox heightSpace14 = SizedBox(height: size14);
  static const SizedBox heightSpace16 = SizedBox(height: size16);
  static const SizedBox heightSpace18 = SizedBox(height: size18);
  static const SizedBox heightSpace20 = SizedBox(height: size20);
  static const SizedBox heightSpace24 = SizedBox(height: size24);
  static const SizedBox heightSpace28 = SizedBox(height: size28);
  static const SizedBox heightSpace30 = SizedBox(height: size30);
  static const SizedBox heightSpace32 = SizedBox(height: size32);
}

/// Centralized [EdgeInsets] factory helpers.
abstract final class AppPadding {
  static const EdgeInsets zero = EdgeInsets.zero;

  /// Uniform padding on all sides (defaults to 16.0)
  static EdgeInsets all([double value = AppSizes.size16]) {
    return EdgeInsets.all(value);
  }

  /// Symmetric vertical and horizontal padding
  static EdgeInsets symmetric({
    double vertical = 0.0,
    double horizontal = 0.0,
  }) {
    return EdgeInsets.symmetric(vertical: vertical, horizontal: horizontal);
  }

  /// Explicit LTRB padding helper
  static EdgeInsets ltrb(double l, double t, double r, double b) {
    return EdgeInsets.fromLTRB(l, t, r, b);
  }

  /// Bottom inset helper (keyboard / dynamic safe-area bottom padding)
  static EdgeInsets bottomInset(
    double bottomInset, {
    double h = 26.0,
    double top = AppSizes.size24,
    double extraBottom = AppSizes.size24,
  }) {
    return EdgeInsets.fromLTRB(h, top, h, bottomInset + extraBottom);
  }

  /// Single-side padding (top, bottom, left, right)
  static EdgeInsets only({
    double top = 0.0,
    double bottom = 0.0,
    double left = 0.0,
    double right = 0.0,
  }) {
    return EdgeInsets.only(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
    );
  }
}

/// Dynamic numeric spacing shorthand (`14.hGap`, `18.wGap`)
extension SpacingExtension on num {
  /// Creates a horizontal gap: `18.wGap`
  SizedBox get wGap =>
      this <= 0 ? AppSizes.shrink : SizedBox(width: toDouble());

  /// Creates a vertical gap: `14.hGap`
  SizedBox get hGap =>
      this <= 0 ? AppSizes.shrink : SizedBox(height: toDouble());
}
