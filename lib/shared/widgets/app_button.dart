import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/extensions/context_extensions.dart';

enum AppButtonVariant { primary, secondary, outlined, text }
enum AppButtonSize { small, medium, large }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.fullWidth = false,
  });

  double get _height => switch (size) {
        AppButtonSize.small => AppSpacing.buttonHeightSmall,
        AppButtonSize.medium => AppSpacing.buttonHeightMedium,
        AppButtonSize.large => AppSpacing.buttonHeightLarge,
      };

  EdgeInsets get _padding => switch (size) {
        AppButtonSize.small => const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        AppButtonSize.medium => const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        AppButtonSize.large => const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
      };

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final isDisabled = onPressed == null || isLoading;

    Widget child = isLoading
        ? SizedBox(
            width: AppSpacing.iconSmall,
            height: AppSpacing.iconSmall,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: variant == AppButtonVariant.primary
                  ? AppColors.textInverseLight
                  : (isDark ? AppColors.primaryDark : AppColors.primaryLight),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: AppSpacing.iconSmall),
                const SizedBox(width: AppSpacing.xs),
              ],
              Text(label),
              if (trailingIcon != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(trailingIcon, size: AppSpacing.iconSmall),
              ],
            ],
          );

    if (fullWidth) {
      child = Center(child: child);
    }

    final button = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
          onPressed: isDisabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
            foregroundColor: AppColors.textInverseLight,
            minimumSize: Size(fullWidth ? double.infinity : 0, _height),
            padding: _padding,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
            animationDuration: AppDurations.buttonPress,
          ),
          child: child,
        ),
      AppButtonVariant.secondary => ElevatedButton(
          onPressed: isDisabled ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? AppColors.secondaryDark : AppColors.secondaryLight,
            foregroundColor: AppColors.textInverseLight,
            minimumSize: Size(fullWidth ? double.infinity : 0, _height),
            padding: _padding,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
            animationDuration: AppDurations.buttonPress,
          ),
          child: child,
        ),
      AppButtonVariant.outlined => OutlinedButton(
          onPressed: isDisabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
            side: BorderSide(color: isDark ? AppColors.primaryDark : AppColors.primaryLight),
            minimumSize: Size(fullWidth ? double.infinity : 0, _height),
            padding: _padding,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          ),
          child: child,
        ),
      AppButtonVariant.text => TextButton(
          onPressed: isDisabled ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
            minimumSize: Size(fullWidth ? double.infinity : 0, _height),
            padding: _padding,
            shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          ),
          child: child,
        ),
    };

    return button;
  }
}
