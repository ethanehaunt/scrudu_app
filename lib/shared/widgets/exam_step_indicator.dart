import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class ExamStepIndicator extends StatelessWidget {
  final int current;
  final int total;

  const ExamStepIndicator({
    super.key,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: SizedBox(
        width: 144,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$current / $total Completed',
              style: context.ts.labelSmall
                  .copyWith(color: context.colors.textSecondary),
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: current / total,
                backgroundColor: context.colors.border,
                valueColor:
                    AlwaysStoppedAnimation<Color>(context.colors.primary),
                minHeight: 4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
