import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/exam_step_indicator.dart';
import '../../../shared/widgets/form_label.dart';
import '../../../shared/widgets/review_row.dart';
import '../../../shared/widgets/question_card.dart';
import '../../../shared/models/exam_model.dart';
import '../../../shared/widgets/status_badge.dart';

class EditExamScreen extends ConsumerStatefulWidget {
  final String examId;
  const EditExamScreen({super.key, required this.examId});

  @override
  ConsumerState<EditExamScreen> createState() => _EditExamScreenState();
}

class _EditExamScreenState extends ConsumerState<EditExamScreen> {
  int _step = 1;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _durationCtrl;
  late final TextEditingController _marksCtrl;
  late List<QuestionDraft> _questions;
  late bool _publish;
  late bool _shuffle;
  late int _maxAttempts;
  DateTime? _scheduledStart;
  DateTime? _scheduledEnd;
  late final TextEditingController _negMarksCtrl;
  late final TextEditingController _passThresholdCtrl;
  late final TextEditingController _poolSizeCtrl;
  String? _classId;
  int? _questionPoolSize;
  String _resultReleaseMode = 'immediate';
  DateTime? _resultReleasedAt;
  bool _isSaving = false;
  bool _initialized = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _durationCtrl.dispose();
    _marksCtrl.dispose();
    _negMarksCtrl.dispose();
    _passThresholdCtrl.dispose();
    _poolSizeCtrl.dispose();
    super.dispose();
  }

  void _init(ExamModel exam) {
    if (_initialized) return;
    _titleCtrl = TextEditingController(text: exam.title);
    _descCtrl = TextEditingController(text: exam.description);
    _durationCtrl = TextEditingController(text: '${exam.durationMinutes}');
    _marksCtrl = TextEditingController(
        text: exam.questions.isNotEmpty ? '${exam.questions.first.marks}' : '2');
    _publish = exam.status == ExamStatus.published;
    _shuffle = exam.shuffleQuestions;
    _maxAttempts = exam.maxAttempts;
    _scheduledStart = exam.scheduledStart;
    _scheduledEnd = exam.scheduledEnd;
    _negMarksCtrl = TextEditingController(
        text: exam.negativeMarksPerWrong > 0 ? '${exam.negativeMarksPerWrong}' : '');
    _passThresholdCtrl = TextEditingController(text: '${exam.passThreshold}');
    _classId = exam.classId;
    _questionPoolSize = exam.questionPoolSize;
    _resultReleaseMode = exam.resultReleaseMode;
    _resultReleasedAt = exam.resultReleasedAt;
    _poolSizeCtrl = TextEditingController(
        text: exam.questionPoolSize != null ? '${exam.questionPoolSize}' : '');
    _questions = exam.questions.map((q) {
      final draft = QuestionDraft();
      draft.textCtrl.text = q.text;
      for (var i = 0; i < q.options.length && i < 4; i++) {
        draft.optionCtrls[i].text = q.options[i].text;
        if (q.options[i].isCorrect) draft.correctIndex = i;
      }
      return draft;
    }).toList();
    if (_questions.isEmpty) _questions = [QuestionDraft()];
    _initialized = true;
  }

  void _showQuestionsSheet(BuildContext context) {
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
              width: 40, height: 4,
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
                  Text('${_questions.length} total',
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
                itemCount: _questions.length,
                itemBuilder: (_, i) {
                  final q = _questions[i];
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: context.colors.background,
                      borderRadius: AppRadius.smRadius,
                      border: Border.all(color: context.colors.border),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                        childrenPadding: EdgeInsets.zero,
                        leading: Container(
                          width: 24, height: 24,
                          decoration: BoxDecoration(
                              color: context.colors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle),
                          child: Center(
                            child: Text('${i + 1}',
                                style: TextStyle(fontSize: 11,
                                    fontWeight: FontWeight.w700, color: context.colors.primary)),
                          ),
                        ),
                        title: Text(
                            q.textCtrl.text.isEmpty ? 'Question ${i + 1}' : q.textCtrl.text,
                            style: context.ts.bodySmall,
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                        children: q.optionCtrls.asMap().entries.map<Widget>((e) {
                          final isCorrect = e.key == q.correctIndex;
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md + 24 + AppSpacing.md,
                                0, AppSpacing.md, AppSpacing.sm),
                            child: Row(children: [
                              Icon(
                                isCorrect
                                    ? Icons.check_circle_outline
                                    : Icons.radio_button_unchecked,
                                size: 14,
                                color: isCorrect ? context.colors.success : context.colors.textSecondary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                    e.value.text.isEmpty
                                        ? 'Option ${String.fromCharCode(65 + e.key)}'
                                        : e.value.text,
                                    style: context.ts.bodySmall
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
    final exams = ref.watch(examsListProvider);
    final exam = exams.where((e) => e.id == widget.examId).firstOrNull;


    if (exam == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Exam not found',
            style: context.ts.bodyLarge)),
      );
    }

    _init(exam);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, size: 28,
              color: context.colors.textPrimary),
          onPressed: () {
            if (_step > 1) {
              setState(() => _step--);
            } else {
              context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.teacherExamDetailsPath(widget.examId));
            }
          },
        ),
        title: Row(
          children: [
            Text('Edit Exam', style: context.ts.h4),
            const Spacer(),
            ExamStepIndicator(
                current: _step, total: 3),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(AppSpacing.screenPadding, AppSpacing.md,
            AppSpacing.screenPadding, AppSpacing.xl),
        color: context.colors.background,
        child: Row(
          children: [
            if (_step > 1) ...[
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _step--),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: context.colors.background,
                    foregroundColor: context.colors.primary,
                    side: BorderSide(color: context.colors.border),
                    minimumSize: const Size(double.infinity, AppSpacing.buttonHeightLarge),
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                  ),
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
            ],
            Expanded(
              child: _step < 3
                  ? ElevatedButton(
                      onPressed: () {
                        if (_step == 1 && !_formKey.currentState!.validate()) return;
                        setState(() => _step++);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.colors.primary,
                        foregroundColor: context.colors.textInverse,
                        minimumSize: const Size(double.infinity, AppSpacing.buttonHeightLarge),
                        shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(_step == 1 ? 'Next: Questions' : 'Next: Review'),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 18),
                        ],
                      ),
                    )
                  : ElevatedButton(
                      onPressed: _isSaving
                          ? null
                          : () async {
                              setState(() => _isSaving = true);
                              final router = GoRouter.of(context);
                              final messenger = ScaffoldMessenger.of(context);
                              try {
                                final marksPerQ = int.tryParse(_marksCtrl.text) ?? 2;
                                final questions = _questions.map((q) => {
                                  'text': q.textCtrl.text.trim(),
                                  'marks': marksPerQ,
                                  'options': q.optionCtrls.asMap().entries.map((e) => {
                                    'text': e.value.text.trim(),
                                    'isCorrect': e.key == q.correctIndex,
                                  }).toList(),
                                }).toList();
                                final updated = await ref
                                    .read(supabaseServiceProvider)
                                    .updateExam(
                                      examId: widget.examId,
                                      title: _titleCtrl.text.trim(),
                                      description: _descCtrl.text.trim(),
                                      durationMinutes: int.tryParse(_durationCtrl.text) ?? 30,
                                      status: _publish
                                          ? ExamStatus.published
                                          : ExamStatus.draft,
                                      questions: questions,
                                      shuffleQuestions: _shuffle,
                                      maxAttempts: _maxAttempts,
                                      negativeMarksPerWrong: double.tryParse(_negMarksCtrl.text) ?? 0,
                                      scheduledStart: _scheduledStart,
                                      scheduledEnd: _scheduledEnd,
                                      passThreshold: int.tryParse(_passThresholdCtrl.text) ?? 70,
                                      classId: _classId,
                                      clearClassId: _classId == null,
                                      questionPoolSize: _questionPoolSize,
                                      clearQuestionPoolSize: _questionPoolSize == null,
                                      resultReleaseMode: _resultReleaseMode,
                                      resultReleasedAt: _resultReleasedAt,
                                      clearResultReleasedAt: _resultReleasedAt == null,
                                    );
                                ref.read(examsProvider.notifier).replaceExam(updated);
                                if (mounted) {
                                  if (router.canPop()) {
                                    router.pop();
                                  } else {
                                    router.go(AppRoutes.teacherExamDetailsPath(widget.examId));
                                  }
                                }
                              } catch (e) {
                                if (mounted) {
                                  setState(() => _isSaving = false);
                                  messenger.showSnackBar(
                                    SnackBar(content: Text('Save failed: $e'),
                                        behavior: SnackBarBehavior.floating),
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.colors.primary,
                        foregroundColor: context.colors.textInverse,
                        minimumSize: const Size(double.infinity, AppSpacing.buttonHeightLarge),
                        shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                      ),
                      child: _isSaving
                          ? SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: context.colors.textInverse))
                          : Text('Save Changes', style: context.ts.button),
                    ),
            ),
          ],
        ),
      ),
      body: _step == 1
          ? _buildStep1()
          : _step == 2
              ? _buildStep2()
              : _buildStep3(),
    );
  }

  // ── Step 1: Basic Info ─────────────────────────────────────────────────────

  Widget _buildStep1() {
    return Form(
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
            decoration: const InputDecoration(hintText: 'e.g. Math Mid-Term Exam'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
          ),
          const SizedBox(height: AppSpacing.xl),

          FormLabel('Description'),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _descCtrl,
            style: context.ts.bodyMedium,
            maxLines: 3,
            decoration: const InputDecoration(hintText: 'What topics does this exam cover?'),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Description is required' : null,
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
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n < 1) ? 'Enter valid mins' : null;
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
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n < 1) ? 'Enter valid marks' : null;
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
              if (n == null || n < 1 || n > 100) return 'Enter a value between 1–100';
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
            onChanged: (v) {
              final n = int.tryParse(v.trim());
              setState(() => _questionPoolSize = n);
            },
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              final n = int.tryParse(v.trim());
              if (n == null || n < 1) return 'Enter a valid number';
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.xl),

          _EditResultReleaseSelector(
            releaseMode: _resultReleaseMode,
            releasedAt: _resultReleasedAt,
            onModeChanged: (mode) => setState(() {
              _resultReleaseMode = mode;
              if (mode == 'immediate') _resultReleasedAt = null;
            }),
            onDateChanged: (dt) => setState(() => _resultReleasedAt = dt),
          ),
          const SizedBox(height: AppSpacing.xl),

          _EditClassSelector(
            selectedClassId: _classId,
            onChanged: (val) => setState(() => _classId = val),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }

  // ── Step 2: Questions ──────────────────────────────────────────────────────

  Widget _buildStep2() {
    return Column(
      children: [
        // Pinned header
        Container(
          color: context.colors.background,
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
              AppSpacing.md, AppSpacing.screenPadding, AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Questions (${_questions.length})',
                      style: context.ts.bodyLarge
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  Row(
                    children: [
                      // Publish / Draft chip
                      GestureDetector(
                        onTap: () => setState(() => _publish = !_publish),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm, vertical: 4),
                          decoration: BoxDecoration(
                            color: _publish
                                ? context.colors.success.withValues(alpha: 0.12)
                                : context.colors.warning.withValues(alpha: 0.12),
                            borderRadius: AppRadius.fullRadius,
                            border: Border.all(
                              color: _publish
                                  ? context.colors.success.withValues(alpha: 0.5)
                                  : context.colors.warning.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _publish
                                    ? Icons.public_outlined
                                    : Icons.edit_note_outlined,
                                size: 13,
                                color: _publish
                                    ? context.colors.success
                                    : context.colors.warning,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _publish ? 'Live' : 'Draft',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _publish
                                      ? context.colors.success
                                      : context.colors.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _questions.add(QuestionDraft())),
                        icon: Icon(Icons.add, size: 16, color: context.colors.primary),
                        label: Text('Add',
                            style: TextStyle(color: context.colors.primary, fontSize: 13)),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              // Shuffle Questions toggle
              Row(
                children: [
                  Text('Shuffle Questions',
                      style: context.ts.bodySmall),
                  const Spacer(),
                  Switch(
                    value: _shuffle,
                    onChanged: (val) => setState(() => _shuffle = val),
                    activeThumbColor: context.colors.primary,
                    activeTrackColor: context.colors.primary.withValues(alpha: 0.4),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ],
              ),
              // Max Attempts selector
              Row(
                children: [
                  Text('Max Attempts',
                      style: context.ts.bodySmall),
                  const Spacer(),
                  DropdownButton<int>(
                    value: _maxAttempts,
                    underline: const SizedBox.shrink(),
                    style: context.ts.bodySmall
                        .copyWith(color: context.colors.primary),
                    dropdownColor:
                        context.colors.surface,
                    items: const [
                      DropdownMenuItem(value: 0, child: Text('Unlimited')),
                      DropdownMenuItem(value: 1, child: Text('1')),
                      DropdownMenuItem(value: 2, child: Text('2')),
                      DropdownMenuItem(value: 3, child: Text('3')),
                    ],
                    onChanged: (val) {
                      if (val == null) return;
                      setState(() => _maxAttempts = val);
                    },
                  ),
                ],
              ),
              // Negative Marks
              Row(
                children: [
                  Text('Negative Marks / Wrong',
                      style: context.ts.bodySmall),
                  const Spacer(),
                  SizedBox(
                    width: 70,
                    child: TextField(
                      controller: _negMarksCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: context.ts.bodySmall
                          .copyWith(color: context.colors.primary),
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: context.ts.bodySmall,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.smRadius,
                          borderSide: BorderSide(color: context.colors.border),
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              // Start Window
              _EditScheduleRow(
                label: 'Start Window',
                value: _scheduledStart,
                onTap: () async {
                  final now = DateTime.now();
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _scheduledStart ?? now,
                    firstDate: now.subtract(const Duration(days: 1)),
                    lastDate: now.add(const Duration(days: 365)),
                  );
                  if (date == null || !context.mounted) return;
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_scheduledStart ?? now),
                  );
                  if (time == null) return;
                  setState(() => _scheduledStart = DateTime(
                      date.year, date.month, date.day, time.hour, time.minute));
                },
                onClear: () => setState(() => _scheduledStart = null),
              ),
              // End Window
              _EditScheduleRow(
                label: 'End Window',
                value: _scheduledEnd,
                onTap: () async {
                  final now = DateTime.now();
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _scheduledEnd ?? now,
                    firstDate: now.subtract(const Duration(days: 1)),
                    lastDate: now.add(const Duration(days: 365)),
                  );
                  if (date == null || !context.mounted) return;
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_scheduledEnd ?? now),
                  );
                  if (time == null) return;
                  setState(() => _scheduledEnd = DateTime(
                      date.year, date.month, date.day, time.hour, time.minute));
                },
                onClear: () => setState(() => _scheduledEnd = null),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                AppSpacing.sm, AppSpacing.screenPadding, AppSpacing.screenPadding),
            children: [
              ..._questions.asMap().entries.map((entry) {
                final i = entry.key;
                final q = entry.value;
                return QuestionCard(
                  index: i,
                  draft: q,
                  onRemove: _questions.length > 1
                      ? () => setState(() => _questions.removeAt(i))
                      : null,
                  onChanged: () => setState(() {}),
                );
              }),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ],
    );
  }

  // ── Step 3: Review ─────────────────────────────────────────────────────────

  Widget _buildStep3() {
    final marksPerQ = int.tryParse(_marksCtrl.text) ?? 0;
    final total = marksPerQ * _questions.length;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        Text('Review & Save',
            style: context.ts.bodyLarge
                .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: AppSpacing.sm),
        Text('Review your changes before saving.',
            style: context.ts.bodyMedium
                .copyWith(color: context.colors.textSecondary)),
        const SizedBox(height: AppSpacing.xl),

        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.colors.surface,
            borderRadius: AppRadius.lgRadius,
            border: Border.all(color: context.colors.border),
          ),
          child: Column(
            children: [
              ReviewRow(label: 'Title', value: _titleCtrl.text),
              Divider(color: context.colors.border, height: 1),
              ReviewRow(label: 'Description', value: _descCtrl.text),
              Divider(color: context.colors.border, height: 1),
              ReviewRow(label: 'Duration', value: '${_durationCtrl.text} minutes'),
              Divider(color: context.colors.border, height: 1),
              ReviewRow(label: 'Marks per Question', value: _marksCtrl.text),
              Divider(color: context.colors.border, height: 1),
              ReviewRow(
                  label: 'Total Marks',
                  value: '$total ($marksPerQ × ${_questions.length} questions)'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),

        InkWell(
          onTap: () => _showQuestionsSheet(context),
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
                          .copyWith(color: context.colors.primary, fontWeight: FontWeight.w600)),
                ),
                Text('${_questions.length} total',
                    style: context.ts.labelSmall
                        .copyWith(color: context.colors.textSecondary)),
                const SizedBox(width: AppSpacing.xs),
                Icon(Icons.chevron_right, size: 18, color: context.colors.textSecondary),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

// ── Edit Result Release Selector ──────────────────────────────────────────────

class _EditResultReleaseSelector extends StatelessWidget {
  final String releaseMode;
  final DateTime? releasedAt;
  final ValueChanged<String> onModeChanged;
  final ValueChanged<DateTime> onDateChanged;

  const _EditResultReleaseSelector({
    required this.releaseMode,
    required this.releasedAt,
    required this.onModeChanged,
    required this.onDateChanged,
  });

  String _fmt(DateTime dt) =>
      '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}  '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
final isScheduled = releaseMode == 'scheduled';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel('Result Visibility'),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _Chip(
                label: 'Immediate',
                icon: Icons.visibility_outlined,
                selected: !isScheduled,
                onTap: () => onModeChanged('immediate'),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _Chip(
                label: 'Scheduled',
                icon: Icons.schedule_outlined,
                selected: isScheduled,
                onTap: () => onModeChanged('scheduled'),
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
                initialDate: releasedAt ?? now,
                firstDate: now,
                lastDate: now.add(const Duration(days: 365)),
              );
              if (date == null || !context.mounted) return;
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(releasedAt ?? now),
              );
              if (time == null) return;
              onDateChanged(DateTime(
                  date.year, date.month, date.day, time.hour, time.minute));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                border: Border.all(color: context.colors.border),
                borderRadius: AppRadius.smRadius,
              ),
              child: Row(children: [
                Icon(Icons.calendar_today_outlined,
                    size: 16, color: context.colors.primary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  releasedAt != null
                      ? _fmt(releasedAt!)
                      : 'Set release date & time',
                  style: context.ts.bodySmall.copyWith(
                    color: releasedAt != null ? context.colors.primary : context.colors.textSecondary,
                  ),
                ),
              ]),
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

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _Chip(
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
              color: selected ? context.colors.primary : context.colors.border,
              width: selected ? 1.5 : 1),
          borderRadius: AppRadius.smRadius,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 15,
                color: selected
                    ? context.colors.primary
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

// ── Edit Class Selector ───────────────────────────────────────────────────────

class _EditClassSelector extends ConsumerWidget {
  final String? selectedClassId;
  final ValueChanged<String?> onChanged;
  const _EditClassSelector(
      {required this.selectedClassId,
      required this.onChanged});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classes = ref.watch(classesListProvider);
    if (classes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormLabel('Scope to Class (optional)'),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String?>(
          value: selectedClassId,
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
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// ── Edit Schedule Row ────────────────────────────────────────────────────────

class _EditScheduleRow extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _EditScheduleRow({
    required this.label,
    required this.value,
    required this.onTap,
    required this.onClear,
  });

  String _format(DateTime dt) {
    final d = '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}';
    final t = '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
    return '$d $t';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: context.ts.bodySmall),
        const Spacer(),
        GestureDetector(
          onTap: onTap,
          child: Text(
            value != null ? _format(value!) : 'Not set',
            style: context.ts.bodySmall.copyWith(
              color: value != null ? context.colors.primary : null,
            ),
          ),
        ),
        if (value != null)
          GestureDetector(
            onTap: onClear,
            child: const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Icon(Icons.close, size: 14),
            ),
          ),
      ],
    );
  }
}
