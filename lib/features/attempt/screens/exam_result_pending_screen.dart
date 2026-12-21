import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';

class ExamResultPendingScreen extends ConsumerWidget {
  final String examId;
  const ExamResultPendingScreen({super.key, required this.examId});

  String _fmt(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year}  '
        '${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(examsListProvider);
    final exam = exams.where((e) => e.id == examId).firstOrNull;


    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),

              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.hourglass_top_outlined,
                      size: 52, color: context.colors.primary),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                'Submission Received!',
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

              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: context.colors.border),
                ),
                child: Column(
                  children: [
                    Icon(Icons.lock_clock_outlined,
                        size: 32, color: context.colors.textSecondary),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Results are not yet available',
                      style: context.ts.bodyLarge
                          .copyWith(fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (exam?.resultReleasedAt != null) ...[
                      Text(
                        'Your teacher will release results on:',
                        style: context.ts.bodySmall
                            .copyWith(color: context.colors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        _fmt(exam!.resultReleasedAt!),
                        style: context.ts.bodyMedium
                            .copyWith(
                                color: context.colors.primary,
                                fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                    ] else
                      Text(
                        'Your teacher will release results manually.',
                        style: context.ts.bodySmall
                            .copyWith(color: context.colors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox(
                height: AppSpacing.buttonHeightLarge,
                child: ElevatedButton(
                  onPressed: () => context.go(AppRoutes.studentDashboard),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.primary,
                    foregroundColor: context.colors.onPrimary,
                    shape: RoundedRectangleBorder(
                        borderRadius: AppRadius.buttonRadius),
                  ),
                  child: Text('Back to Dashboard',
                      style: context.ts.button),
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
