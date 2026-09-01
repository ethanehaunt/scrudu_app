import 'package:flutter/material.dart';

/// Single source of truth for all shadows and elevations in the app
/// Change shadows here → entire app updates
class AppShadows {
  // Elevation levels
  static const double elevation0 = 0;
  static const double elevation1 = 1;
  static const double elevation2 = 2;
  static const double elevation4 = 4;
  static const double elevation8 = 8;
  static const double elevation12 = 12;
  static const double elevation16 = 16;
  static const double elevation24 = 24;

  // Shadow definitions
  static List<BoxShadow> shadowSm = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.05),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> shadowMd = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.08),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> shadowLg = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.12),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> shadowXl = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.14),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> shadowXxl = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.16),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];

  // Component-specific shadows
  static List<BoxShadow> cardShadow = shadowMd;
  static List<BoxShadow> buttonShadow = shadowSm;
  static List<BoxShadow> modalShadow = shadowXl;
  static List<BoxShadow> floatingButtonShadow = shadowMd;
  static List<BoxShadow> appBarShadow = shadowSm;
  static List<BoxShadow> bottomNavShadow = shadowMd;

  // No shadow
  static List<BoxShadow> noShadow = [];

  // Dark mode shadows (slightly more prominent)
  static List<BoxShadow> shadowSmDark = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.10),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> shadowMdDark = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.15),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> shadowLgDark = [
    BoxShadow(
      color: Colors.black.withValues(alpha:0.20),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];
}
