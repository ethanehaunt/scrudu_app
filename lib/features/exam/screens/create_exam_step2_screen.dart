import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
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
    final isDark = context.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, size: 28,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.createExamStep1),
        ),
        title: Row(
          children: [
            Text('Create Exam', style: AppTextStyles.h4(isDark: isDark)),
            const SizedBox(width: AppSpacing.md),
            const Spacer(),
            ExamStepIndicator(
                current: 2, total: 3, isDark: isDark, primaryColor: primaryColor),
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
                onPressed: () => context.go(AppRoutes.createExamStep1),
                style: OutlinedButton.styleFrom(
                  backgroundColor: bgColor,
                  foregroundColor: primaryColor,
                  side: BorderSide(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight),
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
                  backgroundColor: primaryColor,
                  foregroundColor: AppColors.textInverseLight,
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
            color: bgColor,
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
                AppSpacing.md, AppSpacing.screenPadding, AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Questions (${_questions.length})',
                        style: AppTextStyles.bodyLarge(isDark: isDark)
                            .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _showCsvImport(context),
                      icon: Icon(Icons.upload_outlined,
                          size: 16, color: primaryColor),
                      label: Text('Import CSV',
                          style: TextStyle(color: primaryColor, fontSize: 13)),
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          setState(() => _questions.add(QuestionDraft())),
                      icon: Icon(Icons.add, size: 16, color: primaryColor),
                      label: Text('Add',
                          style: TextStyle(color: primaryColor, fontSize: 13)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                // Shuffle Questions toggle
                Row(
                  children: [
                    Text('Shuffle Questions',
                        style: AppTextStyles.bodySmall(isDark: isDark)),
                    const Spacer(),
                    Switch(
                      value: ref.watch(createExamDraftProvider).shuffleQuestions,
                      onChanged: (val) => ref
                          .read(createExamDraftProvider.notifier)
                          .update((d) => d.copyWith(shuffleQuestions: val)),
                      activeThumbColor: primaryColor,
                      activeTrackColor: primaryColor.withValues(alpha: 0.4),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ),
                // Max Attempts selector
                Row(
                  children: [
                    Text('Max Attempts',
                        style: AppTextStyles.bodySmall(isDark: isDark)),
                    const Spacer(),
                    DropdownButton<int>(
                      value: ref.watch(createExamDraftProvider).maxAttempts,
                      underline: const SizedBox.shrink(),
                      style: AppTextStyles.bodySmall(isDark: isDark)
                          .copyWith(color: primaryColor),
                      dropdownColor: isDark
                          ? AppColors.surfaceDark
                          : AppColors.surfaceLight,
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
                        style: AppTextStyles.bodySmall(isDark: isDark)),
                    const Spacer(),
                    SizedBox(
                      width: 70,
                      child: TextField(
                        controller: _negMarksCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: AppTextStyles.bodySmall(isDark: isDark)
                            .copyWith(color: primaryColor),
                        decoration: InputDecoration(
                          hintText: '0',
                          hintStyle: AppTextStyles.bodySmall(isDark: isDark),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.smRadius,
                            borderSide: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight),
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
                  isDark: isDark,
                  primaryColor: primaryColor,
                  onTap: () => _pickDateTime(context, true),
                  onClear: () => ref.read(createExamDraftProvider.notifier)
                      .update((d) => d.copyWith(clearScheduledStart: true)),
                ),
                // End Window
                _ScheduleRow(
                  label: 'End Window',
                  value: ref.watch(createExamDraftProvider).scheduledEnd,
                  isDark: isDark,
                  primaryColor: primaryColor,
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
              isDark: isDark,
              primaryColor: primaryColor,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final surfaceVariantColor = isDark
        ? AppColors.surfaceVariantDark
        : AppColors.surfaceVariantLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final textTertiary =
        isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight;
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Container(
      color: surfaceColor,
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
                color: borderColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Import from CSV', style: AppTextStyles.h4(isDark: isDark)),
          const SizedBox(height: AppSpacing.xs),
          Text('Each row is one question with 4 options.',
              style: AppTextStyles.bodySmall(isDark: isDark)
                  .copyWith(color: textSecondary)),
          const SizedBox(height: AppSpacing.lg),

          // Upload area
          InkWell(
            onTap: _loading ? null : _pickFile,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: surfaceVariantColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  _loading
                      ? const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(Icons.upload_file_outlined,
                          size: 32, color: textTertiary),
                  const SizedBox(height: AppSpacing.sm),
                  _fileName != null
                      ? Text(_fileName!,
                          style: AppTextStyles.bodySmall(isDark: isDark)
                              .copyWith(color: primaryColor),
                          textAlign: TextAlign.center)
                      : Text('Tap to select a .csv file',
                          style: AppTextStyles.bodySmall(isDark: isDark)
                              .copyWith(color: textSecondary),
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
              color: surfaceVariantColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('EXPECTED FORMAT',
                    style: TextStyle(
                        fontSize: 11,
                        color: textTertiary,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(
                  'question, option_a, option_b, option_c, option_d, answer\n'
                  'Capital of India?, Delhi, Mumbai, Kolkata, Chennai, A',
                  style: TextStyle(
                      fontFamily: 'Courier',
                      fontSize: 11,
                      color: textSecondary,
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
                backgroundColor: primaryColor,
                foregroundColor: AppColors.textInverseLight,
                shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonRadius),
                disabledBackgroundColor: borderColor,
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
  final bool isDark;
  final Color primaryColor;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const _ScheduleRow({
    required this.label,
    required this.value,
    required this.isDark,
    required this.primaryColor,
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
        Text(label, style: AppTextStyles.bodySmall(isDark: isDark)),
        const Spacer(),
        GestureDetector(
          onTap: onTap,
          child: Text(
            value != null ? _format(value!) : 'Not set',
            style: AppTextStyles.bodySmall(isDark: isDark).copyWith(
              color: value != null ? primaryColor : null,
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
