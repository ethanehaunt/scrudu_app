import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/student_bottom_nav.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final exams = ref.watch(examsListProvider);
    final attempts = ref.watch(currentStudentAttemptsProvider);


    // Stats
    final totalAttempts = attempts.length;
    final avgScore = totalAttempts == 0
        ? 0.0
        : attempts.fold<double>(0, (s, a) => s + a.percentage) / totalAttempts;
    final bestScore = totalAttempts == 0
        ? 0.0
        : attempts.map((a) => a.percentage).reduce(math.max);
    final passCount = attempts.where((a) => a.percentage >= 70).length;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Title bar ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.lg,
                AppSpacing.screenPadding,
                0,
              ),
              child: Text('My Progress', style: context.ts.h2),
            ),

            Expanded(
              child: attempts.isEmpty
                  ? _EmptyState(primaryColor: context.colors.primary, onBrowse: () => context.go(AppRoutes.studentExams))
                  : ListView(
                      padding: const EdgeInsets.all(AppSpacing.screenPadding),
                      children: [
                        // ── Summary cards ──────────────────────────────────
                        Row(
                          children: [
                            _SummaryCard(
                              label: 'Attempts',
                              value: '$totalAttempts',
                              icon: Icons.assignment_outlined,
                              color: context.colors.primary,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            _SummaryCard(
                              label: 'Passed',
                              value: '$passCount',
                              icon: Icons.emoji_events_outlined,
                              color: context.colors.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            _SummaryCard(
                              label: 'Average',
                              value: '${avgScore.toStringAsFixed(0)}%',
                              icon: Icons.trending_up_outlined,
                              color: context.colors.primary,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            _SummaryCard(
                              label: 'Best',
                              value: '${bestScore.toStringAsFixed(0)}%',
                              icon: Icons.star_outline,
                              color: context.colors.warning,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxxl),

                        // ── Score bar chart ────────────────────────────────
                        Text('Score History',
                            style: context.ts.bodyLarge
                                .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: AppSpacing.lg),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: context.colors.surface,
                            borderRadius: AppRadius.lgRadius,
                            border: Border.all(color: context.colors.border),
                          ),
                          child: _ScoreChart(
                            attempts: attempts
                                .map((a) => a.percentage)
                                .toList(),
                            labels: attempts.map((a) {
                              final exam = exams
                                  .where((e) => e.id == a.examId)
                                  .firstOrNull;
                              return exam?.title.split(' ').first ?? 'Exam';
                            }).toList(),
                            primaryColor: context.colors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxxl),

                        // ── Attempt history list ───────────────────────────
                        Text('Attempt History',
                            style: context.ts.bodyLarge
                                .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                        const SizedBox(height: AppSpacing.lg),
                        ...attempts.map((attempt) {
                          final exam = exams
                              .where((e) => e.id == attempt.examId)
                              .firstOrNull;
                          final passed = attempt.percentage >= 70;

                          final pct = attempt.percentage.clamp(0.0, 100.0);
                          final statusColor = passed
                              ? (context.colors.success)
                              : (context.colors.error);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.md),
                            child: Material(
                              color: context.colors.surface,
                              borderRadius: AppRadius.mdRadius,
                              child: InkWell(
                                onTap: () => context.push(AppRoutes.examReviewPath(attempt.id)),
                                borderRadius: AppRadius.mdRadius,
                                child: Container(
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  decoration: BoxDecoration(
                                    color: context.colors.surface,
                                    borderRadius: AppRadius.mdRadius,
                                    border: isDark ? Border.all(color: context.colors.border) : null,
                                    boxShadow: isDark
                                        ? null
                                        : [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
                                  ),
                                  child: Row(
                                    children: [
                                      // Ring circle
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
                                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.md),
                                      Expanded(
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    exam?.title ?? 'Unknown Exam',
                                                    style: context.ts.bodyMedium
                                                        .copyWith(fontWeight: FontWeight.w600),
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 5),
                                                  Row(
                                                    children: [
                                                      Icon(Icons.star_outline_rounded, size: 12, color: context.colors.textSecondary),
                                                      const SizedBox(width: 3),
                                                      Text('${attempt.score}/${attempt.totalMarks}',
                                                          style: context.ts.labelSmall
                                                              .copyWith(color: context.colors.textSecondary, fontSize: 11)),
                                                      const SizedBox(width: AppSpacing.sm),
                                                      Icon(Icons.timer_outlined, size: 12, color: context.colors.textSecondary),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        attempt.submittedAt != null
                                                            ? '${attempt.submittedAt!.difference(attempt.startedAt).inMinutes}m'
                                                            : '${exam?.durationMinutes ?? 0}m',
                                                          style: context.ts.labelSmall
                                                              .copyWith(color: context.colors.textSecondary, fontSize: 11)),
                                                      const SizedBox(width: AppSpacing.sm),
                                                      Icon(Icons.calendar_today_outlined, size: 12, color: context.colors.textSecondary),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        DateFormat('dd MMM').format(attempt.submittedAt ?? attempt.startedAt),
                                                        style: context.ts.labelSmall
                                                            .copyWith(color: context.colors.textSecondary, fontSize: 11)),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: AppSpacing.md),
                                            SizedBox(
                                              width: 64,
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    passed ? 'Passed' : 'Failed',
                                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(4),
                                                    child: LinearProgressIndicator(
                                                      value: pct / 100,
                                                      minHeight: 5,
                                                      backgroundColor: statusColor.withValues(alpha: 0.12),
                                                      valueColor: AlwaysStoppedAnimation<Color>(statusColor),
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
                        }),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar:
          const StudentBottomNav(currentRoute: '/student-progress'),
    );
  }
}

// ── Score Line Chart ─────────────────────────────────────────────────────────

class _ScoreChart extends StatelessWidget {
  final List<double> attempts;
  final List<String> labels;
  final Color primaryColor;

  const _ScoreChart({
    required this.attempts,
    required this.labels,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {

    if (attempts.isEmpty) {
      return SizedBox(
        height: 160,
        child: Center(
          child: Text('No data yet',
              style: context.ts.bodySmall
                  .copyWith(color: context.colors.textSecondary)),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 160,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Y-axis labels
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: ['100', '70', '0']
                    .map((l) => Text(l,
                        style: TextStyle(
                            fontSize: 9,
                            color: context.colors.textSecondary,
                            fontWeight: FontWeight.w500)))
                    .toList(),
              ),
              const SizedBox(width: 6),
              // Chart area
              Expanded(
                child: CustomPaint(
                  painter: _LineChartPainter(
                    values: attempts,
                    primaryColor: context.colors.primary,
                    successColor: context.colors.success,
                    errorColor: context.colors.error,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // X-axis labels
        Row(
          children: [
            const SizedBox(width: 28),
            ...List.generate(attempts.length, (i) => Expanded(
              child: Text(
                labels.length > i ? labels[i] : '',
                style: TextStyle(fontSize: 9, color: context.colors.textSecondary),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            )),
          ],
        ),
        const SizedBox(height: 8),
        // Pass line legend
        Row(
          children: [
            const SizedBox(width: 28),
            Container(width: 16, height: 1.5,
                color: context.colors.success.withValues(alpha: 0.7)),
            const SizedBox(width: 4),
            Text('Pass mark (70%)',
                style: TextStyle(fontSize: 9, color: context.colors.textSecondary)),
          ],
        ),
      ],
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final Color primaryColor;
  final Color successColor;
  final Color errorColor;

  const _LineChartPainter({
    required this.values,
    required this.primaryColor,
    required this.successColor,
    required this.errorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final w = size.width;
    final h = size.height;
    final n = values.length;

    Offset point(int i) {
      final x = n == 1 ? w / 2 : (i / (n - 1)) * w;
      final y = h - (values[i] / 100) * h;
      return Offset(x, y);
    }

    // Pass line at 70%
    final passY = h - 0.70 * h;
    canvas.drawLine(
      Offset(0, passY),
      Offset(w, passY),
      Paint()
        ..color = successColor.withValues(alpha: 0.5)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );

    // Area fill
    final areaPath = Path();
    areaPath.moveTo(point(0).dx, h);
    for (int i = 0; i < n; i++) {
      areaPath.lineTo(point(i).dx, point(i).dy);
    }
    areaPath.lineTo(point(n - 1).dx, h);
    areaPath.close();

    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            primaryColor.withValues(alpha: 0.18),
            primaryColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h))
        ..style = PaintingStyle.fill,
    );

    // Line
    final linePath = Path();
    linePath.moveTo(point(0).dx, point(0).dy);
    for (int i = 1; i < n; i++) {
      // Smooth cubic bezier
      final prev = point(i - 1);
      final curr = point(i);
      final cpX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(cpX, prev.dy, cpX, curr.dy, curr.dx, curr.dy);
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = primaryColor
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Dots
    for (int i = 0; i < n; i++) {
      final p = point(i);
      final passed = values[i] >= 70;
      final dotColor = passed ? successColor : errorColor;

      // White ring
      canvas.drawCircle(p, 5,
          Paint()..color = const Color(0xFFFFFFFF));
      // Colored dot
      canvas.drawCircle(p, 3.5, Paint()..color = dotColor);
    }
  }

  @override
  bool shouldRepaint(_LineChartPainter old) =>
      old.values != values || old.primaryColor != primaryColor || old.successColor != successColor || old.errorColor != errorColor;
}

// ── Summary Card ────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: AppRadius.mdRadius,
          border: Border.all(color: context.colors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: AppRadius.smRadius,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: context.ts.h3),
                Text(label,
                    style: context.ts.labelSmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Empty State ─────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final Color primaryColor;
  final VoidCallback onBrowse;

  const _EmptyState({
    required this.primaryColor,
    required this.onBrowse,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: context.colors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.bar_chart_outlined,
                  size: 40, color: context.colors.primary),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('No attempts yet', style: context.ts.h4),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Complete an exam to see your progress here.',
              style: context.ts.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxxl),
            ElevatedButton(
              onPressed: onBrowse,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.colors.primary,
                foregroundColor: context.colors.textInverse,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                  vertical: AppSpacing.md,
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.buttonRadius),
              ),
              child: Text('Browse Exams', style: context.ts.button),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double percent;
  final Color color;
  final Color bgColor;

  const _RingPainter({required this.percent, required this.color, required this.bgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = math.min(cx, cy) - 4;
    const stroke = 4.5;

    canvas.drawCircle(Offset(cx, cy), radius,
        Paint()..color = bgColor..style = PaintingStyle.stroke..strokeWidth = stroke);

    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: radius),
      -math.pi / 2,
      2 * math.pi * percent,
      false,
      Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.percent != percent || old.color != color;
}
