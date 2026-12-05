import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';

class ExamResultPendingScreen extends ConsumerWidget {
  final String examId;
  const ExamResultPendingScreen({super.key, required this.examId});

  String _fmt(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}  '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final exams = ref.watch(examsListProvider);
    final exam = exams.where((e) => e.id == examId).firstOrNull;

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.hourglass_top_outlined,
                      size: 52, color: primaryColor),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                'Submission Received!',
                style: AppTextStyles.h2(isDark: isDark),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                exam?.title ?? 'Exam',
                style: AppTextStyles.bodyMedium(isDark: isDark)
                    .copyWith(color: textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxxl),

              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  children: [
                    Icon(Icons.lock_clock_outlined,
                        size: 32, color: textSecondary),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Results are not yet available',
                      style: AppTextStyles.bodyLarge(isDark: isDark)
                          .copyWith(fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (exam?.resultReleasedAt != null) ...[
                      Text(
                        'Your teacher will release results on:',
                        style: AppTextStyles.bodySmall(isDark: isDark)
                            .copyWith(color: textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _fmt(exam!.resultReleasedAt!),
                        style: AppTextStyles.bodyMedium(isDark: isDark)
                            .copyWith(
                                color: primaryColor,
                                fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                    ] else
                      Text(
                        'Your teacher will release results manually.',
                        style: AppTextStyles.bodySmall(isDark: isDark)
                            .copyWith(color: textSecondary),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox(
                height: AppSpacing.buttonHeightLarge,
                child: ElevatedButton(
                  onPressed: () => context.go(AppRoutes.studentDashboard),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: AppColors.textInverseLight,
                    shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonRadius),
                  ),
                  child: Text('Back to Dashboard',
                      style: AppTextStyles.button()),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
