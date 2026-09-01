import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/exam_step_indicator.dart';
import '../../../shared/widgets/form_label.dart';
import '../providers/create_exam_provider.dart';

class CreateExamStep1Screen extends ConsumerStatefulWidget {
  final String from;
  const CreateExamStep1Screen({super.key, this.from = 'exams'});

  @override
  ConsumerState<CreateExamStep1Screen> createState() =>
      _CreateExamStep1ScreenState();
}

class _CreateExamStep1ScreenState extends ConsumerState<CreateExamStep1Screen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _marksCtrl;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(createExamDraftProvider);
    _titleCtrl = TextEditingController(text: draft.title);
    _descCtrl = TextEditingController(text: draft.description);
    _durationCtrl =
        TextEditingController(text: '${draft.durationMinutes}');
    _marksCtrl =
        TextEditingController(text: '${draft.marksPerQuestion}');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _durationCtrl.dispose();
    _marksCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final bgColor =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;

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
              : context.go(widget.from == 'dashboard'
                  ? AppRoutes.teacherDashboard
                  : AppRoutes.teacherExams),
        ),
        title: Row(
          children: [
            Text('Create Exam', style: AppTextStyles.h4(isDark: isDark)),
            const SizedBox(width: AppSpacing.md),
            const Spacer(),
            ExamStepIndicator(
                current: 1,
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
        child: SizedBox(
          width: double.infinity,
          height: AppSpacing.buttonHeightLarge,
          child: ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                ref.read(createExamDraftProvider.notifier).update((d) =>
                    d.copyWith(
                      title: _titleCtrl.text.trim(),
                      description: _descCtrl.text.trim(),
                      durationMinutes:
                          int.tryParse(_durationCtrl.text) ?? 30,
                      marksPerQuestion:
                          int.tryParse(_marksCtrl.text) ?? 2,
                    ));
                context.go(AppRoutes.createExamStep2);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: AppColors.textInverseLight,
              shape: RoundedRectangleBorder(
                  borderRadius: AppRadius.buttonRadius),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Next: Add Questions'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward, size: 18),
              ],
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            Text('Basic Information',
                style: AppTextStyles.bodyLarge(isDark: isDark)
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: AppSpacing.xl),

            FormLabel('Exam Title', isDark: isDark),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _titleCtrl,
              style: AppTextStyles.bodyMedium(isDark: isDark),
              decoration: const InputDecoration(
                  hintText: 'e.g. Math Mid-Term Exam'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
            ),
            const SizedBox(height: AppSpacing.xl),

            FormLabel('Description', isDark: isDark),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _descCtrl,
              style: AppTextStyles.bodyMedium(isDark: isDark),
              maxLines: 3,
              decoration: const InputDecoration(
                  hintText: 'What topics does this exam cover?'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty)
                      ? 'Description is required'
                      : null,
            ),
            const SizedBox(height: AppSpacing.xl),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FormLabel('Duration (mins)', isDark: isDark),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _durationCtrl,
                        style: AppTextStyles.bodyMedium(isDark: isDark),
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(hintText: '30'),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 1) {
                            return 'Enter valid mins';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FormLabel('Marks per Question', isDark: isDark),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _marksCtrl,
                        style: AppTextStyles.bodyMedium(isDark: isDark),
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(hintText: '2'),
                        validator: (v) {
                          final n = int.tryParse(v ?? '');
                          if (n == null || n < 1) {
                            return 'Enter valid marks';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

