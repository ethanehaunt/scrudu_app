import 'package:flutter/material.dart';
import 'colors.dart';
import 'text_styles.dart';
import 'shadows.dart';

// ─────────────────────────────────────────────────────────────────────────────
// AppColorTokens
//
// Every color token the app uses, resolved for the current theme.
// Change a value in colors.dart → it flows here → everywhere in the app.
//
// Usage:  context.colors.primary
//         context.colors.surface
//         context.colors.textSecondary
//         context.colors.error
//         context.colors.statusDraftBg
//         ... and so on for every token below.
// ─────────────────────────────────────────────────────────────────────────────
class AppColorTokens {
  final bool _isDark;

  const AppColorTokens._(this._isDark);

  // ── Brand ──────────────────────────────────────────────────────────────────
  Color get primary        => _isDark ? AppColors.primaryDark        : AppColors.primaryLight;
  Color get primaryVariant => _isDark ? AppColors.primaryDarkVariant : AppColors.primaryLightVariant;
  Color get primaryDeep    => _isDark ? AppColors.primaryDarkDarker  : AppColors.primaryLightDark;

  Color get secondary        => _isDark ? AppColors.secondaryDark        : AppColors.secondaryLight;
  Color get secondaryVariant => _isDark ? AppColors.secondaryDarkVariant : AppColors.secondaryLightVariant;
  Color get secondaryDeep    => _isDark ? AppColors.secondaryDarkDarker  : AppColors.secondaryLightDark;

  // ── Semantic ───────────────────────────────────────────────────────────────
  Color get error   => _isDark ? AppColors.errorDark   : AppColors.errorLight;
  Color get success => _isDark ? AppColors.successDark : AppColors.successLight;
  Color get warning => _isDark ? AppColors.warningDark : AppColors.warningLight;
  Color get info    => _isDark ? AppColors.infoDark    : AppColors.infoLight;

  // ── Text ───────────────────────────────────────────────────────────────────
  Color get textPrimary   => _isDark ? AppColors.textPrimaryDark   : AppColors.textPrimaryLight;
  Color get textSecondary => _isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
  Color get textTertiary  => _isDark ? AppColors.textTertiaryDark  : AppColors.textTertiaryLight;
  Color get textInverse   => _isDark ? AppColors.textInverseDark   : AppColors.textInverseLight;

  // ── Surface / Background ───────────────────────────────────────────────────
  Color get background      => _isDark ? AppColors.backgroundDark      : AppColors.backgroundLight;
  Color get surface         => _isDark ? AppColors.surfaceDark         : AppColors.surfaceLight;
  Color get surfaceVariant  => _isDark ? AppColors.surfaceVariantDark  : AppColors.surfaceVariantLight;
  Color get border          => _isDark ? AppColors.borderDark          : AppColors.borderLight;
  Color get divider         => _isDark ? AppColors.dividerDark         : AppColors.dividerLight;

  // ── Status badge backgrounds + text ───────────────────────────────────────
  Color get statusDraftBg        => _isDark ? AppColors.draftDark          : AppColors.draftLight;
  Color get statusDraftText      => _isDark ? AppColors.draftTextDark      : AppColors.draftTextLight;
  Color get statusPublishedBg    => _isDark ? AppColors.publishedDark      : AppColors.publishedLight;
  Color get statusPublishedText  => _isDark ? AppColors.publishedTextDark  : AppColors.publishedTextLight;
  Color get statusClosedBg       => _isDark ? AppColors.closedDark         : AppColors.closedLight;
  Color get statusClosedText     => _isDark ? AppColors.closedTextDark     : AppColors.closedTextLight;

  // ── Accent / Categorical ────────────────────────────────────────────────────
  Color get accentPurple => _isDark ? AppColors.accentPurpleDark : AppColors.accentPurple;
  Color get accentGreen  => _isDark ? AppColors.accentGreenDark  : AppColors.accentGreen;
  Color get accentAmber  => _isDark ? AppColors.accentAmberDark  : AppColors.accentAmber;
  Color get accentPink   => _isDark ? AppColors.accentPinkDark   : AppColors.accentPink;
  Color get accentIndigo => _isDark ? AppColors.accentIndigoDark : AppColors.accentIndigo;
  Color get bookmark     => _isDark ? AppColors.bookmarkDark     : AppColors.bookmark;

  // ── Answer states ─────────────────────────────────────────────────────────
  Color get correct => success;
  Color get wrong   => error;

  // ── On-surface (text/icons on colored backgrounds) ────────────────────────
  Color get onPrimary => Colors.white;
  Color get onError   => Colors.white;
  Color get onSuccess => Colors.white;

  // ── Active/Live badge ─────────────────────────────────────────────────────
  Color get activeBg   => _isDark ? AppColors.activeBgDark   : AppColors.activeBgLight;
  Color get activeText => _isDark ? AppColors.activeTextDark : AppColors.activeTextLight;

