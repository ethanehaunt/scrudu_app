import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/exam_step_indicator.dart';
import '../../../shared/widgets/question_card.dart';
import '../providers/create_exam_provider.dart';

class CreateExamStep2Screen extends ConsumerStatefulWidget {
  const CreateExamStep2Screen({super.key});

  @override
  ConsumerState<CreateExamStep2Screen> createState() =>
      _CreateExamStep2ScreenState();
}

class _CreateExamStep2ScreenState extends ConsumerState<CreateExamStep2Screen> {
  late final List<QuestionDraft> _questions;
  late final TextEditingController _negMarksCtrl;

  List<QuestionDraft> _parseCsv(String content) {
    final lines =
        content.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final dataLines = lines.skip(1).toList();
    return dataLines.map((line) {
      final cols = line.split(',').map((c) => c.trim()).toList();
      if (cols.length < 6) return null;
      final question = cols[0];
      final options = cols.sublist(1, 5);
      final answerLetter = cols[5].toUpperCase();
      final correctIndex = answerLetter.codeUnitAt(0) - 'A'.codeUnitAt(0);
      if (correctIndex < 0 || correctIndex > 3) return null;
      final draft = QuestionDraft();
      draft.textCtrl.text = question;
      for (int i = 0; i < 4; i++) {
        draft.optionCtrls[i].text = options[i];
      }
      draft.correctIndex = correctIndex;
      return draft;
    }).whereType<QuestionDraft>().toList();
  }

  void _showCsvImport(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CsvImportSheet(
        onImport: (parsed) {
          setState(() {
            _questions.addAll(parsed);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${parsed.length} questions imported'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        parseCsv: _parseCsv,
      ),
    );
  }

  Future<void> _pickDateTime(BuildContext context, bool isStart) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (time == null) return;
    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    ref.read(createExamDraftProvider.notifier).update((d) => isStart
        ? d.copyWith(scheduledStart: dt)
        : d.copyWith(scheduledEnd: dt));
  }

  @override
  void dispose() {
    _negMarksCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final draft = ref.read(createExamDraftProvider);
    _negMarksCtrl = TextEditingController(
        text: draft.negativeMarksPerWrong > 0
            ? '${draft.negativeMarksPerWrong}'
            : '');
    if (draft.questions.isNotEmpty) {
      _questions = draft.questions.map((q) {
        final d = QuestionDraft();
        d.textCtrl.text = q.text;
        for (var i = 0; i < q.options.length && i < 4; i++) {
          d.optionCtrls[i].text = q.options[i];
        }
        d.correctIndex = q.correctIndex;
        return d;
      }).toList();
    } else {
      _questions = [QuestionDraft()];
    }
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
          icon: Icon(Icons.chevron_left, size: 28,
              color: context.colors.textPrimary),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.createExamStep1),
        ),
        title: Row(
          children: [
            Text('Create Exam', style: context.ts.h4),
            const SizedBox(width: AppSpacing.md),
            const Spacer(),
            ExamStepIndicator(
                current: 2, total: 3),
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
                onPressed: () => context.go(AppRoutes.createExamStep1),
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.colors.background,
                  foregroundColor: context.colors.primary,
                  side: BorderSide(
                      color: context.colors.border),
                  minimumSize: const Size(double.infinity, AppSpacing.buttonHeightLarge),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                ),
                child: const Text('Back'),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  final invalid = _questions.any((q) {
                    if (q.textCtrl.text.trim().isEmpty) return true;
                    final filled = q.optionCtrls
                        .where((c) => c.text.trim().isNotEmpty)
                        .length;
                    return filled < 2;
                  });
                  if (invalid) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Each question needs a question text and at least 2 options.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }
                  final marksPerQ =
                      ref.read(createExamDraftProvider).marksPerQuestion;
                  final draftQuestions = _questions
                      .map((q) => QuestionDraftModel(
                            text: q.textCtrl.text.trim(),
                            marks: marksPerQ,
                            options: q.optionCtrls
                                .map((c) => c.text.trim())
                                .toList(), // empty options filtered in toServiceMap
                            correctIndex: q.correctIndex,
                          ))
                      .toList();
                  final negMarks = double.tryParse(_negMarksCtrl.text) ?? 0;
                  ref
                      .read(createExamDraftProvider.notifier)
                      .update((d) => d.copyWith(
                            questions: draftQuestions,
                            negativeMarksPerWrong: negMarks,
                          ));
                  context.go(AppRoutes.createExamStep3);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: context.colors.primary,
                  foregroundColor: context.colors.textInverse,
                  minimumSize: const Size(double.infinity, AppSpacing.buttonHeightLarge),
                  shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Next: Review'),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // ── Pinned header ─────────────────────────────────────────────
          Container(
            color: context.colors.background,
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                AppSpacing.md, AppSpacing.screenPadding, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Questions (${_questions.length})',
                        style: context.ts.bodyLarge
                            .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _showCsvImport(context),
                      icon: Icon(Icons.upload_outlined,
                          size: 16, color: context.colors.primary),
                      label: Text('Import CSV',
                          style: TextStyle(color: context.colors.primary, fontSize: 13)),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _questions.add(QuestionDraft())),
                      icon: Icon(Icons.add, size: 16, color: context.colors.primary),
                      label: Text('Add',
                          style: TextStyle(color: context.colors.primary, fontSize: 13)),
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
                      value: ref.watch(createExamDraftProvider).shuffleQuestions,
                      onChanged: (val) => ref
                          .read(createExamDraftProvider.notifier)
                          .update((d) => d.copyWith(shuffleQuestions: val)),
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
                      value: ref.watch(createExamDraftProvider).maxAttempts,
                      underline: const SizedBox.shrink(),
                      style: context.ts.bodySmall
                          .copyWith(color: context.colors.primary),
                      dropdownColor: context.colors.surface,
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('Unlimited')),
                        DropdownMenuItem(value: 1, child: Text('1')),
                        DropdownMenuItem(value: 2, child: Text('2')),
                        DropdownMenuItem(value: 3, child: Text('3')),
                      ],
                      onChanged: (val) {
                        if (val == null) return;
                        ref
                            .read(createExamDraftProvider.notifier)
                            .update((d) => d.copyWith(maxAttempts: val));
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
                _ScheduleRow(
                  label: 'Start Window',
                  value: ref.watch(createExamDraftProvider).scheduledStart,
                  onTap: () => _pickDateTime(context, true),
                  onClear: () => ref.read(createExamDraftProvider.notifier)
                      .update((d) => d.copyWith(clearScheduledStart: true)),
                ),
                // End Window
                _ScheduleRow(
                  label: 'End Window',
                  value: ref.watch(createExamDraftProvider).scheduledEnd,
                  onTap: () => _pickDateTime(context, false),
                  onClear: () => ref.read(createExamDraftProvider.notifier)
                      .update((d) => d.copyWith(clearScheduledEnd: true)),
                ),
              ],
            ),
          ),
          Expanded(
          child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding, AppSpacing.sm,
              AppSpacing.screenPadding, AppSpacing.screenPadding),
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
      ),
    );
  }
}

