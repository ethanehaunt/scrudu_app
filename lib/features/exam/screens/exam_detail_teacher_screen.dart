import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/models/exam_model.dart';

class ExamDetailTeacherScreen extends ConsumerWidget {
  final String examId;
  const ExamDetailTeacherScreen({super.key, required this.examId});

  Future<void> _duplicateExam(BuildContext context, WidgetRef ref, ExamModel exam) async {
    try {
      final newExam = await ref.read(supabaseServiceProvider).duplicateExam(exam);
      ref.read(examsProvider.notifier).addExam(newExam);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Exam duplicated'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go(AppRoutes.editExamPath(newExam.id));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to duplicate: $e'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _publishResults(BuildContext context, WidgetRef ref, String id) async {
    try {
      await ref.read(supabaseServiceProvider).publishResults(id);
      await ref.read(examsProvider.notifier).reload();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Results released to students'),
              behavior: SnackBarBehavior.floating),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  Future<void> _updateStatus(BuildContext context, WidgetRef ref, String id, ExamStatus status) async {
    // Optimistic update locally first
    ref.read(examsProvider.notifier).updateStatusLocally(id, status);
    // Persist to Supabase
    try {
      await ref.read(supabaseServiceProvider).updateExamStatus(id, status);
    } catch (_) {
      // Revert on failure
      ref.read(examsProvider.notifier).reload();
    }
    final label = status == ExamStatus.published
        ? 'Exam published'
        : status == ExamStatus.draft
            ? 'Exam unpublished'
            : 'Exam closed';
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(label), behavior: SnackBarBehavior.floating),
      );
    }
  }

