import 'package:flutter/material.dart';
import 'colors.dart';
import 'text_styles.dart';
import 'spacing.dart';
import 'radius.dart';

/// Build light theme using all centralized constants
ThemeData buildLightTheme() {
  const isDark = false;

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: AppColors.primaryLight,
      secondary: AppColors.secondaryLight,
      error: AppColors.errorLight,
      surface: AppColors.surfaceLight,
    ),
    scaffoldBackgroundColor: AppColors.backgroundLight,

    // AppBar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primaryLight,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.h5(isDark: isDark).copyWith(
        color: Colors.white,
      ),
    ),

    // Button Themes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryLight,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        minimumSize: const Size(0, AppSpacing.buttonHeightMedium),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdRadius,
        ),
        textStyle: AppTextStyles.button(isDark: isDark),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryLight,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        textStyle: AppTextStyles.button(isDark: isDark).copyWith(
          color: AppColors.primaryLight,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryLight,
        side: const BorderSide(color: AppColors.primaryLight),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        minimumSize: const Size(0, AppSpacing.buttonHeightMedium),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdRadius,
        ),
        textStyle: AppTextStyles.button(isDark: isDark),
      ),
    ),

    // Card Theme
    cardTheme: CardThemeData(
      color: AppColors.surfaceLight,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdRadius,
        side: const BorderSide(
          color: AppColors.borderLight,
          width: 1,
        ),
      ),
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceVariantLight,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.borderLight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(
          color: AppColors.primaryLight,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.errorLight),
      ),
      labelStyle: AppTextStyles.labelMedium(isDark: isDark),
      hintStyle: AppTextStyles.bodyMedium(isDark: isDark).copyWith(
        color: AppColors.textTertiaryLight,
      ),
    ),

    // Text Theme
    textTheme: TextTheme(
      headlineLarge: AppTextStyles.h1(isDark: isDark),
      headlineMedium: AppTextStyles.h2(isDark: isDark),
      headlineSmall: AppTextStyles.h3(isDark: isDark),
      titleLarge: AppTextStyles.h4(isDark: isDark),
      titleMedium: AppTextStyles.h5(isDark: isDark),
      bodyLarge: AppTextStyles.bodyLarge(isDark: isDark),
      bodyMedium: AppTextStyles.bodyMedium(isDark: isDark),
      bodySmall: AppTextStyles.bodySmall(isDark: isDark),
      labelLarge: AppTextStyles.labelLarge(isDark: isDark),
      labelMedium: AppTextStyles.labelMedium(isDark: isDark),
      labelSmall: AppTextStyles.labelSmall(isDark: isDark),
    ),

    // Divider Theme
    dividerTheme: DividerThemeData(
      color: AppColors.dividerLight,
      thickness: AppSpacing.dividerThickness,
      space: AppSpacing.lg,
    ),

    // Checkbox Theme
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryLight;
          }
          return null;
        },
      ),
    ),

    // Radio Theme
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryLight;
          }
          return null;
        },
      ),
    ),
  );
}

/// Build dark theme using all centralized constants
ThemeData buildDarkTheme() {
  const isDark = true;

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: AppColors.primaryDark,
      secondary: AppColors.secondaryDark,
      error: AppColors.errorDark,
      surface: AppColors.surfaceDark,
    ),
    scaffoldBackgroundColor: AppColors.backgroundDark,

    // AppBar Theme
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primaryDark,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.h5(isDark: isDark).copyWith(
        color: Colors.white,
      ),
    ),

    // Button Themes
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        minimumSize: const Size(0, AppSpacing.buttonHeightMedium),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdRadius,
        ),
        textStyle: AppTextStyles.button(isDark: isDark),
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryDark,
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        textStyle: AppTextStyles.button(isDark: isDark).copyWith(
          color: AppColors.primaryDark,
        ),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryDark,
        side: const BorderSide(color: AppColors.primaryDark),
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        minimumSize: const Size(0, AppSpacing.buttonHeightMedium),
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdRadius,
        ),
        textStyle: AppTextStyles.button(isDark: isDark),
      ),
    ),

    // Card Theme
    cardTheme: CardThemeData(
      color: AppColors.surfaceDark,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdRadius,
        side: const BorderSide(
          color: AppColors.borderDark,
          width: 1,
        ),
      ),
    ),

    // Input Decoration Theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceVariantDark,
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.borderDark),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.borderDark),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(
          color: AppColors.primaryDark,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.smRadius,
        borderSide: const BorderSide(color: AppColors.errorDark),
      ),
      labelStyle: AppTextStyles.labelMedium(isDark: isDark),
      hintStyle: AppTextStyles.bodyMedium(isDark: isDark).copyWith(
        color: AppColors.textTertiaryDark,
      ),
    ),

    // Text Theme
    textTheme: TextTheme(
      headlineLarge: AppTextStyles.h1(isDark: isDark),
      headlineMedium: AppTextStyles.h2(isDark: isDark),
      headlineSmall: AppTextStyles.h3(isDark: isDark),
      titleLarge: AppTextStyles.h4(isDark: isDark),
      titleMedium: AppTextStyles.h5(isDark: isDark),
      bodyLarge: AppTextStyles.bodyLarge(isDark: isDark),
      bodyMedium: AppTextStyles.bodyMedium(isDark: isDark),
      bodySmall: AppTextStyles.bodySmall(isDark: isDark),
      labelLarge: AppTextStyles.labelLarge(isDark: isDark),
      labelMedium: AppTextStyles.labelMedium(isDark: isDark),
      labelSmall: AppTextStyles.labelSmall(isDark: isDark),
    ),

    // Divider Theme
    dividerTheme: DividerThemeData(
      color: AppColors.dividerDark,
      thickness: AppSpacing.dividerThickness,
      space: AppSpacing.lg,
    ),

    // Checkbox Theme
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryDark;
          }
          return null;
        },
      ),
    ),

    // Radio Theme
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (Set<WidgetState> states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primaryDark;
          }
          return null;
        },
      ),
    ),
  );
}
