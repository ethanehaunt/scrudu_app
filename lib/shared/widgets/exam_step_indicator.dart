import 'package:flutter/material.dart';
import '../../core/theme/theme.dart';

class ExamStepIndicator extends StatelessWidget {
  final int current;
  final int total;
  final bool isDark;
  final Color primaryColor;

  const ExamStepIndicator({
    super.key,
    required this.current,
    required this.total,
    required this.isDark,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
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
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: current / total,
              backgroundColor: border,
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              minHeight: 4,
            ),
          ),
        ],
      ),
      ),
    );
  }
}
