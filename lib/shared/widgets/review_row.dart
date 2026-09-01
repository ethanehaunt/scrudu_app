import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class ReviewRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  const ReviewRow({required this.label, required this.value, required this.isDark, super.key});

  @override
  Widget build(BuildContext context) {
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: AppTextStyles.labelSmall(isDark: isDark)
                    .copyWith(color: textSecondary)),
          ),
          Expanded(
            child: Text(value,
                style: AppTextStyles.bodySmall(isDark: isDark)
                    .copyWith(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
