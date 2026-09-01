import 'package:flutter/material.dart';
import 'package:scrudu/l10n/app_localizations.dart';

extension ContextExtensions on BuildContext {
  /// Get localized strings using: context.l10n.buttonLogin
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  /// Screen size helpers
  double get screenHeight => MediaQuery.of(this).size.height;
  double get screenWidth => MediaQuery.of(this).size.width;

  /// Device type helpers
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1200;
  bool get isDesktop => screenWidth >= 1200;

  /// Dark mode helper
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Theme color helpers
  Color get primaryColor => Theme.of(this).primaryColor;
  Color get backgroundColor => Theme.of(this).scaffoldBackgroundColor;
  Color get errorColor => Theme.of(this).colorScheme.error;
  Color get surfaceColor => Theme.of(this).colorScheme.surface;
}
