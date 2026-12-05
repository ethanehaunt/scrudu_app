import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../exam/services/export_service.dart';

class StudentResultDetailScreen extends ConsumerWidget {
  final String attemptId;
  const StudentResultDetailScreen({super.key, required this.attemptId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final exams = ref.watch(examsListProvider);
    final allAttempts = ref.watch(studentAttemptsListProvider);

    final attempt = allAttempts.where((a) => a.id == attemptId).firstOrNull;
    if (attempt == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Result not found',
            style: AppTextStyles.bodyLarge(isDark: isDark))),
      );
    }

    final exam = exams.where((e) => e.id == attempt.examId).firstOrNull;
    final passed = attempt.percentage >= (exam?.passThreshold ?? 70);

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final resultColor = passed ? AppColors.successLight : AppColors.errorLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text('Student Result',
            style: AppTextStyles.h4(isDark: isDark)),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          // ── Score hero ───────────────────────────────────────────────
          Center(
            child: Column(
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: resultColor.withValues(alpha: 0.1),
                    border: Border.all(
                        color: resultColor.withValues(alpha: 0.4), width: 2.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${attempt.percentage.toStringAsFixed(0)}%',
                        style: AppTextStyles.h1(isDark: isDark)
                            .copyWith(color: resultColor, fontSize: 30),
                      ),
                      Text('${attempt.score}/${attempt.totalMarks}',
                          style: AppTextStyles.bodySmall(isDark: isDark)
                              .copyWith(color: resultColor)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: resultColor.withValues(alpha: 0.1),
                    borderRadius: AppRadius.fullRadius,
                    border: Border.all(
                        color: resultColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    passed ? 'Passed' : 'Not Passed',
                    style: AppTextStyles.labelMedium(isDark: isDark).copyWith(
                        color: resultColor, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (exam != null)
                  Text(exam.title,
                      style: AppTextStyles.labelSmall(isDark: isDark)
                          .copyWith(color: textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),

          // ── Stats ────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: AppRadius.lgRadius,
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                _Col(
                  value: '${attempt.answers.where((a) => a.isCorrect).length}',
                  label: 'Correct',
                  color: AppColors.successLight,
                  isDark: isDark,
                ),
                _VDiv(color: borderColor),
                _Col(
                  value: '${attempt.answers.where((a) => !a.isCorrect).length}',
                  label: 'Wrong',
                  color: AppColors.errorLight,
                  isDark: isDark,
                ),
                _VDiv(color: borderColor),
                _Col(
                  value: exam != null ? '${exam.durationMinutes}m' : '--',
                  label: 'Duration',
                  isDark: isDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),

          // ── Answer breakdown ─────────────────────────────────────────
          Text('Answer Breakdown', style: AppTextStyles.h4(isDark: isDark)),
          const SizedBox(height: AppSpacing.md),

          ...(exam?.questions ?? []).asMap().entries.map((entry) {
            final i = entry.key;
            final q = entry.value;
            final answer =
                attempt.answers.where((a) => a.questionId == q.id).firstOrNull;
            final isCorrect = answer?.isCorrect ?? false;

            return Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: AppRadius.smRadius,
                border: Border.all(
                  color: isCorrect
                      ? AppColors.successLight.withValues(alpha: 0.35)
                      : AppColors.errorLight.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isCorrect
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: isCorrect
                        ? AppColors.successLight
                        : AppColors.errorLight,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Q${i + 1}. ${q.text}',
                      style: AppTextStyles.bodySmall(isDark: isDark),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    isCorrect ? '+${q.marks}' : '0',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isCorrect
                          ? AppColors.successLight
                          : AppColors.errorLight,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: AppSpacing.xl),

          // ── Download Marksheet ───────────────────────────────────────
          if (exam != null)
            SizedBox(
              height: AppSpacing.buttonHeightLarge,
              child: OutlinedButton.icon(
                onPressed: () => ExportService.exportMarksheet(attempt, exam),
                icon: Icon(Icons.download_outlined, size: 18, color: primaryColor),
                label: Text('Download Marksheet',
                    style: AppTextStyles.button().copyWith(color: primaryColor)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: surfaceColor,
                  side: BorderSide(color: primaryColor.withValues(alpha: 0.4)),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),

          // ── Back button ──────────────────────────────────────────────
          SizedBox(
            height: AppSpacing.buttonHeightLarge,
            child: ElevatedButton(
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.examResultsListPath(attempt.examId)),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: AppColors.textInverseLight,
                shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonRadius),
              ),
              child: Text('Back to Results', style: AppTextStyles.button()),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _Col extends StatelessWidget {
  final String value;
  final String label;
  final Color? color;
  final bool isDark;

  const _Col(
      {required this.value, required this.label, required this.isDark, this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value,
                style: AppTextStyles.h4(isDark: isDark).copyWith(color: color)),
            Text(label,
                style: AppTextStyles.labelSmall(isDark: isDark),
                textAlign: TextAlign.center),
          ],
        ),
      );
}

class _VDiv extends StatelessWidget {
  final Color color;
  const _VDiv({required this.color});

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 40, color: color);
}
