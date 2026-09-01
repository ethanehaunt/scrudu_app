import 'package:flutter/material.dart';
import 'colors.dart';

/// Single source of truth for all text styles in the app
/// Change font sizes here → entire app updates
class AppTextStyles {
  // Headline Styles
  static TextStyle h1({bool isDark = false}) => TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.getTextPrimary(isDark),
    height: 1.2,
  );

  static TextStyle h2({bool isDark = false}) => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.getTextPrimary(isDark),
    height: 1.3,
  );

  static TextStyle h3({bool isDark = false}) => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.getTextPrimary(isDark),
    height: 1.3,
  );

  static TextStyle h4({bool isDark = false}) => TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.getTextPrimary(isDark),
    height: 1.4,
  );

  static TextStyle h5({bool isDark = false}) => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.getTextPrimary(isDark),
    height: 1.4,
  );

  // Body Text Styles
  static TextStyle bodyLarge({bool isDark = false}) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.getTextPrimary(isDark),
    height: 1.5,
  );

  static TextStyle bodyMedium({bool isDark = false}) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.getTextSecondary(isDark),
    height: 1.5,
  );

  static TextStyle bodySmall({bool isDark = false}) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: AppColors.getTextTertiary(isDark),
    height: 1.5,
  );

  // Label Styles
  static TextStyle labelLarge({bool isDark = false}) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.getTextPrimary(isDark),
    height: 1.4,
  );

  static TextStyle labelMedium({bool isDark = false}) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.getTextSecondary(isDark),
    height: 1.4,
  );

  static TextStyle labelSmall({bool isDark = false}) => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.getTextTertiary(isDark),
    height: 1.4,
  );

  // Button Styles
  static TextStyle button({bool isDark = false}) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.4,
  );

  static TextStyle buttonSmall({bool isDark = false}) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.4,
  );

  // Caption Styles
  static TextStyle caption({bool isDark = false}) => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.normal,
    color: AppColors.getTextTertiary(isDark),
    height: 1.4,
  );

  // Overline Style
  static TextStyle overline({bool isDark = false}) => TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: AppColors.getTextSecondary(isDark),
    height: 1.6,
    letterSpacing: 1.5,
  );
}
