import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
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

// ── Result Release Selector ───────────────────────────────────────────────

class _ResultReleaseSelector extends ConsumerWidget {
  final bool isDark;
  const _ResultReleaseSelector({required this.isDark});

  String _fmt(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}  '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(createExamDraftProvider);
    final isScheduled = draft.resultReleaseMode == 'scheduled';
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel('Result Visibility', isDark: isDark),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _ModeChip(
                label: 'Immediate',
                icon: Icons.visibility_outlined,
                selected: !isScheduled,
                isDark: isDark,
                onTap: () => ref.read(createExamDraftProvider.notifier).update(
                      (d) => d.copyWith(
                          resultReleaseMode: 'immediate',
                          clearResultReleasedAt: true),
                    ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _ModeChip(
                label: 'Scheduled',
                icon: Icons.schedule_outlined,
                selected: isScheduled,
                isDark: isDark,
                onTap: () => ref.read(createExamDraftProvider.notifier).update(
                      (d) => d.copyWith(resultReleaseMode: 'scheduled'),
                    ),
              ),
            ),
          ],
        ),
        if (isScheduled) ...[
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
            onTap: () async {
              final now = DateTime.now();
              final date = await showDatePicker(
                context: context,
                initialDate: draft.resultReleasedAt ?? now,
                firstDate: now,
                lastDate: now.add(const Duration(days: 365)),
              );
              if (date == null || !context.mounted) return;
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(draft.resultReleasedAt ?? now),
              );
              if (time == null) return;
              final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
              ref.read(createExamDraftProvider.notifier).update(
                    (d) => d.copyWith(resultReleasedAt: dt),
                  );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight),
                borderRadius: AppRadius.smRadius,
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 16, color: primaryColor),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    draft.resultReleasedAt != null
                        ? _fmt(draft.resultReleasedAt!)
                        : 'Set release date & time',
                    style: AppTextStyles.bodySmall(isDark: isDark).copyWith(
                      color: draft.resultReleasedAt != null
                          ? primaryColor
                          : textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Students see a "pending" screen until this date.',
            style: AppTextStyles.labelSmall(isDark: isDark)
                .copyWith(color: textSecondary),
          ),
        ],
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;
  const _ModeChip(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.isDark,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm, horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? primaryColor.withValues(alpha: 0.1) : Colors.transparent,
          border: Border.all(
              color: selected ? primaryColor : borderColor, width: selected ? 1.5 : 1),
          borderRadius: AppRadius.smRadius,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15,
                color: selected ? primaryColor
                    : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)),
            const SizedBox(width: 6),
            Text(label,
                style: AppTextStyles.bodySmall(isDark: isDark).copyWith(
                  color: selected ? primaryColor : null,
                  fontWeight: selected ? FontWeight.w600 : null,
                )),
          ],
        ),
      ),
    );
  }
}

// ── Class Scope Selector ──────────────────────────────────────────────────

class _ClassSelector extends ConsumerWidget {
  final bool isDark;
  const _ClassSelector({required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesListProvider);
    final draft = ref.watch(createExamDraftProvider);

    if (classes.isEmpty) return const SizedBox.shrink();

    final selected = classes.where((c) => c.id == draft.classId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel('Scope to Class (optional)', isDark: isDark),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String?>(
          value: draft.classId,
          decoration: const InputDecoration(hintText: 'All students (no class)'),
          style: AppTextStyles.bodyMedium(isDark: isDark),
          items: [
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('All students (no class)'),
            ),
            ...classes.map((c) => DropdownMenuItem<String?>(
                  value: c.id,
                  child: Text(c.name),
                )),
          ],
          onChanged: (value) {
            ref.read(createExamDraftProvider.notifier).update(
                  (d) => value == null
                      ? d.copyWith(clearClassId: true)
                      : d.copyWith(classId: value),
                );
          },
        ),
        if (selected != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${selected.memberCount} members',
            style: AppTextStyles.bodySmall(isDark: isDark).copyWith(
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ],
    );
  }
}

class _CreateExamStep1ScreenState extends ConsumerState<CreateExamStep1Screen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _marksCtrl;
  late final TextEditingController _passThresholdCtrl;
  late final TextEditingController _poolSizeCtrl;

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
    _passThresholdCtrl =
        TextEditingController(text: '${draft.passThreshold}');
    _poolSizeCtrl = TextEditingController(
        text: draft.questionPoolSize != null ? '${draft.questionPoolSize}' : '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _durationCtrl.dispose();
    _marksCtrl.dispose();
    _passThresholdCtrl.dispose();
    _poolSizeCtrl.dispose();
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
                final poolSize = int.tryParse(_poolSizeCtrl.text.trim());
                ref.read(createExamDraftProvider.notifier).update((d) =>
                    d.copyWith(
                      title: _titleCtrl.text.trim(),
                      description: _descCtrl.text.trim(),
                      durationMinutes:
                          int.tryParse(_durationCtrl.text) ?? 30,
                      marksPerQuestion:
                          int.tryParse(_marksCtrl.text) ?? 2,
                      passThreshold:
                          int.tryParse(_passThresholdCtrl.text) ?? 70,
                      questionPoolSize: poolSize,
                      clearQuestionPoolSize: poolSize == null,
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

            FormLabel('Pass Threshold (%)', isDark: isDark),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _passThresholdCtrl,
              style: AppTextStyles.bodyMedium(isDark: isDark),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '70'),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n < 1 || n > 100) {
                  return 'Enter a value between 1–100';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xl),

            FormLabel('Questions per Attempt (optional)', isDark: isDark),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _poolSizeCtrl,
              style: AppTextStyles.bodyMedium(isDark: isDark),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  hintText: 'Leave blank to show all questions'),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                final n = int.tryParse(v.trim());
                if (n == null || n < 1) return 'Enter a valid number';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xl),

            _ResultReleaseSelector(isDark: isDark),
            const SizedBox(height: AppSpacing.xl),

            _ClassSelector(isDark: isDark),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

