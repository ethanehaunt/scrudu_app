import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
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
      List<QuestionDraftModel> questions,
      bool isDark,
      Color primaryColor,
      Color textSecondary,
      Color surfaceColor,
      Color borderColor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: surfaceColor,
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
                  color: borderColor, borderRadius: AppRadius.fullRadius),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                  AppSpacing.lg, AppSpacing.screenPadding, AppSpacing.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Questions',
                      style: AppTextStyles.bodyLarge(isDark: isDark)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text('${questions.length} total',
                      style: AppTextStyles.labelSmall(isDark: isDark)
                          .copyWith(color: textSecondary)),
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
                      color: isDark
                          ? AppColors.backgroundDark
                          : AppColors.backgroundLight,
                      borderRadius: AppRadius.smRadius,
                      border: Border.all(color: borderColor),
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
                              color: primaryColor.withValues(alpha: 0.1),
                              shape: BoxShape.circle),
                          child: Center(
                            child: Text('${i + 1}',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: primaryColor)),
                          ),
                        ),
                        title: Text(q.text,
                            style: AppTextStyles.bodySmall(isDark: isDark),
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
                                    ? AppColors.successLight
                                    : textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(e.value,
                                    style:
                                        AppTextStyles.bodySmall(isDark: isDark)
                                            .copyWith(
                                                color: isCorrect
                                                    ? AppColors.successLight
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
    final isDark = context.isDarkMode;
    final bgColor =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final draft = ref.watch(createExamDraftProvider);
    final totalMarks =
        draft.questions.fold(0, (s, q) => s + q.marks);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left,
              size: 28,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.createExamStep2),
        ),
        title: Row(
          children: [
            Text('Create Exam', style: AppTextStyles.h4(isDark: isDark)),
            const SizedBox(width: AppSpacing.md),
            const Spacer(),
            ExamStepIndicator(
                current: 3,
                total: 3,
                isDark: isDark,
                primaryColor: primaryColor),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(AppSpacing.screenPadding, AppSpacing.md,
            AppSpacing.screenPadding, AppSpacing.xl),
        color: bgColor,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed:
                    _isSaving ? null : () => context.go(AppRoutes.createExamStep2),
                style: OutlinedButton.styleFrom(
                  backgroundColor: bgColor,
                  foregroundColor: primaryColor,
                  side: BorderSide(color: borderColor),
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
                      _publish ? AppColors.successLight : primaryColor,
                  foregroundColor: AppColors.textInverseLight,
                  minimumSize: const Size(
                      double.infinity, AppSpacing.buttonHeightLarge),
                  shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonRadius),
                ),
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textInverseLight))
                    : Text(
                        _publish ? 'Publish Exam' : 'Save as Draft',
                        style: AppTextStyles.button()),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text('Review & Publish',
              style: AppTextStyles.bodyLarge(isDark: isDark)
                  .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: AppSpacing.sm),
          Text('Review your exam details before publishing.',
              style: AppTextStyles.bodyMedium(isDark: isDark)
                  .copyWith(color: textSecondary)),
          const SizedBox(height: AppSpacing.xl),

          // Summary card
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: AppRadius.lgRadius,
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                ReviewRow(
                    label: 'Title', value: draft.title, isDark: isDark),
                Divider(color: borderColor, height: 1, thickness: 0.5),
                ReviewRow(
                    label: 'Description',
                    value: draft.description,
                    isDark: isDark),
                Divider(color: borderColor, height: 1, thickness: 0.5),
                ReviewRow(
                    label: 'Duration',
                    value: '${draft.durationMinutes} minutes',
                    isDark: isDark),
                Divider(color: borderColor, height: 1, thickness: 0.5),
                ReviewRow(
                    label: 'Marks per Question',
                    value: '${draft.marksPerQuestion}',
                    isDark: isDark),
                Divider(color: borderColor, height: 1, thickness: 0.5),
                ReviewRow(
                    label: 'Total Marks',
                    value:
                        '$totalMarks (${draft.marksPerQuestion} × ${draft.questions.length} questions)',
                    isDark: isDark),
                Divider(color: borderColor, height: 1, thickness: 0.5),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Questions card
          InkWell(
            onTap: () => _showQuestionsSheet(context, draft.questions, isDark,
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
                            .copyWith(
                                color: primaryColor,
                                fontWeight: FontWeight.w600)),
                  ),
                  Text('${draft.questions.length} total',
                      style: AppTextStyles.labelSmall(isDark: isDark)
                          .copyWith(color: textSecondary)),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(Icons.chevron_right, size: 18, color: textSecondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Publish toggle
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: AppRadius.lgRadius,
              border: Border.all(color: borderColor),
            ),
            child: Row(
              children: [
                Icon(Icons.public_outlined,
                    color: _publish
                        ? AppColors.successLight
                        : textSecondary,
                    size: 22),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Publish immediately',
                          style: AppTextStyles.bodyMedium(isDark: isDark)),
                      Text(
                        _publish
                            ? 'Students can see and attempt this exam.'
                            : 'Saved as draft. Publish later.',
                        style: AppTextStyles.bodySmall(isDark: isDark)
                            .copyWith(color: textSecondary),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _publish,
                  onChanged:
                      _isSaving ? null : (val) => setState(() => _publish = val),
                  activeThumbColor: AppColors.successLight,
                  activeTrackColor:
                      AppColors.successLight.withValues(alpha: 0.4),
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

