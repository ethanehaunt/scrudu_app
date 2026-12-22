import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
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
    } catch (_) {
      ref.read(examsProvider.notifier).reload();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to update status'), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  void _showQuestionsSheet(BuildContext context, ExamModel exam) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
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
                color: context.colors.border,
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
                      style: context.ts.bodyLarge
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text('${exam.questions.length} total',
                      style: context.ts.labelSmall
                          .copyWith(color: context.colors.textSecondary)),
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
                      color: context.colors.background,
                      borderRadius: AppRadius.smRadius,
                      border: Border.all(color: context.colors.border),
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
                            color: context.colors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text('${i + 1}',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: context.colors.primary)),
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(q.text,
                                  style: context.ts.bodySmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text('${q.marks}m',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: context.colors.primary)),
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
                                      ? context.colors.success
                                      : context.colors.textSecondary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(opt.text,
                                      style: context.ts.bodySmall
                                          .copyWith(
                                              color: isCorrect
                                                  ? context.colors.success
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
    final exams = ref.watch(examsListProvider);
    final allAttempts = ref.watch(studentAttemptsListProvider);

    final exam = exams.where((e) => e.id == examId).firstOrNull;
    if (exam == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Exam not found',
            style: context.ts.bodyLarge)),
      );
    }

    final examAttempts = allAttempts.where((a) => a.examId == examId).toList();
    final passCount = examAttempts.where((a) => a.percentage >= exam.passThreshold).length;
    final avgScore = examAttempts.isEmpty
        ? 0.0
        : examAttempts.fold<double>(0, (s, a) => s + a.percentage) /
            examAttempts.length;


    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left,
              color: context.colors.textPrimary,
              size: 28),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.teacherExams),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(exam.title,
                  style: context.ts.h4,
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
                color: context.colors.textPrimary,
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
                            label: Text('Publish', style: context.ts.button),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: context.colors.success,
                              foregroundColor: context.colors.onPrimary,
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
                                size: 14, color: context.colors.primary),
                            label: Text('Edit',
                                style: context.ts.button
                                    .copyWith(color: context.colors.primary)),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: context.colors.surface,
                              side: BorderSide(
                                  color: context.colors.primary.withValues(alpha: 0.4)),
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
                                size: 14, color: context.colors.warning),
                            label: Text('Unpublish',
                                style: context.ts.button
                                    .copyWith(color: context.colors.warning)),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: context.colors.surface,
                              side: BorderSide(
                                  color: context.colors.warning.withValues(alpha: 0.5)),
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
                                size: 14, color: context.colors.error),
                            label: Text('Close',
                                style: context.ts.button
                                    .copyWith(color: context.colors.error)),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: context.colors.surface,
                              side: BorderSide(
                                  color: context.colors.error.withValues(alpha: 0.5)),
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
                        color: context.colors.warning.withValues(alpha: 0.08),
                        borderRadius: AppRadius.mdRadius,
                        border: Border.all(
                            color: context.colors.warning.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lock_clock_outlined,
                              color: context.colors.warning, size: 20),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Results are hidden from students',
                                    style: context.ts.bodySmall
                                        .copyWith(
                                            color: context.colors.warning,
                                            fontWeight: FontWeight.w600)),
                                if (exam.resultReleasedAt != null)
                                  Text(
                                    'Scheduled: ${exam.resultReleasedAt!.day.toString().padLeft(2, '0')}/${exam.resultReleasedAt!.month.toString().padLeft(2, '0')}/${exam.resultReleasedAt!.year}',
                                    style: context.ts.labelSmall
                                        .copyWith(color: context.colors.textSecondary),
                                  ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => _publishResults(context, ref, examId),
                            style: TextButton.styleFrom(
                              foregroundColor: context.colors.warning,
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
                      color: context.colors.surface,
                      borderRadius: AppRadius.mdRadius,
                      border: Border.all(color: context.colors.border),
                    ),
                    child: Row(
                      children: [
                        _StatCol(
                            icon: Icons.help_outline,
                            value: '${exam.questionCount}',
                            label: 'Questions'),
                        _VDivider(color: context.colors.border),
                        _StatCol(
                            icon: Icons.timer_outlined,
                            value: '${exam.durationMinutes}',
                            label: 'Minutes'),
                        _VDivider(color: context.colors.border),
                        _StatCol(
                            icon: Icons.stars_outlined,
                            value: '${exam.totalMarks}',
                            label: 'Marks'),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Attempt stats ────────────────────────────────────
                  Text('Attempt Summary',
                      style: context.ts.bodyLarge
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: AppRadius.mdRadius,
                      border: Border.all(color: context.colors.border),
                    ),
                    child: examAttempts.isEmpty
                        ? Center(
                            child: Text('No attempts yet.',
                                style: context.ts.bodyMedium),
                          )
                        : Row(
                            children: [
                              _StatCol(value: '${examAttempts.length}',
                                  label: 'Attempts'),
                              _VDivider(color: context.colors.border),
                              _StatCol(value: '$passCount', label: 'Passed',
                                  color: context.colors.success),
                              _VDivider(color: context.colors.border),
                              _StatCol(
                                  value: '${avgScore.toStringAsFixed(0)}%',
                                  label: 'Avg Score'),
                            ],
                          ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Description ──────────────────────────────────────
                  Text('Description',
                      style: context.ts.bodyLarge
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(exam.description,
                      style: context.ts.bodyMedium),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Questions link ───────────────────────────────────
                  InkWell(
                    onTap: () => _showQuestionsSheet(context, exam),
                    borderRadius: AppRadius.mdRadius,
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: AppRadius.mdRadius,
                        border: Border.all(color: context.colors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.help_outline, size: 20, color: context.colors.primary),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text('View Questions',
                                style: context.ts.bodyMedium
                                    .copyWith(color: context.colors.primary,
                                        fontWeight: FontWeight.w600)),
                          ),
                          Text('${exam.questions.length} total',
                              style: context.ts.labelSmall
                                  .copyWith(color: context.colors.textSecondary)),
                          const SizedBox(width: AppSpacing.xs),
                          Icon(Icons.chevron_right, size: 18, color: context.colors.textSecondary),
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
                            style: context.ts.button),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.colors.primary,
                          foregroundColor: context.colors.onPrimary,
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

  const _StatCol({
    required this.value,
    required this.label,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? (context.colors.primary);
    return Expanded(
      child: Column(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: c),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(value,
              style: context.ts.h4.copyWith(color: color)),
          Text(label,
              style: context.ts.labelSmall,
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
