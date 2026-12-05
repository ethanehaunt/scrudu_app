import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/models/question_model.dart';
import '../providers/exam_taking_provider.dart';

class ExamTakingScreen extends ConsumerStatefulWidget {
  final String attemptId;
  const ExamTakingScreen({super.key, required this.attemptId});

  @override
  ConsumerState<ExamTakingScreen> createState() => _ExamTakingScreenState();
}

class _ExamTakingScreenState extends ConsumerState<ExamTakingScreen> {
  int _currentIndex = 0;
  final Map<String, String?> _answers = {}; // questionId -> selectedOptionId
  int _remainingSeconds = 0;
  Timer? _timer;
  // Shuffled question list — initialized once on first build if shuffle is on.
  List<QuestionModel>? _shuffledQuestions;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final examId = _examIdFromAttempt(widget.attemptId);
      ref.read(examSessionProvider.notifier).startSession(examId);
      _startTimer();
      // Persist the in-progress attempt to Supabase immediately.
      try {
        final exams = ref.read(examsListProvider);
        final exam = exams.where((e) => e.id == examId).firstOrNull;
        final student = ref.read(currentUserProvider);
        final attemptId = await ref.read(supabaseServiceProvider).startAttempt(
          examId: examId,
          studentId: student.id,
          startedAt: DateTime.now(),
          maxAttempts: exam?.maxAttempts ?? 0,
          scheduledStart: exam?.scheduledStart,
          scheduledEnd: exam?.scheduledEnd,
        );
        if (mounted) {
          ref.read(examSessionProvider.notifier).setAttemptId(attemptId);
        }
      } catch (e) {
        // Show attempt-limit or other errors to the user.
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString().replaceFirst('Exception: ', '')),
              behavior: SnackBarBehavior.floating,
            ),
          );
          context.pop();
        }
      }
    });
  }

  void _startTimer() {
    final exams = ref.read(examsListProvider);
    final examId = _examIdFromAttempt(widget.attemptId);
    final exam = exams.where((e) => e.id == examId).firstOrNull;
    if (exam == null) return;

    _remainingSeconds = exam.durationMinutes * 60;
    setState(() {});

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _remainingSeconds--);
      if (_remainingSeconds <= 0) _autoSubmit();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _examIdFromAttempt(String attemptId) =>
      attemptId.startsWith('attempt-') ? attemptId.substring('attempt-'.length) : attemptId;

  String _formatTime(int secs) {
    final m = (secs ~/ 60).toString().padLeft(2, '0');
    final s = (secs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _autoSubmit() {
    _timer?.cancel();
    if (!mounted) return;
    context.push(AppRoutes.examSubmissionPath(widget.attemptId));
  }

  void _submit() {
    if (!mounted) return;
    context.push(AppRoutes.examSubmissionPath(widget.attemptId));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final exams = ref.watch(examsListProvider);
    final examId = _examIdFromAttempt(widget.attemptId);
    final exam = exams.where((e) => e.id == examId).firstOrNull;

    if (exam == null) {
      return Scaffold(
        body: Center(child: Text('Exam not found', style: AppTextStyles.bodyLarge(isDark: isDark))),
      );
    }

    // Build question list once per session: subset selection → shuffle.
    if (_shuffledQuestions == null) {
      _shuffledQuestions = List<QuestionModel>.of(exam.questions);
      // Pick random subset if pool size is set and smaller than total.
      final poolSize = exam.questionPoolSize;
      if (poolSize != null && poolSize < _shuffledQuestions!.length) {
        _shuffledQuestions!.shuffle();
        _shuffledQuestions = _shuffledQuestions!.take(poolSize).toList();
      }
      if (exam.shuffleQuestions) {
        _shuffledQuestions!.shuffle();
        _shuffledQuestions = _shuffledQuestions!.map((q) {
          final opts = List.of(q.options)..shuffle();
          return q.copyWith(options: opts);
        }).toList();
      }
    }
    final questions = _shuffledQuestions!;
    if (questions.isEmpty) {
      return Scaffold(
        body: Center(child: Text('No questions found', style: AppTextStyles.bodyLarge(isDark: isDark))),
      );
    }

    final session = ref.watch(examSessionProvider);
    final bookmarked = session?.bookmarkedIndices ?? {};
    final currentQ = questions[_currentIndex];
    final answeredCount = _answers.values.where((v) => v != null).length;
    final isLastQuestion = _currentIndex == questions.length - 1;
    final isTimeLow = _remainingSeconds < 120; // < 2 minutes

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmExit(context, isDark);
        if (leave && context.mounted) _submit();
      },
      child: Scaffold(
        backgroundColor: bgColor,
        body: SafeArea(
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                  vertical: AppSpacing.md,
                ),
                color: surfaceColor,
                child: Row(
                  children: [
                    // Exam title (truncated)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exam.title,
                            style: AppTextStyles.labelMedium(isDark: isDark),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '$answeredCount/${questions.length} answered',
                            style: AppTextStyles.labelSmall(isDark: isDark)
                                .copyWith(color: textSecondary),
                          ),
                        ],
                      ),
                    ),

                    // Timer (plain, no chip)
                    Row(
                      children: [
                        Icon(
                          Icons.timer_outlined,
                          size: 16,
                          color: isTimeLow ? AppColors.errorLight : primaryColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _remainingSeconds >= 0
                              ? _formatTime(_remainingSeconds)
                              : '00:00',
                          style: AppTextStyles.labelMedium(isDark: isDark).copyWith(
                            color: isTimeLow ? AppColors.errorLight : primaryColor,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ── Progress bar ─────────────────────────────────────────────
              LinearProgressIndicator(
                value: (_currentIndex + 1) / questions.length,
                backgroundColor: borderColor,
                valueColor: AlwaysStoppedAnimation(primaryColor),
                minHeight: 3,
              ),

              // ── Question navigator: ‹ N › ────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding, vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    // Previous chevron
                    GestureDetector(
                      onTap: _currentIndex > 0
                          ? () => setState(() => _currentIndex--)
                          : null,
                      child: Icon(
                        Icons.chevron_left,
                        size: 24,
                        color: _currentIndex > 0 ? primaryColor : borderColor,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Scrollable number chips
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(questions.length, (i) {
                            final q = questions[i];
                            final isAnswered = _answers[q.id] != null;
                            final isCurrent = i == _currentIndex;
                            final isBookmarked = bookmarked.contains(i);
                            return GestureDetector(
                              onTap: () => setState(() => _currentIndex = i),
                              child: AnimatedContainer(
                                duration: AppDurations.fast,
                                margin: const EdgeInsets.only(right: 6),
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: isCurrent
                                      ? primaryColor
                                      : isAnswered
                                          ? primaryColor.withValues(alpha: 0.12)
                                          : AppColors.surfaceLight,
                                  borderRadius: AppRadius.smRadius,
                                  border: Border.all(
                                    color: isCurrent
                                        ? primaryColor
                                        : isBookmarked
                                            ? Colors.amber
                                            : borderColor,
                                    width: isCurrent || isBookmarked ? 2 : 1,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '${i + 1}',
                                    style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                                      color: isCurrent
                                          ? AppColors.textInverseLight
                                          : isAnswered
                                              ? primaryColor
                                              : null,
                                      fontWeight: isCurrent
                                          ? FontWeight.w700
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Next chevron
                    GestureDetector(
                      onTap: _currentIndex < questions.length - 1
                          ? () => setState(() => _currentIndex++)
                          : null,
                      child: Icon(
                        Icons.chevron_right,
                        size: 24,
                        color: _currentIndex < questions.length - 1
                            ? primaryColor
                            : borderColor,
                      ),
                    ),
                  ],
                ),
              ),

              // ── Question + Options ───────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.screenPadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Question header: number + text left, marks right
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Q number badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              borderRadius: AppRadius.smRadius,
                            ),
                            child: Text(
                              'Q${_currentIndex + 1}',
                              style: AppTextStyles.labelMedium(isDark: false).copyWith(
                                color: AppColors.textInverseLight,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const Spacer(),
                          // Marks on the right
                          Text(
                            '${currentQ.marks} mark${currentQ.marks == 1 ? '' : 's'}',
                            style: AppTextStyles.labelMedium(isDark: isDark).copyWith(
                              color: textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          // Bookmark toggle
                          GestureDetector(
                            onTap: () => ref
                                .read(examSessionProvider.notifier)
                                .toggleBookmark(_currentIndex),
                            child: Icon(
                              bookmarked.contains(_currentIndex)
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                              size: 22,
                              color: bookmarked.contains(_currentIndex)
                                  ? Colors.amber
                                  : textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Question text directly below Q number
                      Text(
                        currentQ.text,
                        style: AppTextStyles.bodyLarge(isDark: isDark).copyWith(
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Options — empty options are excluded (True/False has 2, MCQ/FIB has 2–4)
                      ...currentQ.options
                          .where((o) => o.text.trim().isNotEmpty)
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) {
                        final idx = entry.key;
                        final option = entry.value;
                        final isSelected = _answers[currentQ.id] == option.id;
                        final optionLabel = String.fromCharCode(65 + idx); // A, B, C, D

                        return _OptionTile(
                          label: optionLabel,
                          text: option.text,
                          isSelected: isSelected,
                          isDark: isDark,
                          onTap: () {
                            final newVal = isSelected ? null : option.id;
                            setState(() => _answers[currentQ.id] = newVal);
                            ref.read(examSessionProvider.notifier)
                                .setAnswer(currentQ.id, newVal);
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ),

              // ── Bottom nav ───────────────────────────────────────────────
              Container(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.md,
                  AppSpacing.screenPadding,
                  AppSpacing.md + MediaQuery.of(context).padding.bottom,
                ),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  border: Border(top: BorderSide(color: borderColor)),
                ),
                child: Row(
                  children: [
                    // Previous
                    if (_currentIndex > 0)
                      OutlinedButton(
                        onPressed: () => setState(() => _currentIndex--),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: primaryColor,
                          side: BorderSide(color: borderColor),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.md,
                          ),
                        ),
                        child: const Text('Previous'),
                      ),

                    const Spacer(),

                    if (isLastQuestion)
                      ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.successLight,
                          foregroundColor: AppColors.textInverseLight,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxl,
                            vertical: AppSpacing.md,
                          ),
                        ),
                        child: Text('Submit', style: AppTextStyles.button()),
                      )
                    else
                      ElevatedButton(
                        onPressed: () => setState(() => _currentIndex++),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: AppColors.textInverseLight,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xl,
                            vertical: AppSpacing.md,
                          ),
                        ),
                        child: const Text('Next'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmExit(BuildContext context, bool isDark) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Leave exam?', style: AppTextStyles.h4(isDark: isDark)),
            content: Text(
              'Your progress will be submitted. Are you sure?',
              style: AppTextStyles.bodyMedium(isDark: isDark),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Stay'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Submit & Exit',
                    style: TextStyle(color: AppColors.errorLight)),
              ),
            ],
          ),
        ) ??
        false;
  }
}

// ── Option Tile ────────────────────────────────────────────────────────────

class _OptionTile extends StatelessWidget {
  final String label;
  final String text;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _OptionTile({
    required this.label,
    required this.text,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: isSelected ? primary.withValues(alpha: 0.08) : surface,
          borderRadius: AppRadius.mdRadius,
          border: Border.all(
            color: isSelected ? primary : border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            // Letter badge
            AnimatedContainer(
              duration: AppDurations.fast,
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected ? primary : border.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  label,
                  style: AppTextStyles.labelMedium(isDark: isDark).copyWith(
                    color: isSelected ? AppColors.textInverseLight : null,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Text(
                text,
                style: AppTextStyles.bodyMedium(isDark: isDark).copyWith(
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