  void _showQuestionsSheet(BuildContext context, exam, isDark, primaryColor,
      textSecondary, surfaceColor, borderColor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, controller) => Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: borderColor,
                borderRadius: AppRadius.fullRadius,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding, AppSpacing.lg,
                  AppSpacing.screenPadding, AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Questions',
                      style: AppTextStyles.bodyLarge(isDark: isDark)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text('${exam.questions.length} total',
                      style: AppTextStyles.labelSmall(isDark: isDark)
                          .copyWith(color: textSecondary)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding, 0,
                    AppSpacing.screenPadding, AppSpacing.xxxl),
                itemCount: exam.questions.length,
                itemBuilder: (_, i) {
                  final q = exam.questions[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
                      borderRadius: AppRadius.smRadius,
                      border: Border.all(color: borderColor),
                    ),
                    child: Theme(
                      data: Theme.of(context)
                          .copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md, vertical: 0),
                        childrenPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text('${i + 1}',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: primaryColor)),
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(q.text,
                                  style: AppTextStyles.bodySmall(isDark: isDark),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text('${q.marks}m',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: primaryColor)),
                          ],
                        ),
                        children: q.options.map<Widget>((opt) {
                          final isCorrect = opt.isCorrect;
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md + 24 + AppSpacing.md,
                                0, AppSpacing.md, AppSpacing.sm),
                            child: Row(
                              children: [
                                Icon(
                                  isCorrect
                                      ? Icons.check_circle_outline
                                      : Icons.radio_button_unchecked,
                                  size: 14,
                                  color: isCorrect
                                      ? AppColors.successLight
                                      : textSecondary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(opt.text,
                                      style: AppTextStyles.bodySmall(
                                              isDark: isDark)
                                          .copyWith(
                                              color: isCorrect
                                                  ? AppColors.successLight
                                                  : null)),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final exams = ref.watch(examsListProvider);
    final allAttempts = ref.watch(studentAttemptsListProvider);

    final exam = exams.where((e) => e.id == examId).firstOrNull;
    if (exam == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Exam not found',
            style: AppTextStyles.bodyLarge(isDark: isDark))),
      );
    }

    final examAttempts = allAttempts.where((a) => a.examId == examId).toList();
    final passCount = examAttempts.where((a) => a.percentage >= exam.passThreshold).length;
    final avgScore = examAttempts.isEmpty
        ? 0.0
        : examAttempts.fold<double>(0, (s, a) => s + a.percentage) /
            examAttempts.length;

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
              size: 28),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.teacherExams),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(exam.title,
                  style: AppTextStyles.h4(isDark: isDark),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: StatusBadge(status: exam.status),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.copy_outlined,
                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                size: 22),
            tooltip: 'Duplicate exam',
            onPressed: () => _duplicateExam(context, ref, exam),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding, AppSpacing.md,
                  AppSpacing.screenPadding, AppSpacing.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Action buttons ────────────────────────────────────
                  // Draft   → Publish + Edit
                  // Live    → Unpublish + Close  (must unpublish before editing)
                  // Closed  → nothing
                  if (exam.status != ExamStatus.closed)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (exam.status == ExamStatus.draft) ...[
                          ElevatedButton.icon(
                            onPressed: () => _updateStatus(context, ref, examId, ExamStatus.published),
                            icon: const Icon(Icons.public_outlined, size: 14),
                            label: Text('Publish', style: AppTextStyles.button()),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.successLight,
                              foregroundColor: AppColors.textInverseLight,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                              shape: RoundedRectangleBorder(
                                  borderRadius: AppRadius.buttonRadius),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () => context.go(AppRoutes.editExamPath(examId)),
                            icon: Icon(Icons.edit_outlined,
                                size: 14, color: primaryColor),
                            label: Text('Edit',
                                style: AppTextStyles.button()
                                    .copyWith(color: primaryColor)),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: surfaceColor,
                              side: BorderSide(
                                  color: primaryColor.withValues(alpha: 0.4)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                              shape: RoundedRectangleBorder(
                                  borderRadius: AppRadius.buttonRadius),
                            ),
                          ),
                        ] else if (exam.status == ExamStatus.published) ...[
                          OutlinedButton.icon(
                            onPressed: () => _updateStatus(context, ref, examId, ExamStatus.draft),
                            icon: Icon(Icons.unpublished_outlined,
                                size: 14, color: AppColors.warningLight),
                            label: Text('Unpublish',
                                style: AppTextStyles.button()
                                    .copyWith(color: AppColors.warningLight)),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: surfaceColor,
                              side: BorderSide(
                                  color: AppColors.warningLight.withValues(alpha: 0.5)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                              shape: RoundedRectangleBorder(
                                  borderRadius: AppRadius.buttonRadius),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () => _updateStatus(context, ref, examId, ExamStatus.closed),
                            icon: Icon(Icons.lock_outline,
                                size: 14, color: AppColors.errorLight),
                            label: Text('Close',
                                style: AppTextStyles.button()
                                    .copyWith(color: AppColors.errorLight)),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: surfaceColor,
                              side: BorderSide(
                                  color: AppColors.errorLight.withValues(alpha: 0.5)),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                              shape: RoundedRectangleBorder(
                                  borderRadius: AppRadius.buttonRadius),
                            ),
                          ),
                        ],
                      ],
                    ),
                  // ── Release Results banner ────────────────────────────
                  if (exam.resultReleaseMode == 'scheduled' && !exam.isResultVisible) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.warningLight.withValues(alpha: 0.08),
                        borderRadius: AppRadius.mdRadius,
                        border: Border.all(
                            color: AppColors.warningLight.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lock_clock_outlined,
                              color: AppColors.warningLight, size: 20),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Results are hidden from students',
                                    style: AppTextStyles.bodySmall(isDark: isDark)
                                        .copyWith(
                                            color: AppColors.warningLight,
                                            fontWeight: FontWeight.w600)),
                                if (exam.resultReleasedAt != null)
                                  Text(
                                    'Scheduled: ${exam.resultReleasedAt!.day.toString().padLeft(2, '0')}/${exam.resultReleasedAt!.month.toString().padLeft(2, '0')}/${exam.resultReleasedAt!.year}',
                                    style: AppTextStyles.labelSmall(isDark: isDark)
                                        .copyWith(color: textSecondary),
                                  ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => _publishResults(context, ref, examId),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.warningLight,
                              padding: EdgeInsets.zero,
                            ),
                            child: const Text('Release Now'),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),

                  // ── Stats row ────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: AppRadius.mdRadius,
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        _StatCol(
                            icon: Icons.help_outline,
                            value: '${exam.questionCount}',
                            label: 'Questions', isDark: isDark),
                        _VDivider(color: borderColor),
                        _StatCol(
                            icon: Icons.timer_outlined,
                            value: '${exam.durationMinutes}',
                            label: 'Minutes', isDark: isDark),
                        _VDivider(color: borderColor),
                        _StatCol(
                            icon: Icons.stars_outlined,
                            value: '${exam.totalMarks}',
                            label: 'Marks', isDark: isDark),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Attempt stats ────────────────────────────────────
                  Text('Attempt Summary',
                      style: AppTextStyles.bodyLarge(isDark: isDark)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: AppRadius.mdRadius,
                      border: Border.all(color: borderColor),
                    ),
                    child: examAttempts.isEmpty
                        ? Center(
                            child: Text('No attempts yet.',
                                style: AppTextStyles.bodyMedium(isDark: isDark)),
                          )
                        : Row(
                            children: [
                              _StatCol(value: '${examAttempts.length}',
                                  label: 'Attempts', isDark: isDark),
                              _VDivider(color: borderColor),
                              _StatCol(value: '$passCount', label: 'Passed',
                                  color: AppColors.successLight, isDark: isDark),
                              _VDivider(color: borderColor),
                              _StatCol(
                                  value: '${avgScore.toStringAsFixed(0)}%',
                                  label: 'Avg Score', isDark: isDark),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Description ──────────────────────────────────────
                  Text('Description',
                      style: AppTextStyles.bodyLarge(isDark: isDark)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(exam.description,
                      style: AppTextStyles.bodyMedium(isDark: isDark)),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Questions link ───────────────────────────────────
                  InkWell(
                    onTap: () => _showQuestionsSheet(context, exam, isDark,
                        primaryColor, textSecondary, surfaceColor, borderColor),
                    borderRadius: AppRadius.mdRadius,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: surfaceColor,
                        borderRadius: AppRadius.mdRadius,
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.help_outline, size: 20, color: primaryColor),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text('View Questions',
                                style: AppTextStyles.bodyMedium(isDark: isDark)
                                    .copyWith(color: primaryColor,
                                        fontWeight: FontWeight.w600)),
                          ),
                          Text('${exam.questions.length} total',
                              style: AppTextStyles.labelSmall(isDark: isDark)
                                  .copyWith(color: textSecondary)),
                          const SizedBox(width: AppSpacing.xs),
                          Icon(Icons.chevron_right, size: 18, color: textSecondary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── View results button ──────────────────────────────
                  if (examAttempts.isNotEmpty)
                    SizedBox(
                      height: AppSpacing.buttonHeightLarge,
                      child: ElevatedButton.icon(
                        onPressed: () => context.go(
                            AppRoutes.examResultsListPath(examId)),
                        icon: const Icon(Icons.bar_chart_outlined, size: 18),
                        label: Text('View All Results',
                            style: AppTextStyles.button()),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: AppColors.textInverseLight,
                          shape: RoundedRectangleBorder(
                              borderRadius: AppRadius.buttonRadius),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCol extends StatelessWidget {
  final IconData? icon;
  final String value;
  final String label;
  final Color? color;
  final bool isDark;

  const _StatCol({
    required this.value,
    required this.label,
    required this.isDark,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? (isDark ? AppColors.primaryDark : AppColors.primaryLight);
    return Expanded(
      child: Column(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: c),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(value,
              style: AppTextStyles.h4(isDark: isDark).copyWith(color: color)),
          Text(label,
              style: AppTextStyles.labelSmall(isDark: isDark),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _VDivider extends StatelessWidget {
  final Color color;
  const _VDivider({required this.color});

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 40, color: color);
}
