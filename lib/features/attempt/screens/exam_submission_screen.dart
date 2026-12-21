import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/offline_service.dart';
import '../../../app/router/app_router.dart';
import '../providers/exam_taking_provider.dart';
import '../providers/exam_submission_provider.dart';

class ExamSubmissionScreen extends ConsumerStatefulWidget {
  final String attemptId;
  const ExamSubmissionScreen({super.key, required this.attemptId});

  @override
  ConsumerState<ExamSubmissionScreen> createState() => _ExamSubmissionScreenState();
}

class _ExamSubmissionScreenState extends ConsumerState<ExamSubmissionScreen>
    with SingleTickerProviderStateMixin {
  bool _isSubmitting = false;
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: AppDurations.medium,
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  String _examIdFromAttempt(String attemptId) =>
      attemptId.startsWith('attempt-') ? attemptId.substring('attempt-'.length) : attemptId;

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    final isOnline = ref.read(isOnlineProvider);

    if (!isOnline) {
      await _submitOffline();
      return;
    }

    try {
      final newAttemptId = await gradeAndSaveAttempt(ref);
      if (!mounted) return;
      final examId = _examIdFromAttempt(widget.attemptId);
      final exams = ref.read(examsListProvider);
      final exam = exams.where((e) => e.id == examId).firstOrNull;
      if (exam != null && !exam.isResultVisible) {
        context.go(AppRoutes.examResultPendingPath(examId));
      } else {
        context.go(AppRoutes.examResultPath(newAttemptId));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Submission failed. Check your connection and try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _submitOffline() async {
    try {
      final pending = gradeLocally(ref);
      await OfflineService.queue(pending);
      ref.read(examSessionProvider.notifier).clearSession();
      if (!mounted) return;
      _showOfflineSuccess();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save offline. Please try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showOfflineSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text('Saved Offline', style: context.ts.h4),
        content: Text(
          'Your answers have been saved on this device. They will be submitted automatically when you are back online.',
          style: context.ts.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go(AppRoutes.studentDashboard);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exams = ref.watch(examsListProvider);
    final examId = _examIdFromAttempt(widget.attemptId);
    final exam = exams.where((e) => e.id == examId).firstOrNull;


    final session = ref.watch(examSessionProvider);
    final totalQ = exam?.questionCount ?? 0;
    final answered = session?.answeredCount ?? 0;
    final unanswered = totalQ - answered;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              // ── Illustration ─────────────────────────────────────────────
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.assignment_turned_in_outlined,
                    size: 52,
                    color: context.colors.primary,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                'Ready to submit?',
                style: context.ts.h2,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                exam?.title ?? 'Exam',
                style: context.ts.bodyMedium
                    .copyWith(color: context.colors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxxl),

              // ── Summary card ─────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: context.colors.border),
                ),
                child: Column(
                  children: [
                    _SummaryRow(
                      icon: Icons.check_circle_outline,
                      iconColor: context.colors.success,
                      label: 'Answered',
                      value: '$answered',
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Divider(color: context.colors.border, height: 1),
                    const SizedBox(height: AppSpacing.lg),
                    _SummaryRow(
                      icon: Icons.radio_button_unchecked,
                      iconColor: context.colors.warning,
                      label: 'Unanswered',
                      value: '$unanswered',
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Divider(color: context.colors.border, height: 1),
                    const SizedBox(height: AppSpacing.lg),
                    _SummaryRow(
                      icon: Icons.help_outline,
                      iconColor: context.colors.primary,
                      label: 'Total Questions',
                      value: '$totalQ',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // ── Warning if unanswered ────────────────────────────────────
              if (unanswered > 0)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: context.colors.warning.withValues(alpha: 0.08),
                    borderRadius: AppRadius.mdRadius,
                    border: Border.all(
                      color: context.colors.warning.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline,
                          color: context.colors.warning, size: 18),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          'You have $unanswered unanswered question${unanswered == 1 ? '' : 's'}. Unanswered questions score zero.',
                          style: context.ts.bodySmall
                              .copyWith(color: context.colors.warning),
                        ),
                      ),
                    ],
                  ),
                ),

              const Spacer(),

              // ── Actions ──────────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: AppSpacing.buttonHeightLarge,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.primary,
                    foregroundColor: context.colors.onPrimary,
                    shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonRadius),
                  ),
                  child: _isSubmitting
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: context.colors.onPrimary,
                          ),
                        )
                      : Text('Submit Exam', style: context.ts.button),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const SizedBox(height: AppSpacing.lg),
              TextButton(
                onPressed: _isSubmitting ? null : () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.studentDashboard);
                  }
                },
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.primary,
                  overlayColor: Colors.transparent,
                ),
                child: Text(
                  'Go Back & Review',
                  style: context.ts.bodyMedium
                      .copyWith(color: context.colors.primary),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Summary Row ────────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _SummaryRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: AppSpacing.md),
        Text(label, style: context.ts.bodyMedium),
        const Spacer(),
        Text(
          value,
          style: context.ts.h4,
        ),
      ],
    );
  }
}
