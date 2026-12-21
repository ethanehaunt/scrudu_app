import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/models/exam_attempt_model.dart';
import '../../attempt/providers/exam_taking_provider.dart';

class ExamDetailScreen extends ConsumerWidget {
  final String examId;
  final String from;
  const ExamDetailScreen({super.key, required this.examId, this.from = 'exams'});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final exams = ref.watch(examsListProvider);
    final attempts = ref.watch(currentStudentAttemptsProvider);

    final exam = exams.where((e) => e.id == examId).firstOrNull;

    if (exam == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text('Exam not found', style: context.ts.bodyLarge),
        ),
      );
    }

    // Check if student already attempted
    final previousAttempt = attempts
        .where((a) => a.examId == examId && a.status == AttemptStatus.submitted)
        .firstOrNull;


    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Simple top bar ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm, AppSpacing.sm, AppSpacing.screenPadding, AppSpacing.sm),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.chevron_left,
                        size: 28,
                        color: context.colors.textPrimary),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else if (from == 'dashboard') {
                        context.go(AppRoutes.studentDashboard);
                      } else {
                        context.go(AppRoutes.studentExams);
                      }
                    },
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      exam.title,
                      style: context.ts.h3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  // ── Previous attempt banner ────────────────────────────
                  if (previousAttempt != null) ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: previousAttempt.percentage >= 70
                            ? context.colors.success.withValues(alpha: 0.1)
                            : context.colors.warning.withValues(alpha: 0.1),
                        borderRadius: AppRadius.mdRadius,
                        border: Border.all(
                          color: previousAttempt.percentage >= 70
                              ? context.colors.success.withValues(alpha: 0.4)
                              : context.colors.warning.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            previousAttempt.percentage >= 70
                                ? Icons.check_circle_outline
                                : Icons.info_outline,
                            color: previousAttempt.percentage >= 70
                                ? context.colors.success
                                : context.colors.warning,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Previous attempt',
                                  style: context.ts.labelMedium,
                                ),
                                Text(
                                  '${previousAttempt.score}/${previousAttempt.totalMarks} · ${previousAttempt.percentage.toStringAsFixed(0)}%',
                                  style: context.ts.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go(
                              AppRoutes.examResultPath(previousAttempt.id),
                            ),
                            child: Text('View',
                                style: TextStyle(color: context.colors.primary)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],

                  // ── Exam stats row ─────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: AppRadius.mdRadius,
                      border: Border.all(color: context.colors.border),
                    ),
                    child: Row(
                      children: [
                        _StatItem(
                          icon: Icons.help_outline,
                          value: '${exam.questionCount}',
                          label: 'Questions',
                        ),
                        _Divider(),
                        _StatItem(
                          icon: Icons.timer_outlined,
                          value: '${exam.durationMinutes}',
                          label: 'Minutes',
                        ),
                        _Divider(),
                        _StatItem(
                          icon: Icons.star_outline,
                          value: '${exam.totalMarks}',
                          label: 'Total Marks',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Meta info ──────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: AppRadius.mdRadius,
                      border: isDark ? Border.all(color: context.colors.border) : null,
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2))
                            ],
                    ),
                    child: Column(
                      children: [
                        _MetaRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Created on',
                          value: _fmt(exam.createdAt),
                        ),
                        const _MetaDivider(),
                        _MetaRow(
                          icon: Icons.person_outline,
                          label: 'Created by',
                          value: exam.teacherName ?? 'Teacher',
                        ),
                        const _MetaDivider(),
                        _MetaRow(
                          icon: Icons.event_available_outlined,
                          label: 'Active till',
                          value: exam.publishedAt != null
                              ? _fmt(exam.publishedAt!
                                  .add(const Duration(days: 30)))
                              : '—',
                        ),
                        const _MetaDivider(),
                        _MetaRow(
                          icon: Icons.verified_outlined,
                          label: 'Passing marks',
                          value: '70%  (${(exam.totalMarks * 0.7).ceil()} / ${exam.totalMarks})',
                          valueColor: context.colors.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Description ────────────────────────────────────────
                  Text('About this exam',
                      style: context.ts.h4),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    exam.description,
                    style: context.ts.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Instructions ───────────────────────────────────────
                  Text('Instructions', style: context.ts.h4),
                  const SizedBox(height: AppSpacing.sm),
                  ...[
                    'Read each question carefully before answering.',
                    'Each question has only one correct answer.',
                    'You can navigate between questions using Previous and Next.',
                    'You may skip a question and return to it later.',
                    'Once submitted, your answers cannot be changed.',
                    'The exam will auto-submit when the timer runs out.',
                  ].map((instruction) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 6),
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: context.colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(instruction,
                                  style: context.ts.bodyMedium),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: AppSpacing.xxxl),

                  // ── Start button ───────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: AppSpacing.buttonHeightLarge,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ref.read(examSessionProvider.notifier)
                            .startSession(examId);
                        context.go(
                          AppRoutes.examTakingPath('attempt-$examId'),
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(
                        previousAttempt != null ? 'Retake Exam' : 'Start Exam',
                        style: context.ts.button,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                ],
              ),
            ),
          ),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────

String _fmt(DateTime dt) {
  const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  return '${dt.day} ${m[dt.month - 1]} ${dt.year}';
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 16, color: context.colors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Text(label,
              style: context.ts.labelSmall
                  .copyWith(color: context.colors.textSecondary)),
          const Spacer(),
          Text(value,
              style: context.ts.labelSmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? (context.colors.textPrimary))),
        ],
      ),
    );
  }
}

class _MetaDivider extends StatelessWidget {
  const _MetaDivider();

  @override
  Widget build(BuildContext context) => Divider(
        height: 1,
        color: context.colors.border,
      );
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 22, color: context.colors.primary),
          const SizedBox(height: AppSpacing.xs),
          Text(value,
              style: context.ts.h4),
          Text(label,
              style: context.ts.labelSmall,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 48,
        color: context.colors.border,
      );
}
