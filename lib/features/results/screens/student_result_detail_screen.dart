import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../exam/services/export_service.dart';

class StudentResultDetailScreen extends ConsumerWidget {
  final String attemptId;
  const StudentResultDetailScreen({super.key, required this.attemptId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(examsListProvider);
    final allAttempts = ref.watch(studentAttemptsListProvider);

    final attempt = allAttempts.where((a) => a.id == attemptId).firstOrNull;
    if (attempt == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Result not found',
            style: context.ts.bodyLarge)),
      );
    }

    final exam = exams.where((e) => e.id == attempt.examId).firstOrNull;
    final passed = attempt.percentage >= (exam?.passThreshold ?? 70);

final resultColor = passed ? context.colors.success : context.colors.error;

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        title: Text('Student Result',
            style: context.ts.h4),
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
                        style: context.ts.h1
                            .copyWith(color: resultColor, fontSize: 30),
                      ),
                      Text('${attempt.score}/${attempt.totalMarks}',
                          style: context.ts.bodySmall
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
                    style: context.ts.labelMedium.copyWith(
                        color: resultColor, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (exam != null)
                  Text(exam.title,
                      style: context.ts.labelSmall
                          .copyWith(color: context.colors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),

          // ── Stats ────────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: AppRadius.lgRadius,
              border: Border.all(color: context.colors.border),
            ),
            child: Row(
              children: [
                _Col(
                  value: '${attempt.answers.where((a) => a.isCorrect).length}',
                  label: 'Correct',
                  color: context.colors.success,
                ),
                _VDiv(color: context.colors.border),
                _Col(
                  value: '${attempt.answers.where((a) => !a.isCorrect).length}',
                  label: 'Wrong',
                  color: context.colors.error,
                ),
                _VDiv(color: context.colors.border),
                _Col(
                  value: exam != null ? '${exam.durationMinutes}m' : '--',
                  label: 'Duration',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),

          // ── Answer breakdown ─────────────────────────────────────────
          Text('Answer Breakdown', style: context.ts.h4),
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
                color: context.colors.surface,
                borderRadius: AppRadius.smRadius,
                border: Border.all(
                  color: isCorrect
                      ? context.colors.success.withValues(alpha: 0.35)
                      : context.colors.error.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isCorrect
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    color: isCorrect
                        ? context.colors.success
                        : context.colors.error,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Q${i + 1}. ${q.text}',
                      style: context.ts.bodySmall,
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
                          ? context.colors.success
                          : context.colors.error,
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
                icon: Icon(Icons.download_outlined, size: 18, color: context.colors.primary),
                label: Text('Download Marksheet',
                    style: context.ts.button.copyWith(color: context.colors.primary)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.colors.surface,
                  side: BorderSide(color: context.colors.primary.withValues(alpha: 0.4)),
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
                backgroundColor: context.colors.primary,
                foregroundColor: context.colors.textInverse,
                shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonRadius),
              ),
              child: Text('Back to Results', style: context.ts.button),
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

  const _Col(
      {required this.value, required this.label, this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value,
                style: context.ts.h4.copyWith(color: color)),
            Text(label,
                style: context.ts.labelSmall,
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
