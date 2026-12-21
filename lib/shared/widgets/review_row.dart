import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class ReviewRow extends StatelessWidget {
  final String label;
  final String value;
  const ReviewRow({required this.label, required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: context.ts.labelSmall
                    .copyWith(color: context.colors.textSecondary)),
          ),
          Expanded(
            child: Text(value,
                style: context.ts.bodySmall
                    .copyWith(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
