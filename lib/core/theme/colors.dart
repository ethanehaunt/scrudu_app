import 'package:flutter/material.dart';

/// Single source of truth for all colors in the app
/// Change colors here → entire app updates
class AppColors {
  // Light Mode Colors
  static const Color primaryLight = Color(0xFF2563EB);
  static const Color primaryLightVariant = Color(0xFF3B82F6);
  static const Color primaryLightDark = Color(0xFF1E40AF);

  static const Color secondaryLight = Color(0xFFF59E0B);
  static const Color secondaryLightVariant = Color(0xFFFBBF24);
  static const Color secondaryLightDark = Color(0xFFD97706);

  // Dark Mode Colors
  static const Color primaryDark = Color(0xFF3B82F6);
  static const Color primaryDarkVariant = Color(0xFF60A5FA);
  static const Color primaryDarkDarker = Color(0xFF1E40AF);

  static const Color secondaryDark = Color(0xFFFBBF24);
  static const Color secondaryDarkVariant = Color(0xFFFCD34D);
  static const Color secondaryDarkDarker = Color(0xFFD97706);

  // Semantic Colors - Light Mode
  static const Color errorLight = Color(0xFFDC2626);
  static const Color successLight = Color(0xFF16A34A);
  static const Color warningLight = Color(0xFFF97316);
  static const Color infoLight = Color(0xFF0EA5E9);

  // Semantic Colors - Dark Mode
  static const Color errorDark = Color(0xFFEF4444);
  static const Color successDark = Color(0xFF22C55E);
  static const Color warningDark = Color(0xFFFB923C);
  static const Color infoDark = Color(0xFF06B6D4);

  // Text Colors - Light Mode
  static const Color textPrimaryLight = Color(0xFF1F2937);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textTertiaryLight = Color(0xFF9CA3AF);
  static const Color textInverseLight = Color(0xFFFFFFFF);

  // Text Colors - Dark Mode
  static const Color textPrimaryDark = Color(0xFFF9FAFB);
  static const Color textSecondaryDark = Color(0xFFD1D5DB);
  static const Color textTertiaryDark = Color(0xFF9CA3AF);
  static const Color textInverseDark = Color(0xFF111827);

  // Background Colors - Light Mode
  static const Color backgroundLight = Color(0xFFF0F2F5);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceVariantLight = Color(0xFFF9FAFB);
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color dividerLight = Color(0xFFF3F4F6);

  // Background Colors - Dark Mode
  static const Color backgroundDark = Color(0xFF1F2937);
  static const Color surfaceDark = Color(0xFF111827);
  static const Color surfaceVariantDark = Color(0xFF1F2937);
  static const Color borderDark = Color(0xFF374151);
  static const Color dividerDark = Color(0xFF2D3748);

  // Status Badge Colors - Light Mode
  static const Color draftLight = Color(0xFFFEF3C7);
  static const Color draftTextLight = Color(0xFF92400E);
  static const Color publishedLight = Color(0xFFDCFCE7);
  static const Color publishedTextLight = Color(0xFF065F46);
  static const Color closedLight = Color(0xFFF3F4F6);
  static const Color closedTextLight = Color(0xFF4B5563);

  // Status Badge Colors - Dark Mode
  static const Color draftDark = Color(0xFF78350F);
  static const Color draftTextDark = Color(0xFFFEF3C7);
  static const Color publishedDark = Color(0xFF065F46);
  static const Color publishedTextDark = Color(0xFFDCFCE7);
  static const Color closedDark = Color(0xFF374151);
  static const Color closedTextDark = Color(0xFFD1D5DB);

  // Accent / Categorical Colors — Light
  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentGreen = Color(0xFF059669);
  static const Color accentAmber = Color(0xFFD97706);
  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentIndigo = Color(0xFF6366F1);
  static const Color bookmark = Color(0xFFFBBF24);

  // Accent / Categorical Colors — Dark
  static const Color accentPurpleDark = Color(0xFF8B5CF6);
  static const Color accentGreenDark = Color(0xFF10B981);
  static const Color accentAmberDark = Color(0xFFF59E0B);
  static const Color accentPinkDark = Color(0xFFF472B6);
  static const Color accentIndigoDark = Color(0xFF818CF8);
  static const Color bookmarkDark = Color(0xFFFCD34D);

  // Status Badge — Active/Live (published exams)
  static const Color activeBgLight = Color(0xFFDBEAFE);
  static const Color activeTextLight = Color(0xFF1D4ED8);
  static const Color activeBgDark = Color(0xFF1E3A5F);
  static const Color activeTextDark = Color(0xFF93C5FD);

  // Overlay Colors
  static const Color overlay10 = Color(0x1A000000);
  static const Color overlay20 = Color(0x33000000);
  static const Color overlay40 = Color(0x66000000);
  static const Color overlay60 = Color(0x99000000);

  /// Get color based on theme
  static Color getPrimary(bool isDark) => isDark ? primaryDark : primaryLight;
  static Color getSecondary(bool isDark) => isDark ? secondaryDark : secondaryLight;
  static Color getError(bool isDark) => isDark ? errorDark : errorLight;
  static Color getSuccess(bool isDark) => isDark ? successDark : successLight;
  static Color getWarning(bool isDark) => isDark ? warningDark : warningLight;
  static Color getInfo(bool isDark) => isDark ? infoDark : infoLight;

  static Color getTextPrimary(bool isDark) => isDark ? textPrimaryDark : textPrimaryLight;
  static Color getTextSecondary(bool isDark) => isDark ? textSecondaryDark : textSecondaryLight;
  static Color getTextTertiary(bool isDark) => isDark ? textTertiaryDark : textTertiaryLight;

  static Color getBackground(bool isDark) => isDark ? backgroundDark : backgroundLight;
  static Color getSurface(bool isDark) => isDark ? surfaceDark : surfaceLight;
  static Color getBorder(bool isDark) => isDark ? borderDark : borderLight;
  static Color getDivider(bool isDark) => isDark ? dividerDark : dividerLight;
}
