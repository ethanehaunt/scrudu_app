import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/teacher_bottom_nav.dart';
import '../../../shared/models/exam_model.dart';
import '../../../shared/models/exam_attempt_model.dart';
import '../../exam/services/export_service.dart';

class ExamResultsListScreen extends ConsumerStatefulWidget {
  final String examId;
  const ExamResultsListScreen({super.key, required this.examId});

  @override
  ConsumerState<ExamResultsListScreen> createState() =>
      _ExamResultsListScreenState();
}

class _ExamResultsListScreenState extends ConsumerState<ExamResultsListScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showExportSheet(BuildContext context, ExamModel exam, List<ExamAttemptModel> attempts, Map<String, String> names, bool isDark, Color surfaceColor, Color borderColor, Color primaryColor, Color textSecondary) {
    int selectedFormat = 0; // 0 = PDF, 1 = CSV
    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36, height: 4,
                  decoration: BoxDecoration(color: borderColor, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 12),
              Text('Export Results', style: AppTextStyles.bodyLarge(isDark: isDark).copyWith(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 4),
              Text('Choose a format to download all student results.', style: AppTextStyles.bodySmall(isDark: isDark).copyWith(color: textSecondary)),
              const SizedBox(height: 12),
              _FormatOption(
                label: 'PDF',
                desc: 'Formatted table, ready to print or share',
                color: const Color(0xFFDC2626),
                bgColor: const Color(0xFFFEE2E2),
                selected: selectedFormat == 0,
                isDark: isDark,
                borderColor: borderColor,
                primaryColor: primaryColor,
                onTap: () => setModalState(() => selectedFormat = 0),
              ),
              const SizedBox(height: 8),
              _FormatOption(
                label: 'CSV',
                desc: 'Spreadsheet data, open in Excel or Sheets',
                color: const Color(0xFF16A34A),
                bgColor: const Color(0xFFDCFCE7),
                selected: selectedFormat == 1,
                isDark: isDark,
                borderColor: borderColor,
                primaryColor: primaryColor,
                onTap: () => setModalState(() => selectedFormat = 1),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: AppSpacing.buttonHeightLarge,
                child: ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    if (selectedFormat == 0) {
                      await ExportService.exportResultsPdf(exam, attempts, names);
                    } else {
                      await ExportService.exportResultsCsv(exam, attempts, names);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
                  ),
                  child: const Text('Download'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final exams = ref.watch(examsListProvider);
    final allAttempts = ref.watch(studentAttemptsListProvider);

    final exam = exams.where((e) => e.id == widget.examId).firstOrNull;
    final attempts = allAttempts.where((a) => a.examId == widget.examId).toList()
      ..sort((a, b) => b.percentage.compareTo(a.percentage));
    final names =
        ref.watch(studentNamesForExamProvider(widget.examId)).value ?? {};

    final bgColor =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;

    final threshold = exam?.passThreshold ?? 70;
    final passCount = attempts.where((a) => a.percentage >= threshold).length;
    final avgScore = attempts.isEmpty
        ? 0.0
        : attempts.fold<double>(0, (s, a) => s + a.percentage) /
            attempts.length;

    // Summary bar widget (shared)
    Widget summaryBar = Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          _SummaryCol(
              value: '${attempts.length}', label: 'Total', isDark: isDark),
          _VDiv(color: borderColor),
          _SummaryCol(
              value: '$passCount',
              label: 'Passed',
              color: AppColors.successLight,
              isDark: isDark),
          _VDiv(color: borderColor),
          _SummaryCol(
              value: '${attempts.length - passCount}',
              label: 'Failed',
              color: AppColors.errorLight,
              isDark: isDark),
          _VDiv(color: borderColor),
          _SummaryCol(
              value: '${avgScore.toStringAsFixed(0)}%',
              label: 'Avg',
              isDark: isDark),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: Icon(Icons.chevron_left,
              size: 28,
              color:
                  isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.teacherExamDetailsPath(widget.examId)),
        ),
        title: Text(exam?.title ?? 'Results',
            style: AppTextStyles.h4(isDark: isDark)),
        centerTitle: false,
        actions: [
          if (exam != null && attempts.isNotEmpty)
            IconButton(
              icon: Icon(Icons.download_outlined, color: primaryColor),
              tooltip: 'Export results',
              onPressed: () => _showExportSheet(context, exam, attempts, names, isDark, surfaceColor, borderColor, primaryColor, textSecondary),
            ),
        ],
      ),
      bottomNavigationBar: const TeacherBottomNav(currentRoute: '/teacher-exams'),
      body: attempts.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.people_outline, size: 56, color: textSecondary),
                  const SizedBox(height: AppSpacing.lg),
                  Text('No attempts yet',
                      style: AppTextStyles.h4(isDark: isDark)),
                  const SizedBox(height: AppSpacing.sm),
                  Text('Students haven\'t attempted this exam yet.',
                      style: AppTextStyles.bodyMedium(isDark: isDark)),
                ],
              ),
            )
          : Column(
              children: [
                // ── Summary bar (pinned above tabs) ───────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      AppSpacing.md,
                      AppSpacing.screenPadding,
                      AppSpacing.md),
                  child: summaryBar,
                ),

                // ── Tab bar ───────────────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    border: Border(
                        bottom: BorderSide(color: borderColor, width: 1)),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    labelColor: primaryColor,
                    unselectedLabelColor: textSecondary,
                    indicatorColor: primaryColor,
                    indicatorWeight: 2,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelStyle: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 13),
                    unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 13),
                    tabs: const [
                      Tab(text: 'Students'),
                      Tab(text: 'Analytics'),
                    ],
                  ),
                ),

                // ── Tab views ─────────────────────────────────────────────
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // ── Tab 1: Students ──────────────────────────────────
                      ListView(
                        padding:
                            const EdgeInsets.all(AppSpacing.screenPadding),
                        children: [
                          Text('Student Results',
                              style: AppTextStyles.bodyLarge(isDark: isDark)
                                  .copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15)),
                          const SizedBox(height: AppSpacing.md),
                          ...attempts.asMap().entries.map((entry) {
                            final rank = entry.key + 1;
                            final attempt = entry.value;
                            final passed = attempt.percentage >= threshold;
                            final correctCount = attempt.answers
                                .where((a) => a.isCorrect)
                                .length;
                            final wrongCount = attempt.answers
                                .where((a) =>
                                    !a.isCorrect &&
                                    a.selectedOptionId != null)
                                .length;
                            final studentName = names[attempt.studentId] ??
                                'Student ${attempt.studentId.split('-').last.toUpperCase()}';
                            final initials = studentName
                                .split(' ')
                                .take(2)
                                .map((w) => w.isNotEmpty ? w[0] : '')
                                .join()
                                .toUpperCase();
                            final rankColors = [
                              const Color(0xFFFFD700),
                              const Color(0xFFC0C0C0),
                              const Color(0xFFCD7F32),
                            ];
                            final rankColor = rank <= 3
                                ? rankColors[rank - 1]
                                : textSecondary;

                            return Padding(
                              padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md),
                              child: InkWell(
                                onTap: () => context.go(
                                    AppRoutes.studentResultDetailPath(
                                        attempt.id)),
                                borderRadius: AppRadius.mdRadius,
                                child: Container(
                                  padding:
                                      const EdgeInsets.all(AppSpacing.lg),
                                  decoration: BoxDecoration(
                                    color: surfaceColor,
                                    borderRadius: AppRadius.mdRadius,
                                    border: Border.all(color: borderColor),
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 24,
                                        child: Text(
                                          '#$rank',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: rankColor,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: primaryColor.withValues(
                                              alpha: 0.12),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(initials,
                                              style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: primaryColor)),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(studentName,
                                                style: AppTextStyles.bodyMedium(
                                                        isDark: isDark)
                                                    .copyWith(
                                                        fontWeight:
                                                            FontWeight.w600),
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                            const SizedBox(height: 2),
                                            Text(
                                              attempt.submittedAt != null
                                                  ? DateFormat('dd MMM, HH:mm')
                                                      .format(
                                                          attempt.submittedAt!)
                                                  : '${attempt.answers.length} attempted',
                                              style: AppTextStyles.labelSmall(
                                                      isDark: isDark)
                                                  .copyWith(
                                                      color: textSecondary,
                                                      fontSize: 10),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          _StatTile(
                                              count: correctCount,
                                              label: 'Correct',
                                              color: AppColors.successLight),
                                          const SizedBox(
                                              width: AppSpacing.sm),
                                          _StatTile(
                                              count: wrongCount,
                                              label: 'Wrong',
                                              color: AppColors.errorLight),
                                        ],
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Text(
                                        '${attempt.percentage.toStringAsFixed(0)}%',
                                        style: AppTextStyles.h4(isDark: isDark)
                                            .copyWith(
                                                color: passed
                                                    ? AppColors.successLight
                                                    : AppColors.errorLight),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),

                      // ── Tab 2: Analytics ─────────────────────────────────
                      exam == null || exam.questions.isEmpty
                          ? Center(
                              child: Text('No question data available.',
                                  style: AppTextStyles.bodyMedium(
                                      isDark: isDark)),
                            )
                          : ListView(
                              padding: const EdgeInsets.all(
                                  AppSpacing.screenPadding),
                              children: exam.questions
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final qIndex = entry.key;
                                final question = entry.value;
                                final correctCount = attempts
                                    .where((attempt) => attempt.answers.any(
                                        (a) =>
                                            a.questionId == question.id &&
                                            a.isCorrect))
                                    .length;
                                final totalAnswered = attempts
                                    .where((attempt) => attempt.answers.any(
                                        (a) =>
                                            a.questionId == question.id &&
                                            a.selectedOptionId != null))
                                    .length;
                                final pct = attempts.isEmpty
                                    ? 0.0
                                    : correctCount / attempts.length * 100;

                                final barColor = pct >= 70
                                    ? AppColors.successLight
                                    : pct >= 40
                                        ? AppColors.warningLight
                                        : AppColors.errorLight;

                                return Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: AppSpacing.md),
                                  child: Container(
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    decoration: BoxDecoration(
                                      color: surfaceColor,
                                      borderRadius: AppRadius.mdRadius,
                                      border:
                                          Border.all(color: borderColor),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              'Q${qIndex + 1}',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: primaryColor),
                                            ),
                                            const SizedBox(
                                                width: AppSpacing.sm),
                                            Expanded(
                                              child: Text(
                                                question.text,
                                                style: AppTextStyles.bodySmall(
                                                    isDark: isDark),
                                                maxLines: 2,
                                                overflow:
                                                    TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(
                                                width: AppSpacing.sm),
                                            Text(
                                              '${pct.toStringAsFixed(0)}%',
                                              style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: barColor),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: AppSpacing.sm),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(2),
                                          child: LinearProgressIndicator(
                                            value: pct / 100,
                                            backgroundColor:
                                                barColor.withValues(alpha: 0.15),
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    barColor),
                                            minHeight: 4,
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          '$correctCount of ${attempts.length} correct'
                                          '${totalAnswered < attempts.length ? ' ($totalAnswered answered)' : ''}',
                                          style:
                                              AppTextStyles.labelSmall(isDark: isDark)
                                                  .copyWith(
                                                      color: textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _SummaryCol extends StatelessWidget {
  final String value;
  final String label;
  final Color? color;
  final bool isDark;

  const _SummaryCol(
      {required this.value,
      required this.label,
      required this.isDark,
      this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value,
                style:
                    AppTextStyles.h4(isDark: isDark).copyWith(color: color)),
            Text(label,
                style: AppTextStyles.labelSmall(isDark: isDark),
                textAlign: TextAlign.center),
          ],
        ),
      );
}

class _VDiv extends StatelessWidget {
  final Color color;
  const _VDiv({required this.color});

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 36, color: color);
}

class _StatTile extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  const _StatTile(
      {required this.count, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$count',
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w700, color: color)),
          Text(label,
              style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w500, color: color)),
        ],
      );
}

class _FormatOption extends StatelessWidget {
  final String label;
  final String desc;
  final Color color;
  final Color bgColor;
  final bool selected;
  final bool isDark;
  final Color borderColor;
  final Color primaryColor;
  final VoidCallback onTap;

  const _FormatOption({
    required this.label,
    required this.desc,
    required this.color,
    required this.bgColor,
    required this.selected,
    required this.isDark,
    required this.borderColor,
    required this.primaryColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? primaryColor : borderColor,
              width: 1.5,
            ),
            color: selected ? primaryColor.withValues(alpha: 0.06) : Colors.transparent,
          ),
          child: Row(
            children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(7)),
                child: Center(child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.bodyMedium(isDark: isDark).copyWith(fontWeight: FontWeight.w600)),
                    Text(desc, style: AppTextStyles.labelSmall(isDark: isDark)),
                  ],
                ),
              ),
              Container(
                width: 18, height: 18,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: primaryColor, width: 2)),
                child: selected
                    ? Center(child: Container(width: 9, height: 9, decoration: BoxDecoration(shape: BoxShape.circle, color: primaryColor)))
                    : null,
              ),
            ],
          ),
        ),
      );
}
