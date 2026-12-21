import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

enum ExamStatus { draft, published, closed }

class StatusBadge extends StatelessWidget {
  final ExamStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, text, label) = switch (status) {
      ExamStatus.draft => (
          context.colors.statusDraftBg,
          context.colors.statusDraftText,
          'Draft',
        ),
      ExamStatus.published => (
          context.colors.activeBg,
          context.colors.activeText,
          '● Live',
        ),
      ExamStatus.closed => (
          context.colors.statusClosedBg,
          context.colors.statusClosedText,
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
        style: context.ts.labelSmall.copyWith(color: text),
      ),
    );
  }
}
