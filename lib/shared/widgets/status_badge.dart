import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';
import '../../core/extensions/context_extensions.dart';

enum ExamStatus { draft, published, closed }

class StatusBadge extends StatelessWidget {
  final ExamStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    final (bg, text, label) = switch (status) {
      ExamStatus.draft => (
          isDark ? AppColors.draftDark : AppColors.draftLight,
          isDark ? AppColors.draftTextDark : AppColors.draftTextLight,
          'Draft',
        ),
      ExamStatus.published => (
          isDark ? const Color(0xFF1E3A5F) : const Color(0xFFDBEAFE),
          isDark ? const Color(0xFF93C5FD) : const Color(0xFF1D4ED8),
          '● Live',
        ),
      ExamStatus.closed => (
          isDark ? AppColors.closedDark : AppColors.closedLight,
          isDark ? AppColors.closedTextDark : AppColors.closedTextLight,
          'Closed',
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.fullRadius,
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSmall(isDark: isDark).copyWith(color: text),
      ),
    );
  }
}
