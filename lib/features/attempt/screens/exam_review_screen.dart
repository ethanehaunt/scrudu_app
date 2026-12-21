import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/models/profile_model.dart';
import '../../../shared/models/attempt_answer_model.dart';
import '../../../shared/models/question_model.dart';
import '../../../shared/models/question_option_model.dart';

class ExamReviewScreen extends ConsumerStatefulWidget {
  final String attemptId;
  const ExamReviewScreen({super.key, required this.attemptId});

  @override
  ConsumerState<ExamReviewScreen> createState() => _ExamReviewScreenState();
}

class _ExamReviewScreenState extends ConsumerState<ExamReviewScreen> {
  bool _showOnlyWrong = false;

  @override
  Widget build(BuildContext context) {
    final exams = ref.watch(examsListProvider);
    final allAttempts = ref.watch(studentAttemptsListProvider);

    final attempt = allAttempts.where((a) => a.id == widget.attemptId).firstOrNull;

    if (attempt == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text('Review not available', style: context.ts.bodyLarge),
        ),
      );
    }

    final exam = exams.where((e) => e.id == attempt.examId).firstOrNull;
    final questions = exam?.questions ?? [];

final correctCount = attempt.answers.where((a) => a.isCorrect).length;
    final wrongCount = attempt.answers.where((a) => !a.isCorrect && a.selectedOptionId != null).length;

    // Filter questions based on toggle
    final filtered = _showOnlyWrong
        ? questions.where((q) {
            final ans = attempt.answers.where((a) => a.questionId == q.id).firstOrNull;
            return ans != null && !ans.isCorrect;
          }).toList()
        : questions;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            final role = ref.read(userRoleProvider);
                            context.go(role == UserRole.teacher
                                ? AppRoutes.examResultsListPath(attempt.examId)
                                : AppRoutes.studentDashboard);
                          }
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          exam?.title ?? 'Answer Review',
                          style: context.ts.h4,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Score / time / pass mark info row
                  if (exam != null) ...[
                    Container(
                      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: AppRadius.mdRadius,
                        border: Border.all(color: context.colors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _InfoStat(
                                label: 'Score',
                                value: '${attempt.score}/${attempt.totalMarks}',
                                icon: Icons.emoji_events_outlined,
                                iconColor: context.colors.primary,
                              ),
                              _Divider(color: context.colors.border),
                              _InfoStat(
                                label: 'Pass Mark',
                                value: '${(exam.totalMarks * 0.7).round()}',
                                icon: Icons.flag_outlined,
                                iconColor: context.colors.warning,
                              ),
                              _Divider(color: context.colors.border),
                              _InfoStat(
                                label: 'Time',
                                value: attempt.submittedAt != null
                                    ? '${attempt.submittedAt!.difference(attempt.startedAt).inMinutes}m'
                                    : '${exam.durationMinutes}m',
                                icon: Icons.timer_outlined,
                                iconColor: context.colors.info,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Divider(color: context.colors.border, height: 1),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Correct / Wrong on left
                              Icon(Icons.check_circle_outline, size: 14, color: context.colors.success),
                              const SizedBox(width: 4),
                              Text(
                                '$correctCount Correct',
                                style: context.ts.labelSmall
                                    .copyWith(color: context.colors.success, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Icon(Icons.cancel_outlined, size: 14, color: context.colors.error),
                              const SizedBox(width: 4),
                              Text(
                                '$wrongCount Wrong',
                                style: context.ts.labelSmall
                                    .copyWith(color: context.colors.error, fontWeight: FontWeight.w600),
                              ),
                              const Spacer(),
                              // Created info right
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.calendar_today_outlined, size: 13, color: context.colors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('dd MMM yyyy').format(exam.createdAt),
                                    style: context.ts.labelSmall.copyWith(color: context.colors.textSecondary),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Icon(Icons.person_outline, size: 13, color: context.colors.textSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    exam.teacherName ?? 'Teacher',
                                    style: context.ts.labelSmall.copyWith(color: context.colors.textSecondary),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    // Wrong only filter — separate
                    const SizedBox(height: AppSpacing.md),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _ReviewFilterChip(
                        label: 'Wrong only',
                        selected: _showOnlyWrong,
                        surfaceBg: context.colors.surface,
                        onTap: () => setState(() => _showOnlyWrong = !_showOnlyWrong),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),

            // ── Question list ─────────────────────────────────────────────
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 56, color: context.colors.success),
                          const SizedBox(height: AppSpacing.lg),
                          Text('All correct!',
                              style: context.ts.h4),
                          const SizedBox(height: AppSpacing.sm),
                          Text('You answered every question correctly.',
                              style: context.ts.bodyMedium),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        0,
                        AppSpacing.screenPadding,
                        AppSpacing.screenPadding,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) {
                        final question = filtered[i];
                        final answer = attempt.answers
                            .where((a) => a.questionId == question.id)
                            .firstOrNull;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                          child: _QuestionReviewCard(
                            question: question,
                            answer: answer,
                            questionNumber: questions.indexOf(question) + 1,
                          ),
                        );
                      },
                    ),
            ),

          ],
        ),
      ),
    );
  }
}

