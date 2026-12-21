import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/teacher_bottom_nav.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/error_widget.dart';

class TeacherDashboardScreen extends ConsumerWidget {
  const TeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final examsAsync = ref.watch(examsProvider);
    final isLoading = examsAsync.isLoading;
    final teacherExams = ref.watch(teacherExamsProvider);

    if (examsAsync.hasError && teacherExams.isEmpty) {
      return Scaffold(
        backgroundColor: context.colors.background,
        body: AppErrorWidget(
          message: 'Failed to load exams.\nCheck your connection and try again.',
          onRetry: () => ref.read(examsProvider.notifier).reload(),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.go('${AppRoutes.createExamStep1}?from=dashboard'),
          backgroundColor: context.colors.primary,
          foregroundColor: context.colors.textInverse,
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
      backgroundColor: context.colors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('${AppRoutes.createExamStep1}?from=dashboard'),
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.textInverse,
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
                    style: context.ts.h2,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Manage your exams',
                      style: context.ts.bodyMedium
                          .copyWith(color: context.colors.textSecondary)),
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
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _StatCard(
                    value: '$publishedCount',
                    label: 'Published',
                    icon: Icons.public_outlined,
                    color: context.colors.success,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _StatCard(
                    value: '$draftCount',
                    label: 'Drafts',
                    icon: Icons.edit_note_outlined,
                    color: context.colors.warning,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxxl),

              // ── Recent exams ─────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Exams',
                      style: context.ts.bodyLarge
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
                  GestureDetector(
                    onTap: () => context.go(AppRoutes.teacherExams),
                    child: Text('See all',
                        style: context.ts.labelSmall
                            .copyWith(color: context.colors.primary)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              if (recentExams.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: AppRadius.mdRadius,
                    border: Border.all(color: context.colors.border),
                  ),
                  child: Center(
                    child: Text('No exams yet. Create your first exam!',
                        style: context.ts.bodyMedium),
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
                          color: context.colors.surface,
                          borderRadius: AppRadius.mdRadius,
                          border: Border.all(color: context.colors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(exam.title,
                                      style: context.ts.bodyLarge
                                          .copyWith(
                                              fontWeight: FontWeight.w500),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '${exam.questionCount} question${exam.questionCount == 1 ? '' : 's'}${examDraftCount == 1 ? ' · draft' : ''}',
                                    style: context.ts.bodySmall
                                        .copyWith(color: context.colors.textSecondary),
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
                    color: context.colors.warning.withValues(alpha: 0.08),
                    borderRadius: AppRadius.mdRadius,
                    border: Border.all(
                        color: context.colors.warning.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.edit_note_outlined,
                          color: context.colors.warning, size: 20),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'You have $draftCount draft${draftCount == 1 ? '' : 's'} waiting to be published.',
                          style: context.ts.bodySmall
                              .copyWith(color: context.colors.warning),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(
                            '${AppRoutes.teacherExams}?filter=draft'),
                        child: Text('View',
                            style: TextStyle(
                                color: context.colors.warning, fontSize: 13)),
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

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? (context.colors.primary);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: AppRadius.mdRadius,
          border: Border.all(
              color: context.colors.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: c),
            const SizedBox(height: AppSpacing.xs),
            Text(value, style: context.ts.h3),
            Text(label,
                style: context.ts.labelSmall,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