  // ── Confetti palette ──────────────────────────────────────────────────────
  List<Color> get confetti => [accentIndigo, success, secondary, accentPink, primary];

  // ── Utility ────────────────────────────────────────────────────────────────
  Color get overlay10 => AppColors.overlay10;
  Color get overlay20 => AppColors.overlay20;
  Color get overlay40 => AppColors.overlay40;
  Color get overlay60 => AppColors.overlay60;
}

// ─────────────────────────────────────────────────────────────────────────────
// AppTsTokens (Text Style Tokens)
//
// Every text style, resolved for the current theme.
// Change a size/weight/color in text_styles.dart → flows here → everywhere.
//
// Usage:  context.ts.h4
//         context.ts.bodyMedium
//         context.ts.labelSmall
//         context.ts.button
//         ... and so on for every token below.
// ─────────────────────────────────────────────────────────────────────────────
class AppTsTokens {
  final bool _isDark;

  const AppTsTokens._(this._isDark);

  // ── Headings ───────────────────────────────────────────────────────────────
  TextStyle get h1 => AppTextStyles.h1(isDark: _isDark);
  TextStyle get h2 => AppTextStyles.h2(isDark: _isDark);
  TextStyle get h3 => AppTextStyles.h3(isDark: _isDark);
  TextStyle get h4 => AppTextStyles.h4(isDark: _isDark);
  TextStyle get h5 => AppTextStyles.h5(isDark: _isDark);

  // ── Body ───────────────────────────────────────────────────────────────────
  TextStyle get bodyLarge  => AppTextStyles.bodyLarge(isDark: _isDark);
  TextStyle get bodyMedium => AppTextStyles.bodyMedium(isDark: _isDark);
  TextStyle get bodySmall  => AppTextStyles.bodySmall(isDark: _isDark);

  // ── Labels ─────────────────────────────────────────────────────────────────
  TextStyle get labelLarge  => AppTextStyles.labelLarge(isDark: _isDark);
  TextStyle get labelMedium => AppTextStyles.labelMedium(isDark: _isDark);
  TextStyle get labelSmall  => AppTextStyles.labelSmall(isDark: _isDark);

  // ── Interactive ────────────────────────────────────────────────────────────
  TextStyle get button      => AppTextStyles.button(isDark: _isDark);
  TextStyle get buttonSmall => AppTextStyles.buttonSmall(isDark: _isDark);

  // ── Misc ───────────────────────────────────────────────────────────────────
  TextStyle get caption  => AppTextStyles.caption(isDark: _isDark);
  TextStyle get overline => AppTextStyles.overline(isDark: _isDark);
}

// ─────────────────────────────────────────────────────────────────────────────
// AppShadowTokens
//
// Every shadow, resolved for the current theme (dark mode gets deeper shadows).
// Change shadow values in shadows.dart → flows here → everywhere.
//
// Usage:  context.shadows.card
//         context.shadows.modal
//         context.shadows.sm
// ─────────────────────────────────────────────────────────────────────────────
class AppShadowTokens {
  final bool _isDark;

  const AppShadowTokens._(this._isDark);

  List<BoxShadow> get none   => AppShadows.noShadow;
  List<BoxShadow> get sm     => _isDark ? AppShadows.shadowSmDark : AppShadows.shadowSm;
  List<BoxShadow> get md     => _isDark ? AppShadows.shadowMdDark : AppShadows.shadowMd;
  List<BoxShadow> get lg     => _isDark ? AppShadows.shadowLgDark : AppShadows.shadowLg;
  List<BoxShadow> get xl     => AppShadows.shadowXl;
  List<BoxShadow> get xxl    => AppShadows.shadowXxl;

  // ── Component aliases ──────────────────────────────────────────────────────
  List<BoxShadow> get card          => md;
  List<BoxShadow> get button        => sm;
  List<BoxShadow> get modal         => xl;
  List<BoxShadow> get bottomNav     => md;
  List<BoxShadow> get appBar        => sm;
  List<BoxShadow> get floatingButton => md;
}

// ─────────────────────────────────────────────────────────────────────────────
// BuildContext extension — the single import needed in every screen/widget
//
// After: import 'package:scrudu/core/theme/theme.dart';
//
//   context.colors.primary       → Color
//   context.colors.textSecondary → Color
//   context.ts.h4                → TextStyle
//   context.ts.bodyMedium        → TextStyle
//   context.shadows.card         → List<BoxShadow>
//   context.isDarkMode           → bool  (already on ContextExtensions)
// ─────────────────────────────────────────────────────────────────────────────
extension AppThemeTokens on BuildContext {
  bool get _dark => Theme.of(this).brightness == Brightness.dark;

  AppColorTokens  get colors  => AppColorTokens._(_dark);
  AppTsTokens     get ts      => AppTsTokens._(_dark);
  AppShadowTokens get shadows => AppShadowTokens._(_dark);
}
