import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/student_bottom_nav.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/error_widget.dart';

class StudentDashboardScreen extends ConsumerWidget {
  const StudentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final currentUser = ref.watch(currentUserProvider);
    final isLoadingExams = ref.watch(examsProvider).isLoading;
    final isLoadingAttempts = ref.watch(studentAttemptsProvider).isLoading;
    final exams = ref.watch(examsListProvider);
    final publishedExams = ref.watch(publishedExamsProvider);
    final attempts = ref.watch(currentStudentAttemptsProvider);

    final examsAvailable = publishedExams.length;
    final examsCompleted = attempts.length;
    final avgScore = attempts.isEmpty
        ? 0.0
        : attempts.fold<double>(0, (sum, a) => sum + a.percentage) /
            attempts.length;

    final recentAttempts = attempts.take(3).toList();
    final availableExams = publishedExams.take(5).toList();
    final scoreHistory =
        attempts.take(6).map((a) => a.percentage).toList().reversed.toList();

    final examsAsync = ref.watch(examsProvider);
    final attemptsAsync = ref.watch(studentAttemptsProvider);
    final hasError = examsAsync.hasError || attemptsAsync.hasError;

    final bgColor =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor =
        isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    if (hasError && exams.isEmpty && attempts.isEmpty) {
      return Scaffold(
        backgroundColor: bgColor,
        body: AppErrorWidget(
          message: 'Failed to load dashboard.\nCheck your connection and try again.',
          onRetry: () async {
            await Future.wait([
              ref.read(examsProvider.notifier).reload(),
              ref.read(studentAttemptsProvider.notifier).reload(),
            ]);
          },
        ),
        bottomNavigationBar: const StudentBottomNav(currentRoute: '/student-dashboard'),
      );
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              ref.read(examsProvider.notifier).reload(),
              ref.read(studentAttemptsProvider.notifier).reload(),
            ]);
          },
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Header ──────────────────────────────────────────────
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hello, ${currentUser.name.split(' ').first}! 👋',
                      style: AppTextStyles.h2(isDark: isDark),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Ready to take an exam?',
                      style: AppTextStyles.bodyMedium(isDark: isDark)
                          .copyWith(color: textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // ── Stats Cards ─────────────────────────────────────────
                Row(
                  children: [
                    _StatCard(
                      title: 'Available',
                      value: examsAvailable.toString(),
                      icon: Icons.assignment_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _StatCard(
                      title: 'Completed',
                      value: examsCompleted.toString(),
                      icon: Icons.check_circle_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    _StatCard(
                      title: 'Average',
                      value: '${avgScore.toStringAsFixed(0)}%',
                      icon: Icons.trending_up_outlined,
                      isDark: isDark,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // ── Score History Chart ──────────────────────────────────
                if (attempts.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Score History',
                    onShowAll: () => context.go(AppRoutes.studentProgress),
                    showAllLabel: 'Show more',
                    isDark: isDark,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: AppRadius.mdRadius,
                      border: isDark ? Border.all(color: borderColor) : null,
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                    ),
                    child: _ScoreHistoryChart(
                      scores: scoreHistory,
                      isDark: isDark,
                      primaryColor: primaryColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],

                // ── Available Exams (carousel) ───────────────────────────
                _SectionHeader(
                  title: 'Available Exams',
                  onShowAll: () => context.go(AppRoutes.studentExams),
                  isDark: isDark,
                ),
                const SizedBox(height: AppSpacing.md),
                if (availableExams.isEmpty)
                  _EmptyCard(
                    message: 'No exams available right now.',
                    isDark: isDark,
                  )
                else
                  SizedBox(
                    height: 176,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.zero,
                      physics: const BouncingScrollPhysics(),
                      itemCount: availableExams.length,
                      separatorBuilder: (context2, index2) =>
                          const SizedBox(width: AppSpacing.md),
                      itemBuilder: (context, index) => _ExamCarouselCard(
                        exam: availableExams[index],
                        isDark: isDark,
                        onTap: () =>
                            context.go('${AppRoutes.studentExamDetailsPath(availableExams[index].id)}?from=dashboard'),
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),

                // ── Recent Results ───────────────────────────────────────
                _SectionHeader(
                  title: 'Recent Results',
                  onShowAll: recentAttempts.isNotEmpty
                      ? () => context.go(AppRoutes.studentProgress)
                      : null,
                  isDark: isDark,
                ),
                const SizedBox(height: AppSpacing.md),
                if (recentAttempts.isEmpty)
                  _EmptyCard(
                    message: 'No attempts yet. Take your first exam!',
                    isDark: isDark,
                  )
                else
                  for (final attempt in recentAttempts)
                    _ResultCard(
                      attempt: attempt,
                      exam: exams.firstWhere((e) => e.id == attempt.examId),
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      textSecondary: textSecondary,
                    ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
              if (isLoadingExams || isLoadingAttempts)
                const Positioned(
                  top: AppSpacing.lg,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          const StudentBottomNav(currentRoute: '/student-dashboard'),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onShowAll;
  final String showAllLabel;
  final bool isDark;

  const _SectionHeader({
    required this.title,
    required this.isDark,
    this.onShowAll,
    this.showAllLabel = 'Show all',
  });

  @override
  Widget build(BuildContext context) {
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.bodyLarge(isDark: isDark)
              .copyWith(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        if (onShowAll != null)
          GestureDetector(
            onTap: onShowAll,
            child: Text(
              showAllLabel,
              style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                color: primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

// ── Empty Card ────────────────────────────────────────────────────────────────

class _EmptyCard extends StatelessWidget {
  final String message;
  final bool isDark;
  const _EmptyCard({required this.message, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final text2 =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: AppRadius.mdRadius,
        border: isDark ? Border.all(color: border) : null,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 6,
                    offset: const Offset(0, 2))
              ],
      ),
      child: Center(
        child: Text(message,
            style:
                AppTextStyles.bodyMedium(isDark: isDark).copyWith(color: text2)),
      ),
    );
  }
}

// ── Exam Carousel Card ────────────────────────────────────────────────────────

class _ExamCarouselCard extends StatelessWidget {
  final dynamic exam;
  final bool isDark;
  final VoidCallback onTap;

  const _ExamCarouselCard(
      {required this.exam, required this.isDark, required this.onTap});

  static const List<Color> _accentColors = [
    Color(0xFF4F46E5),
    Color(0xFF7C3AED),
    Color(0xFF0891B2),
    Color(0xFF059669),
    Color(0xFFD97706),
  ];

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final text2 =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final idx = exam.id.hashCode.abs() % _accentColors.length;
    final accent = _accentColors[idx];

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdRadius,
        child: Container(
          width: 172,
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: AppRadius.mdRadius,
            border: isDark ? Border.all(color: border) : null,
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 10,
                        offset: const Offset(0, 2))
                  ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // status chip
              StatusBadge(status: exam.status),
              const SizedBox(height: AppSpacing.sm),
              // title
              Text(
                exam.title,
                style: AppTextStyles.bodyMedium(isDark: isDark)
                    .copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              // subtitle: question count
              Text(
                '${exam.questionCount} questions',
                style: AppTextStyles.labelSmall(isDark: isDark)
                    .copyWith(color: text2, fontSize: 11),
              ),
              const Spacer(),
              // bottom meta: time | pass%
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 12, color: text2),
                      const SizedBox(width: 3),
                      Text('${exam.durationMinutes}m',
                          style: AppTextStyles.labelSmall(isDark: isDark)
                              .copyWith(color: text2, fontSize: 11)),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.verified_outlined, size: 12, color: accent),
                      const SizedBox(width: 3),
                      Text('Pass: 70%',
                          style: AppTextStyles.labelSmall(isDark: isDark)
                              .copyWith(color: accent, fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Result Card (ring + progress bar) ────────────────────────────────────────

class _ResultCard extends StatelessWidget {
  final dynamic attempt;
  final dynamic exam;
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;
  final Color textSecondary;

  const _ResultCard({
    required this.attempt,
    required this.exam,
    required this.isDark,
    required this.surfaceColor,
    required this.borderColor,
    required this.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    final passed = attempt.percentage >= 70;
    final pct = (attempt.percentage as double).clamp(0.0, 100.0);
    final passColor =
        isDark ? AppColors.successDark : AppColors.successLight;
    final failColor = isDark ? AppColors.errorDark : AppColors.errorLight;
    final statusColor = passed ? passColor : failColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: surfaceColor,
        borderRadius: AppRadius.mdRadius,
        child: InkWell(
          onTap: () => context.go(AppRoutes.examReviewPath(attempt.id)),
          borderRadius: AppRadius.mdRadius,
          child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: AppRadius.mdRadius,
          border: isDark ? Border.all(color: borderColor) : null,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2))
                ],
        ),
        child: Row(
          children: [
            // circle ring (smaller)
            SizedBox(
              width: 42,
              height: 42,
              child: CustomPaint(
                painter: _RingPainter(
                  percent: pct / 100,
                  color: statusColor,
                  bgColor: statusColor.withValues(alpha: 0.12),
                ),
                child: Center(
                  child: Text(
                    '${pct.toStringAsFixed(0)}%',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // left: title + meta  |  right: status + bar
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // title + marks + time
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.title,
                          style: AppTextStyles.bodyMedium(isDark: isDark)
                              .copyWith(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Icon(Icons.star_outline_rounded,
                                size: 12, color: textSecondary),
                            const SizedBox(width: 3),
                            Text(
                              '${attempt.score}/${attempt.totalMarks}',
                              style: AppTextStyles.labelSmall(isDark: isDark)
                                  .copyWith(color: textSecondary, fontSize: 11),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Icon(Icons.timer_outlined,
                                size: 12, color: textSecondary),
                            const SizedBox(width: 3),
                            Text(
                              '${exam.durationMinutes}m',
                              style: AppTextStyles.labelSmall(isDark: isDark)
                                  .copyWith(color: textSecondary, fontSize: 11),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Icon(Icons.verified_outlined,
                                size: 12, color: textSecondary),
                            const SizedBox(width: 3),
                            Text(
                              'Pass: 70%',
                              style: AppTextStyles.labelSmall(isDark: isDark)
                                  .copyWith(color: textSecondary, fontSize: 11),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  // status label + bar
                  SizedBox(
                    width: 64,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          passed ? 'Passed' : 'Failed',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct / 100,
                            minHeight: 5,
                            backgroundColor:
                                statusColor.withValues(alpha: 0.12),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(statusColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double percent;
  final Color color;
  final Color bgColor;

  const _RingPainter(
      {required this.percent, required this.color, required this.bgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = math.min(cx, cy) - 4;
    final stroke = 4.5;

    canvas.drawCircle(
      Offset(cx, cy),
      radius,
      Paint()
        ..color = bgColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      -math.pi / 2,
      2 * math.pi * percent,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.percent != percent || old.color != color;
}

// ── Stat Card ─────────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool isDark;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: AppRadius.mdRadius,
          border: isDark ? Border.all(color: border) : null,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 26, color: primaryColor),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: AppTextStyles.h3(isDark: isDark)),
            const SizedBox(height: AppSpacing.xs),
            Text(title,
                style: AppTextStyles.labelSmall(isDark: isDark),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

// ── Score History Chart ───────────────────────────────────────────────────────

class _ScoreHistoryChart extends StatelessWidget {
  final List<double> scores;
  final bool isDark;
  final Color primaryColor;

  const _ScoreHistoryChart({
    required this.scores,
    required this.isDark,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    final text2 =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Last ${scores.length} attempts',
                style:
                    AppTextStyles.labelSmall(isDark: isDark).copyWith(color: text2)),
            const Spacer(),
            Text('${scores.last.toStringAsFixed(0)}% latest',
                style: AppTextStyles.labelSmall(isDark: isDark)
                    .copyWith(color: primaryColor, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        SizedBox(
          height: 100,
          child: CustomPaint(
            painter: _LinChartPainter(
              scores: scores,
              lineColor: primaryColor,
              fillColor: primaryColor.withValues(alpha: 0.08),
              gridColor:
                  isDark ? AppColors.borderDark : AppColors.borderLight,
              isDark: isDark,
            ),
            size: Size.infinite,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            scores.length,
            (i) => Text('${i + 1}',
                style: AppTextStyles.labelSmall(isDark: isDark)
                    .copyWith(color: text2, fontSize: 10)),
          ),
        ),
      ],
    );
  }
}

class _LinChartPainter extends CustomPainter {
  final List<double> scores;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
  final bool isDark;

  _LinChartPainter({
    required this.scores,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (scores.length < 2) return;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.5;

    for (final pct in [0.0, 0.5, 1.0]) {
      final y = size.height - (size.height * pct);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final pts = <Offset>[];
    for (int i = 0; i < scores.length; i++) {
      final x = i / (scores.length - 1) * size.width;
      final y = size.height - (scores[i] / 100) * size.height;
      pts.add(Offset(x, y));
    }

    final fillPath = Path()..moveTo(pts.first.dx, size.height);
    for (final p in pts) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath.lineTo(pts.last.dx, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, Paint()..color = fillColor);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      linePath.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(linePath, linePaint);

    final dotPaint = Paint()..color = lineColor;
    final dotOutline = Paint()
      ..color = isDark ? AppColors.surfaceDark : AppColors.surfaceLight
      ..style = PaintingStyle.fill;
    for (final p in pts) {
      canvas.drawCircle(p, 5, dotOutline);
      canvas.drawCircle(p, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(_LinChartPainter old) =>
      old.scores != scores || old.lineColor != lineColor;
}
