import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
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
    final isDark = context.isDarkMode;
    final exams = ref.watch(examsListProvider);
    final allAttempts = ref.watch(studentAttemptsListProvider);

    final attempt = allAttempts.where((a) => a.id == widget.attemptId).firstOrNull;

    if (attempt == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text('Review not available', style: AppTextStyles.bodyLarge(isDark: isDark)),
        ),
      );
    }

    final exam = exams.where((e) => e.id == attempt.examId).firstOrNull;
    final questions = exam?.questions ?? [];

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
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
      backgroundColor: bgColor,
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
                          style: AppTextStyles.h4(isDark: isDark),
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
                        color: surfaceColor,
                        borderRadius: AppRadius.mdRadius,
                        border: Border.all(color: borderColor),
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
                                iconColor: primaryColor,
                                isDark: isDark,
                              ),
                              _Divider(color: borderColor),
                              _InfoStat(
                                label: 'Pass Mark',
                                value: '${(exam.totalMarks * 0.7).round()}',
                                icon: Icons.flag_outlined,
                                iconColor: AppColors.warningLight,
                                isDark: isDark,
                              ),
                              _Divider(color: borderColor),
                              _InfoStat(
                                label: 'Time',
                                value: attempt.submittedAt != null
                                    ? '${attempt.submittedAt!.difference(attempt.startedAt).inMinutes}m'
                                    : '${exam.durationMinutes}m',
                                icon: Icons.timer_outlined,
                                iconColor: AppColors.infoLight,
                                isDark: isDark,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Divider(color: borderColor, height: 1),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Correct / Wrong on left
                              Icon(Icons.check_circle_outline, size: 14, color: AppColors.successLight),
                              const SizedBox(width: 4),
                              Text(
                                '$correctCount Correct',
                                style: AppTextStyles.labelSmall(isDark: isDark)
                                    .copyWith(color: AppColors.successLight, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Icon(Icons.cancel_outlined, size: 14, color: AppColors.errorLight),
                              const SizedBox(width: 4),
                              Text(
                                '$wrongCount Wrong',
                                style: AppTextStyles.labelSmall(isDark: isDark)
                                    .copyWith(color: AppColors.errorLight, fontWeight: FontWeight.w600),
                              ),
                              const Spacer(),
                              // Created info right
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.calendar_today_outlined, size: 13, color: textSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('dd MMM yyyy').format(exam.createdAt),
                                    style: AppTextStyles.labelSmall(isDark: isDark).copyWith(color: textSecondary),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Icon(Icons.person_outline, size: 13, color: textSecondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    exam.teacherName ?? 'Teacher',
                                    style: AppTextStyles.labelSmall(isDark: isDark).copyWith(color: textSecondary),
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
                        isDark: isDark,
                        surfaceBg: surfaceColor,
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
                              size: 56, color: AppColors.successLight),
                          const SizedBox(height: AppSpacing.lg),
                          Text('All correct!',
                              style: AppTextStyles.h4(isDark: isDark)),
                          const SizedBox(height: AppSpacing.sm),
                          Text('You answered every question correctly.',
                              style: AppTextStyles.bodyMedium(isDark: isDark)),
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
                            isDark: isDark,
                            surfaceColor: surfaceColor,
                            borderColor: borderColor,
                            primaryColor: primaryColor,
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
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;
  final Color primaryColor;

  const _QuestionReviewCard({
    required this.question,
    required this.answer,
    required this.questionNumber,
    required this.isDark,
    required this.surfaceColor,
    required this.borderColor,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final isCorrect = answer?.isCorrect ?? false;
    final wasSkipped = answer == null || answer!.selectedOptionId == null;
    final statusColor = wasSkipped
        ? (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)
        : isCorrect
            ? AppColors.successLight
            : AppColors.errorLight;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(
          color: wasSkipped
              ? borderColor
              : isCorrect
                  ? AppColors.successLight.withValues(alpha: 0.35)
                  : AppColors.errorLight.withValues(alpha: 0.35),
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
                    color: primaryColor,
                    borderRadius: AppRadius.smRadius,
                  ),
                  child: Text(
                    'Q$questionNumber',
                    style: AppTextStyles.labelSmall(isDark: false)
                        .copyWith(color: AppColors.textInverseLight, fontWeight: FontWeight.w700),
                  ),
                ),
                const Spacer(),
                if (answer != null) ...[
                  Text(
                    isCorrect
                        ? '+${answer!.marksObtained}'
                        : wasSkipped ? '—' : '0',
                    style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    'pts',
                    style: AppTextStyles.labelSmall(isDark: isDark)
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
                  style: AppTextStyles.labelSmall(isDark: isDark)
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
              style: AppTextStyles.bodyMedium(isDark: isDark)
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
                  isDark: isDark,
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
  final bool isDark;

  const _ReviewOption({
    required this.label,
    required this.option,
    required this.isSelected,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isCorrect = option.isCorrect;
    final isWrongSelection = isSelected && !isCorrect;

    Color borderColor;
    Color bgColor;
    Color labelBg;
    Color labelText;
    Widget? trailingIcon;

    if (isCorrect) {
      borderColor = AppColors.successLight.withValues(alpha: 0.5);
      bgColor = AppColors.successLight.withValues(alpha: 0.07);
      labelBg = AppColors.successLight;
      labelText = Colors.white;
      trailingIcon = const Icon(Icons.check_circle_rounded,
          color: AppColors.successLight, size: 18);
    } else if (isWrongSelection) {
      borderColor = AppColors.errorLight.withValues(alpha: 0.5);
      bgColor = AppColors.errorLight.withValues(alpha: 0.07);
      labelBg = AppColors.errorLight;
      labelText = Colors.white;
      trailingIcon = const Icon(Icons.cancel_rounded,
          color: AppColors.errorLight, size: 18);
    } else {
      final border = isDark ? AppColors.borderDark : AppColors.borderLight;
      borderColor = border;
      bgColor = Colors.transparent;
      labelBg = border.withValues(alpha: 0.5);
      labelText = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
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
                style: AppTextStyles.labelSmall(isDark: false).copyWith(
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
              style: AppTextStyles.bodySmall(isDark: isDark).copyWith(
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
  final bool isDark;
  final Color surfaceBg;
  final VoidCallback onTap;

  const _ReviewFilterChip({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.surfaceBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final borderCol = selected ? primary : border;
    final labelColor = selected ? primary : textSecondary;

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
              Icon(Icons.check, size: 12, color: primary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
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
  final bool isDark;
  final IconData? icon;
  final Color? iconColor;

  const _InfoStat({
    required this.label,
    required this.value,
    required this.isDark,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    return Expanded(
      child: Column(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: iconColor ?? textSecondary),
            const SizedBox(height: 4),
          ],
          Text(value,
              style: AppTextStyles.h4(isDark: isDark),
              textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(label,
              style: AppTextStyles.labelSmall(isDark: isDark)
                  .copyWith(color: textSecondary),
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
