import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/exam_step_indicator.dart';
import '../../../shared/widgets/review_row.dart';
import '../../../shared/widgets/status_badge.dart';
import '../providers/create_exam_provider.dart';

class CreateExamStep3Screen extends ConsumerStatefulWidget {
  const CreateExamStep3Screen({super.key});

  @override
  ConsumerState<CreateExamStep3Screen> createState() =>
      _CreateExamStep3ScreenState();
}

class _CreateExamStep3ScreenState extends ConsumerState<CreateExamStep3Screen> {
  bool _publish = true;
  bool _isSaving = false;

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      final draft = ref.read(createExamDraftProvider);
      final teacher = ref.read(currentUserProvider);
      final exam = await ref.read(supabaseServiceProvider).createExam(
            teacherId: teacher.id,
            title: draft.title,
            description: draft.description,
            durationMinutes: draft.durationMinutes,
            status: _publish ? ExamStatus.published : ExamStatus.draft,
            questions: draft.questions.map((q) => q.toServiceMap()).toList(),
            shuffleQuestions: draft.shuffleQuestions,
            maxAttempts: draft.maxAttempts,
            negativeMarksPerWrong: draft.negativeMarksPerWrong,
            scheduledStart: draft.scheduledStart,
            scheduledEnd: draft.scheduledEnd,
            passThreshold: draft.passThreshold,
            classId: draft.classId,
            questionPoolSize: draft.questionPoolSize,
            resultReleaseMode: draft.resultReleaseMode,
            resultReleasedAt: draft.resultReleasedAt,
          );
      ref.read(examsProvider.notifier).addExam(exam);
      // Clear the draft
      ref.read(createExamDraftProvider.notifier).state = const CreateExamDraft();
      if (!mounted) return;
      context.go(AppRoutes.teacherExams);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save exam: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showQuestionsSheet(
      BuildContext context,
      List<QuestionDraftModel> questions) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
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
                  color: context.colors.border, borderRadius: AppRadius.fullRadius),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                  AppSpacing.lg, AppSpacing.screenPadding, AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Questions',
                      style: context.ts.bodyLarge
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text('${questions.length} total',
                      style: context.ts.labelSmall
                          .copyWith(color: context.colors.textSecondary)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding, 0,
                    AppSpacing.screenPadding, AppSpacing.xxxl),
                itemCount: questions.length,
                itemBuilder: (_, i) {
                  final q = questions[i];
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
                            horizontal: AppSpacing.md),
                        childrenPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                              color: context.colors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle),
                          child: Center(
                            child: Text('${i + 1}',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: context.colors.primary)),
                          ),
                        ),
                        title: Text(q.text,
                            style: context.ts.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        children: q.options.asMap().entries.map<Widget>((e) {
                          final isCorrect = e.key == q.correctIndex;
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md + 24 + AppSpacing.md,
                                0,
                                AppSpacing.md,
                                AppSpacing.sm),
                            child: Row(children: [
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
                                child: Text(e.value,
                                    style:
                                        context.ts.bodySmall
                                            .copyWith(
                                                color: isCorrect
                                                    ? context.colors.success
                                                    : null)),
                              ),
                            ]),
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
  Widget build(BuildContext context) {
    final draft = ref.watch(createExamDraftProvider);
    final totalMarks =
        draft.questions.fold(0, (s, q) => s + q.marks);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left,
              size: 28,
              color: context.colors.textPrimary),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.createExamStep2),
        ),
        title: Row(
          children: [
            Text('Create Exam', style: context.ts.h4),
            const SizedBox(width: AppSpacing.md),
            const Spacer(),
            ExamStepIndicator(
                current: 3,
                total: 3),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(AppSpacing.screenPadding, AppSpacing.md,
            AppSpacing.screenPadding, AppSpacing.xl),
        color: context.colors.background,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed:
                    _isSaving ? null : () => context.go(AppRoutes.createExamStep2),
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.colors.background,
                  foregroundColor: context.colors.primary,
                  side: BorderSide(color: context.colors.border),
                  minimumSize: const Size(
                      double.infinity, AppSpacing.buttonHeightLarge),
                  shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonRadius),
                ),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _publish ? context.colors.success : context.colors.primary,
                  foregroundColor: context.colors.textInverse,
                  minimumSize: const Size(
                      double.infinity, AppSpacing.buttonHeightLarge),
                  shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonRadius),
                ),
                child: _isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: context.colors.textInverse))
                    : Text(
                        _publish ? 'Publish Exam' : 'Save as Draft',
                        style: context.ts.button),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text('Review & Publish',
              style: context.ts.bodyLarge
                  .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: AppSpacing.sm),
          Text('Review your exam details before publishing.',
              style: context.ts.bodyMedium
                  .copyWith(color: context.colors.textSecondary)),
          const SizedBox(height: AppSpacing.xl),

          // Summary card
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: AppRadius.lgRadius,
              border: Border.all(color: context.colors.border),
            ),
            child: Column(
              children: [
                ReviewRow(
                    label: 'Title', value: draft.title),
                Divider(color: context.colors.border, height: 1, thickness: 0.5),
                ReviewRow(
                    label: 'Description',
                    value: draft.description),
                Divider(color: context.colors.border, height: 1, thickness: 0.5),
                ReviewRow(
                    label: 'Duration',
                    value: '${draft.durationMinutes} minutes'),
                Divider(color: context.colors.border, height: 1, thickness: 0.5),
                ReviewRow(
                    label: 'Marks per Question',
                    value: '${draft.marksPerQuestion}'),
                Divider(color: context.colors.border, height: 1, thickness: 0.5),
                ReviewRow(
                    label: 'Total Marks',
                    value:
                        '$totalMarks (${draft.marksPerQuestion} × ${draft.questions.length} questions)'),
                Divider(color: context.colors.border, height: 1, thickness: 0.5),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Questions card
          InkWell(
            onTap: () => _showQuestionsSheet(context, draft.questions),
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
                            .copyWith(
                                color: context.colors.primary,
                                fontWeight: FontWeight.w600)),
                  ),
                  Text('${draft.questions.length} total',
                      style: context.ts.labelSmall
                          .copyWith(color: context.colors.textSecondary)),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(Icons.chevron_right, size: 18, color: context.colors.textSecondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Publish toggle
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: AppRadius.lgRadius,
              border: Border.all(color: context.colors.border),
            ),
            child: Row(
              children: [
                Icon(Icons.public_outlined,
                    color: _publish
                        ? context.colors.success
                        : context.colors.textSecondary,
                    size: 22),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Publish immediately',
                          style: context.ts.bodyMedium),
                      Text(
                        _publish
                            ? 'Students can see and attempt this exam.'
                            : 'Saved as draft. Publish later.',
                        style: context.ts.bodySmall
                            .copyWith(color: context.colors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _publish,
                  onChanged:
                      _isSaving ? null : (val) => setState(() => _publish = val),
                  activeThumbColor: context.colors.success,
                  activeTrackColor:
                      context.colors.success.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

