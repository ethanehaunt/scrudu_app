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
          child: Text('Exam not found', style: AppTextStyles.bodyLarge(isDark: isDark)),
        ),
      );
    }

    // Check if student already attempted
    final previousAttempt = attempts
        .where((a) => a.examId == examId && a.status == AttemptStatus.submitted)
        .firstOrNull;

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Scaffold(
      backgroundColor: bgColor,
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
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight),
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
                      style: AppTextStyles.h3(isDark: isDark),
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
                            ? AppColors.successLight.withValues(alpha: 0.1)
                            : AppColors.warningLight.withValues(alpha: 0.1),
                        borderRadius: AppRadius.mdRadius,
                        border: Border.all(
                          color: previousAttempt.percentage >= 70
                              ? AppColors.successLight.withValues(alpha: 0.4)
                              : AppColors.warningLight.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            previousAttempt.percentage >= 70
                                ? Icons.check_circle_outline
                                : Icons.info_outline,
                            color: previousAttempt.percentage >= 70
                                ? AppColors.successLight
                                : AppColors.warningLight,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Previous attempt',
                                  style: AppTextStyles.labelMedium(isDark: isDark),
                                ),
                                Text(
                                  '${previousAttempt.score}/${previousAttempt.totalMarks} · ${previousAttempt.percentage.toStringAsFixed(0)}%',
                                  style: AppTextStyles.bodySmall(isDark: isDark),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go(
                              AppRoutes.examResultPath(previousAttempt.id),
                            ),
                            child: Text('View',
                                style: TextStyle(color: primaryColor)),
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
                      color: surfaceColor,
                      borderRadius: AppRadius.mdRadius,
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        _StatItem(
                          icon: Icons.help_outline,
                          value: '${exam.questionCount}',
                          label: 'Questions',
                          isDark: isDark,
                        ),
                        _Divider(),
                        _StatItem(
                          icon: Icons.timer_outlined,
                          value: '${exam.durationMinutes}',
                          label: 'Minutes',
                          isDark: isDark,
                        ),
                        _Divider(),
                        _StatItem(
                          icon: Icons.star_outline,
                          value: '${exam.totalMarks}',
                          label: 'Total Marks',
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // ── Meta info ──────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: AppRadius.mdRadius,
                      border: isDark ? Border.all(color: borderColor) : null,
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
                          isDark: isDark,
                        ),
                        _MetaDivider(isDark: isDark),
                        _MetaRow(
                          icon: Icons.person_outline,
                          label: 'Created by',
                          value: exam.teacherName ?? 'Teacher',
                          isDark: isDark,
                        ),
                        _MetaDivider(isDark: isDark),
                        _MetaRow(
                          icon: Icons.event_available_outlined,
                          label: 'Active till',
                          value: exam.publishedAt != null
                              ? _fmt(exam.publishedAt!
                                  .add(const Duration(days: 30)))
                              : '—',
                          isDark: isDark,
                        ),
                        _MetaDivider(isDark: isDark),
                        _MetaRow(
                          icon: Icons.verified_outlined,
                          label: 'Passing marks',
                          value: '70%  (${(exam.totalMarks * 0.7).ceil()} / ${exam.totalMarks})',
                          isDark: isDark,
                          valueColor: primaryColor,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Description ────────────────────────────────────────
                  Text('About this exam',
                      style: AppTextStyles.h4(isDark: isDark)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    exam.description,
                    style: AppTextStyles.bodyMedium(isDark: isDark),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Instructions ───────────────────────────────────────
                  Text('Instructions', style: AppTextStyles.h4(isDark: isDark)),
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
                                color: primaryColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(instruction,
                                  style: AppTextStyles.bodyMedium(
                                      isDark: isDark)),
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
                        style: AppTextStyles.button(),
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
  final bool isDark;
  final Color? valueColor;

  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final text2 = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 16, color: text2),
          const SizedBox(width: AppSpacing.sm),
          Text(label,
              style: AppTextStyles.labelSmall(isDark: isDark)
                  .copyWith(color: text2)),
          const Spacer(),
          Text(value,
              style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight))),
        ],
      ),
    );
  }
}

class _MetaDivider extends StatelessWidget {
  final bool isDark;
  const _MetaDivider({required this.isDark});

  @override
  Widget build(BuildContext context) => Divider(
        height: 1,
        color: isDark ? AppColors.borderDark : AppColors.borderLight,
      );
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool isDark;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 22, color: primary),
          const SizedBox(height: AppSpacing.xs),
          Text(value,
              style: AppTextStyles.h4(isDark: isDark)),
          Text(label,
              style: AppTextStyles.labelSmall(isDark: isDark),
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
        color: context.isDarkMode ? AppColors.borderDark : AppColors.borderLight,
      );
}