// ── Question Review Card ────────────────────────────────────────────────────

class _QuestionReviewCard extends StatelessWidget {
  final QuestionModel question;
  final AttemptAnswerModel? answer;
  final int questionNumber;

  const _QuestionReviewCard({
    required this.question,
    required this.answer,
    required this.questionNumber,
  });

  @override
  Widget build(BuildContext context) {
    final isCorrect = answer?.isCorrect ?? false;
    final wasSkipped = answer == null || answer!.selectedOptionId == null;
    final statusColor = wasSkipped
        ? context.colors.textSecondary
        : isCorrect
            ? context.colors.success
            : context.colors.error;

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(
          color: wasSkipped
              ? context.colors.border
              : isCorrect
                  ? context.colors.success.withValues(alpha: 0.35)
                  : context.colors.error.withValues(alpha: 0.35),
          width: wasSkipped ? 1 : 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.md,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: context.colors.primary,
                    borderRadius: AppRadius.smRadius,
                  ),
                  child: Text(
                    'Q$questionNumber',
                    style: context.ts.labelSmall
                        .copyWith(color: context.colors.onPrimary, fontWeight: FontWeight.w700),
                  ),
                ),
                const Spacer(),
                if (answer != null) ...[
                  Text(
                    isCorrect
                        ? '+${answer!.marksObtained}'
                        : wasSkipped ? '—' : '0',
                    style: context.ts.labelSmall.copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'pts',
                    style: context.ts.labelSmall
                        .copyWith(color: statusColor),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Icon(
                  wasSkipped
                      ? Icons.remove_circle_outline
                      : isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                  color: statusColor,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  wasSkipped ? 'Skipped' : isCorrect ? 'Correct' : 'Wrong',
                  style: context.ts.labelSmall
                      .copyWith(color: statusColor, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          // Question text
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
            child: Text(
              question.text,
              style: context.ts.bodyMedium
                  .copyWith(fontWeight: FontWeight.w500, height: 1.5),
            ),
          ),


          // Options
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: question.options.asMap().entries.map((entry) {
                final idx = entry.key;
                final option = entry.value;
                return _ReviewOption(
                  label: String.fromCharCode(65 + idx),
                  option: option,
                  isSelected: answer?.selectedOptionId == option.id,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Review Option ───────────────────────────────────────────────────────────

class _ReviewOption extends StatelessWidget {
  final String label;
  final QuestionOptionModel option;
  final bool isSelected;

  const _ReviewOption({
    required this.label,
    required this.option,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isCorrect = option.isCorrect;
    final isWrongSelection = isSelected && !isCorrect;

    final Color borderColor;
    final Color bgColor;
    Color labelBg;
    Color labelText;
    Widget? trailingIcon;

    if (isCorrect) {
      borderColor = context.colors.success.withValues(alpha: 0.5);
      bgColor = context.colors.success.withValues(alpha: 0.07);
      labelBg = context.colors.success;
      labelText = Colors.white;
      trailingIcon = Icon(Icons.check_circle_rounded,
          color: context.colors.success, size: 18);
    } else if (isWrongSelection) {
      borderColor = context.colors.error.withValues(alpha: 0.5);
      bgColor = context.colors.error.withValues(alpha: 0.07);
      labelBg = context.colors.error;
      labelText = Colors.white;
      trailingIcon = Icon(Icons.cancel_rounded,
          color: context.colors.error, size: 18);
    } else {
      borderColor = context.colors.border;
      bgColor = Colors.transparent;
      labelBg = context.colors.border.withValues(alpha: 0.5);
      labelText = context.colors.textSecondary;
      trailingIcon = null;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.mdRadius,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: labelBg, shape: BoxShape.circle),
            child: Center(
              child: Text(
                label,
                style: context.ts.labelSmall.copyWith(
                  color: labelText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              option.text,
              style: context.ts.bodySmall.copyWith(
                fontWeight: (isCorrect || isWrongSelection)
                    ? FontWeight.w500
                    : FontWeight.normal,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailingIcon,
          ],
        ],
      ),
    );
  }
}

// ── Review Filter Chip ──────────────────────────────────────────────────────

class _ReviewFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color surfaceBg;
  final VoidCallback onTap;

  const _ReviewFilterChip({
    required this.label,
    required this.selected,
    required this.surfaceBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderCol = selected ? context.colors.primary : context.colors.border;
    final labelColor = selected ? context.colors.primary : context.colors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 7),
        decoration: BoxDecoration(
          color: surfaceBg,
          borderRadius: AppRadius.fullRadius,
          border: Border.all(color: borderCol, width: selected ? 1.5 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Icon(Icons.check, size: 12, color: context.colors.primary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: context.ts.labelSmall.copyWith(
                color: labelColor,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Info Stat ───────────────────────────────────────────────────────────────

class _InfoStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;

  const _InfoStat({
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
return Expanded(
      child: Column(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: iconColor ?? context.colors.textSecondary),
            const SizedBox(height: 4),
          ],
          Text(value,
              style: context.ts.h4,
              textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(label,
              style: context.ts.labelSmall
                  .copyWith(color: context.colors.textSecondary),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final Color color;
  const _Divider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: color);
  }
}