// ── CSV Import Sheet ─────────────────────────────────────────────────────────

class _CsvImportSheet extends StatefulWidget {
  final void Function(List<QuestionDraft> parsed) onImport;
  final List<QuestionDraft> Function(String content) parseCsv;

  const _CsvImportSheet({required this.onImport, required this.parseCsv});

  @override
  State<_CsvImportSheet> createState() => _CsvImportSheetState();
}

class _CsvImportSheetState extends State<_CsvImportSheet> {
  String? _fileName;
  String? _fileContent;
  bool _loading = false;

  Future<void> _pickFile() async {
    setState(() => _loading = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );
      if (result != null && result.files.first.bytes != null) {
        final bytes = result.files.first.bytes!;
        final content = utf8.decode(bytes);
        setState(() {
          _fileName = result.files.first.name;
          _fileContent = content;
        });
      }
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.colors.surface,
      padding: EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          AppSpacing.md,
          AppSpacing.screenPadding,
          AppSpacing.screenPadding + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.colors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Import from CSV', style: context.ts.h4),
          const SizedBox(height: AppSpacing.xs),
          Text('Each row is one question with 4 options.',
              style: context.ts.bodySmall
                  .copyWith(color: context.colors.textSecondary)),
          const SizedBox(height: AppSpacing.lg),

          // Upload area
          InkWell(
            onTap: _loading ? null : _pickFile,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.colors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.colors.border),
              ),
              child: Column(
                children: [
                  _loading
                      ? const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(Icons.upload_file_outlined,
                          size: 32, color: context.colors.textTertiary),
                  const SizedBox(height: AppSpacing.sm),
                  _fileName != null
                      ? Text(_fileName!,
                          style: context.ts.bodySmall
                              .copyWith(color: context.colors.primary),
                          textAlign: TextAlign.center)
                      : Text('Tap to select a .csv file',
                          style: context.ts.bodySmall
                              .copyWith(color: context.colors.textSecondary),
                          textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Format guide
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: context.colors.surfaceVariant,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('EXPECTED FORMAT',
                    style: TextStyle(
                        fontSize: 11,
                        color: context.colors.textTertiary,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(
                  'question, option_a, option_b, option_c, option_d, answer\n'
                  'Capital of India?, Delhi, Mumbai, Kolkata, Chennai, A',
                  style: TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 11,
                      color: context.colors.textSecondary,
                      height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Import button
          SizedBox(
            width: double.infinity,
            height: AppSpacing.buttonHeightLarge,
            child: ElevatedButton(
              onPressed: _fileContent == null
                  ? null
                  : () {
                      final parsed = widget.parseCsv(_fileContent!);
                      Navigator.pop(context);
                      widget.onImport(parsed);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.primary,
                foregroundColor: context.colors.textInverse,
                shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonRadius),
                disabledBackgroundColor: context.colors.border,
              ),
              child: const Text('Import'),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Schedule Row ────────────────────────────────────────────────────────────

class _ScheduleRow extends StatelessWidget {
  final String label;
  final DateTime? value;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _ScheduleRow({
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
