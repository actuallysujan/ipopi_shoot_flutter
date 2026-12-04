import 'package:flutter/material.dart';

/// Single source of truth for application font configuration.
/// Keep font family names restricted to this file only.
class AppFonts {
  AppFonts._();

  static const String family = 'Product Sans';

  // Weights matching pubspec.yaml font asset definitions
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight bold = FontWeight.w700;
}
