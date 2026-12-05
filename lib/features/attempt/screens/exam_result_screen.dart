import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';

class ExamResultScreen extends ConsumerStatefulWidget {
  final String attemptId;
  const ExamResultScreen({super.key, required this.attemptId});

  @override
  ConsumerState<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends ConsumerState<ExamResultScreen>
    with TickerProviderStateMixin {
  late final AnimationController _confettiCtrl;
  late final AnimationController _scoreCtrl;
  late final Animation<double> _scoreAnim;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();

    _confettiCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _scoreCtrl = AnimationController(
      vsync: this,
      duration: AppDurations.slow,
    );
    _scoreAnim = CurvedAnimation(parent: _scoreCtrl, curve: Curves.easeOutBack);
    _fadeAnim = CurvedAnimation(parent: _scoreCtrl, curve: Curves.easeOut);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scoreCtrl.forward();
      final attempt = ref.read(studentAttemptsListProvider)
          .where((a) => a.id == widget.attemptId)
          .firstOrNull;
      if (attempt != null) {
        final exams = ref.read(examsListProvider);
        final exam = exams.where((e) => e.id == attempt.examId).firstOrNull;
        final threshold = exam?.passThreshold ?? 70;
        if (attempt.percentage >= threshold) {
          _confettiCtrl.forward();
        }
      }
    });
  }

  @override
  void dispose() {
    _confettiCtrl.dispose();
    _scoreCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final exams = ref.watch(examsListProvider);
    final attempts = ref.watch(studentAttemptsListProvider);
    final attempt = attempts.where((a) => a.id == widget.attemptId).firstOrNull;

    if (attempt == null) {
      return Scaffold(
        body: Center(child: Text('Result not found', style: AppTextStyles.bodyLarge(isDark: isDark))),
      );
    }

    final exam = exams.where((e) => e.id == attempt.examId).firstOrNull;
    final threshold = exam?.passThreshold ?? 70;
    final passed = attempt.percentage >= threshold;

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final resultColor = passed ? AppColors.successLight : AppColors.errorLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // ── Confetti layer (only on pass) ──────────────────────────────
          if (passed)
            AnimatedBuilder(
              animation: _confettiCtrl,
              builder: (ctx, child) => CustomPaint(
                painter: _ConfettiPainter(_confettiCtrl.value),
                size: MediaQuery.of(context).size,
              ),
            ),

          // ── Main content ───────────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.screenPadding,
                          vertical: AppSpacing.screenPadding,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // ── Result hero ──────────────────────────────────
                            Center(
                            child: Column(
                              children: [
                                // Score circle
                                ScaleTransition(
                                  scale: _scoreAnim,
                                  child: Container(
                                    width: 140,
                                    height: 140,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: resultColor.withValues(alpha: 0.1),
                                      border: Border.all(
                                        color: resultColor.withValues(alpha: 0.4),
                                        width: 3,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${attempt.percentage.toStringAsFixed(0)}%',
                                          style: AppTextStyles.h1(isDark: isDark).copyWith(
                                            color: resultColor,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        Text(
                                          '${attempt.score}/${attempt.totalMarks}',
                                          style: AppTextStyles.bodySmall(isDark: isDark)
                                              .copyWith(color: resultColor),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xl),

                                // Pass / Fail badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xl,
                                    vertical: AppSpacing.sm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: resultColor.withValues(alpha: 0.1),
                                    borderRadius: AppRadius.fullRadius,
                                    border: Border.all(
                                      color: resultColor.withValues(alpha: 0.4),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        passed
                                            ? Icons.emoji_events_outlined
                                            : Icons.close,
                                        color: resultColor,
                                        size: 18,
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Text(
                                        passed ? 'Passed!' : 'Not Passed',
                                        style: AppTextStyles.labelMedium(isDark: isDark)
                                            .copyWith(
                                          color: resultColor,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),

                                Text(
                                  passed
                                      ? 'Great work! You cleared the passing mark.'
                                      : 'You need $threshold% to pass. Give it another try!',
                                  style: AppTextStyles.bodyMedium(isDark: isDark),
                                  textAlign: TextAlign.center,
                                ),

                                if (exam != null) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    exam.title,
                                    style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxxl),

                          // ── Stats row ────────────────────────────────────
                          Builder(builder: (_) {
                            final skipped = attempt.answers
                                .where((a) => a.selectedOptionId == null)
                                .length;
                            final elapsed = attempt.submittedAt
                                ?.difference(attempt.startedAt);
                            final timeStr = elapsed != null
                                ? elapsed.inMinutes > 0
                                    ? '${elapsed.inMinutes}m'
                                    : '<1m'
                                : exam != null
                                    ? '${exam.durationMinutes}m'
                                    : '--';
                            return Container(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              decoration: BoxDecoration(
                                color: surfaceColor,
                                borderRadius: AppRadius.lgRadius,
                                border: Border.all(color: borderColor),
                              ),
                              child: Row(
                                children: [
                                  _ResultStat(
                                    icon: Icons.check_circle_outline,
                                    iconColor: AppColors.successLight,
                                    label: 'Correct',
                                    value: '${attempt.answers.where((a) => a.isCorrect).length}',
                                    isDark: isDark,
                                  ),
                                  _VerticalDivider(color: borderColor),
                                  _ResultStat(
                                    icon: Icons.cancel_outlined,
                                    iconColor: AppColors.errorLight,
                                    label: 'Wrong',
                                    value: '${attempt.answers.where((a) => !a.isCorrect && a.selectedOptionId != null).length}',
                                    isDark: isDark,
                                  ),
                                  _VerticalDivider(color: borderColor),
                                  _ResultStat(
                                    icon: Icons.remove_circle_outline,
                                    iconColor: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                    label: 'Skipped',
                                    value: '$skipped',
                                    isDark: isDark,
                                  ),
                                  _VerticalDivider(color: borderColor),
                                  _ResultStat(
                                    icon: Icons.timer_outlined,
                                    iconColor: primaryColor,
                                    label: 'Time',
                                    value: timeStr,
                                    isDark: isDark,
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),

                  // ── Actions (bottom) ────────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenPadding,
                      vertical: AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: AppSpacing.buttonHeightLarge,
                          child: ElevatedButton(
                            onPressed: () => context.go(
                              AppRoutes.examReviewPath(attempt.id),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: AppColors.textInverseLight,
                              shape: RoundedRectangleBorder(
                                  borderRadius: AppRadius.buttonRadius),
                            ),
                            child: Text('Review Answers',
                                style: AppTextStyles.button()),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        TextButton(
                          onPressed: () =>
                              context.go(AppRoutes.studentDashboard),
                          style: TextButton.styleFrom(
                            overlayColor: Colors.transparent,
                          ),
                          child: Text(
                            'Back to Dashboard',
                            style: AppTextStyles.bodyMedium(isDark: isDark)
                                .copyWith(color: primaryColor),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Confetti Painter ────────────────────────────────────────────────────────

class _ConfettiPainter extends CustomPainter {
  final double progress;

  _ConfettiPainter(this.progress);

  static final _rng = math.Random(42);
  static final _pieces = List.generate(60, (i) {
    return (
      x: _rng.nextDouble(),
      color: [
        const Color(0xFF6366F1),
        const Color(0xFF22C55E),
        const Color(0xFFF59E0B),
        const Color(0xFFEC4899),
        const Color(0xFF3B82F6),
      ][i % 5],
      size: 4.0 + _rng.nextDouble() * 6,
      speed: 0.3 + _rng.nextDouble() * 0.7,
      wobble: _rng.nextDouble() * math.pi * 2,
      isRect: _rng.nextBool(),
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final paint = Paint();
    for (final piece in _pieces) {
      final y = piece.speed * progress * size.height * 1.4 - 50;
      final x = piece.x * size.width +
          math.sin(piece.wobble + progress * math.pi * 3) * 24;
      final opacity = progress < 0.7 ? 1.0 : (1 - progress) / 0.3;
      paint.color = piece.color.withValues(alpha: opacity);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(progress * math.pi * 2 * piece.speed);
      if (piece.isRect) {
        canvas.drawRect(
          Rect.fromCenter(
              center: Offset.zero,
              width: piece.size,
              height: piece.size * 0.5),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, piece.size * 0.5, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}

// ── Helpers ─────────────────────────────────────────────────────────────────

class _ResultStat extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool isDark;

  const _ResultStat({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: AppTextStyles.h4(isDark: isDark)),
          Text(label,
              style: AppTextStyles.labelSmall(isDark: isDark),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  final Color color;
  const _VerticalDivider({required this.color});

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 48, color: color);
}
