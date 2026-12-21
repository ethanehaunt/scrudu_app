import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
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
  const _ResultReleaseSelector();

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel('Result Visibility'),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _ModeChip(
                label: 'Immediate',
                icon: Icons.visibility_outlined,
                selected: !isScheduled,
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
                    color: context.colors.border),
                borderRadius: AppRadius.smRadius,
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 16, color: context.colors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    draft.resultReleasedAt != null
                        ? _fmt(draft.resultReleasedAt!)
                        : 'Set release date & time',
                    style: context.ts.bodySmall.copyWith(
                      color: draft.resultReleasedAt != null
                          ? context.colors.primary
                          : context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Students see a "pending" screen until this date.',
            style: context.ts.labelSmall
                .copyWith(color: context.colors.textSecondary),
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
  final VoidCallback onTap;
  const _ModeChip(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm, horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? context.colors.primary.withValues(alpha: 0.1) : Colors.transparent,
          border: Border.all(
              color: selected ? context.colors.primary : context.colors.border, width: selected ? 1.5 : 1),
          borderRadius: AppRadius.smRadius,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15,
                color: selected ? context.colors.primary
                    : (context.colors.textSecondary)),
            const SizedBox(width: 6),
            Text(label,
                style: context.ts.bodySmall.copyWith(
                  color: selected ? context.colors.primary : null,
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
  const _ClassSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesListProvider);
    final draft = ref.watch(createExamDraftProvider);

    if (classes.isEmpty) return const SizedBox.shrink();

    final selected = classes.where((c) => c.id == draft.classId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel('Scope to Class (optional)'),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String?>(
          value: draft.classId,
          decoration: const InputDecoration(hintText: 'All students (no class)'),
          style: context.ts.bodyMedium,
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
            style: context.ts.bodySmall.copyWith(
              color: context.colors.textSecondary,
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
              : context.go(widget.from == 'dashboard'
                  ? AppRoutes.teacherDashboard
                  : AppRoutes.teacherExams),
        ),
        title: Row(
          children: [
            Text('Create Exam', style: context.ts.h4),
            const SizedBox(width: AppSpacing.md),
            const Spacer(),
            ExamStepIndicator(
                current: 1,
                total: 3),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(AppSpacing.screenPadding, AppSpacing.md,
            AppSpacing.screenPadding, AppSpacing.xl),
        color: context.colors.background,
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
              backgroundColor: context.colors.primary,
              foregroundColor: context.colors.textInverse,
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
                style: context.ts.bodyLarge
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: AppSpacing.xl),

            FormLabel('Exam Title'),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _titleCtrl,
              style: context.ts.bodyMedium,
              decoration: const InputDecoration(
                  hintText: 'e.g. Math Mid-Term Exam'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
            ),
            const SizedBox(height: AppSpacing.xl),

            FormLabel('Description'),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _descCtrl,
              style: context.ts.bodyMedium,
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
                      FormLabel('Duration (mins)'),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _durationCtrl,
                        style: context.ts.bodyMedium,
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
                      FormLabel('Marks per Question'),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: _marksCtrl,
                        style: context.ts.bodyMedium,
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

            FormLabel('Pass Threshold (%)'),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _passThresholdCtrl,
              style: context.ts.bodyMedium,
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

            FormLabel('Questions per Attempt (optional)'),
            const SizedBox(height: AppSpacing.sm),
            TextFormField(
              controller: _poolSizeCtrl,
              style: context.ts.bodyMedium,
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

            _ResultReleaseSelector(),
            const SizedBox(height: AppSpacing.xl),

            _ClassSelector(),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

