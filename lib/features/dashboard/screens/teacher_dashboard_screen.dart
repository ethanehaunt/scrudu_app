import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/teacher_bottom_nav.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/error_widget.dart';

class TeacherDashboardScreen extends ConsumerWidget {
  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final user = ref.watch(currentUserProvider);
    final examsAsync = ref.watch(examsProvider);
    final isLoading = examsAsync.isLoading;
    final teacherExams = ref.watch(teacherExamsProvider);
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    if (examsAsync.hasError && teacherExams.isEmpty) {
      return Scaffold(
        backgroundColor: bgColor,
        body: AppErrorWidget(
          message: 'Failed to load exams.\nCheck your connection and try again.',
          onRetry: () => ref.read(examsProvider.notifier).reload(),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.go('${AppRoutes.createExamStep1}?from=dashboard'),
          backgroundColor: isDark ? AppColors.primaryDark : AppColors.primaryLight,
          foregroundColor: AppColors.textInverseLight,
          child: const Icon(Icons.add),
        ),
        bottomNavigationBar: const TeacherBottomNav(currentRoute: '/teacher-dashboard'),
      );
    }

    final publishedCount = teacherExams.where((e) => e.status == ExamStatus.published).length;
    final draftCount = teacherExams.where((e) => e.status == ExamStatus.draft).length;

    // Recent exams (last 3)
    final recentExams = teacherExams.take(3).toList();

    return Scaffold(
      backgroundColor: bgColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('${AppRoutes.createExamStep1}?from=dashboard'),
        backgroundColor: primaryColor,
        foregroundColor: AppColors.textInverseLight,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.read(examsProvider.notifier).reload(),
          child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ──────────────────────────────────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${user.name.split(' ').first}! 👋',
                    style: AppTextStyles.h2(isDark: isDark),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Manage your exams',
                      style: AppTextStyles.bodyMedium(isDark: isDark)
                          .copyWith(color: textSecondary)),
                ],
              ),
              const SizedBox(height: AppSpacing.xxxl),

              // ── Stats ────────────────────────────────────────────────────
              Row(
                children: [
                  _StatCard(
                    value: '${teacherExams.length}',
                    label: 'Total Exams',
                    icon: Icons.assignment_outlined,
                    isDark: isDark,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _StatCard(
                    value: '$publishedCount',
                    label: 'Published',
                    icon: Icons.public_outlined,
                    color: AppColors.successLight,
                    isDark: isDark,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _StatCard(
                    value: '$draftCount',
                    label: 'Drafts',
                    icon: Icons.edit_note_outlined,
                    color: AppColors.warningLight,
                    isDark: isDark,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxxl),

              // ── Recent exams ─────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Exams',
                      style: AppTextStyles.bodyLarge(isDark: isDark)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.teacherExams),
                    child: Text('See all',
                        style: AppTextStyles.labelSmall(isDark: isDark)
                            .copyWith(color: primaryColor)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              if (recentExams.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: AppRadius.mdRadius,
                    border: Border.all(color: borderColor),
                  ),
                  child: Center(
                    child: Text('No exams yet. Create your first exam!',
                        style: AppTextStyles.bodyMedium(isDark: isDark)),
                  ),
                )
              else
                ...recentExams.map((exam) {
                  final examDraftCount = exam.status == ExamStatus.draft ? 1 : 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: InkWell(
                      onTap: () => context.go(
                          AppRoutes.teacherExamDetailsPath(exam.id)),
                      borderRadius: AppRadius.mdRadius,
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: surfaceColor,
                          borderRadius: AppRadius.mdRadius,
                          border: Border.all(color: borderColor),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(exam.title,
                                      style: AppTextStyles.bodyLarge(
                                              isDark: isDark)
                                          .copyWith(
                                              fontWeight: FontWeight.w500),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '${exam.questionCount} question${exam.questionCount == 1 ? '' : 's'}${examDraftCount == 1 ? ' · draft' : ''}',
                                    style: AppTextStyles.bodySmall(
                                            isDark: isDark)
                                        .copyWith(color: textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            StatusBadge(status: exam.status),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              if (draftCount > 0) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.warningLight.withValues(alpha: 0.08),
                    borderRadius: AppRadius.mdRadius,
                    border: Border.all(
                        color: AppColors.warningLight.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.edit_note_outlined,
                          color: AppColors.warningLight, size: 20),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'You have $draftCount draft${draftCount == 1 ? '' : 's'} waiting to be published.',
                          style: AppTextStyles.bodySmall(isDark: isDark)
                              .copyWith(color: AppColors.warningLight),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(
                            '${AppRoutes.teacherExams}?filter=draft'),
                        child: Text('View',
                            style: TextStyle(
                                color: AppColors.warningLight, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                ),
            ],
          ),
        ),
        ),
      ),
      bottomNavigationBar:
          const TeacherBottomNav(currentRoute: '/teacher-dashboard'),
    );
  }
}

// ── Stat Card ───────────────────────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color? color;
  final bool isDark;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.isDark,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? (isDark ? AppColors.primaryDark : AppColors.primaryLight);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: AppRadius.mdRadius,
          border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: c),
            const SizedBox(height: AppSpacing.xs),
            Text(value, style: AppTextStyles.h3(isDark: isDark)),
            Text(label,
                style: AppTextStyles.labelSmall(isDark: isDark),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

