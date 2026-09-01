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
import '../../../shared/models/exam_model.dart';

class ExamListTeacherScreen extends ConsumerStatefulWidget {
  final String initialFilter;
  const ExamListTeacherScreen({super.key, this.initialFilter = 'all'});

  @override
  ConsumerState<ExamListTeacherScreen> createState() =>
      _ExamListTeacherScreenState();
}

class _ExamListTeacherScreenState extends ConsumerState<ExamListTeacherScreen> {
  late String _filter = widget.initialFilter;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final examsAsync = ref.watch(examsProvider);
    final isLoading = examsAsync.isLoading;
    final teacherExams = ref.watch(teacherExamsProvider);
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final filtered = _filter == 'all'
        ? teacherExams
        : teacherExams.where((e) => e.status.name == _filter).toList();

    return Scaffold(
      backgroundColor: bgColor,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go(AppRoutes.createExamStep1),
        backgroundColor: primaryColor,
        foregroundColor: AppColors.textInverseLight,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Header ──────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.lg,
                AppSpacing.screenPadding,
                AppSpacing.md,
              ),
              child: Text('My Exams', style: AppTextStyles.h2(isDark: isDark)),
            ),

            // ── Filter chips ─────────────────────────────────────────────
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding, 0, AppSpacing.screenPadding, AppSpacing.md),
              child: Row(
                children: [
                  _FilterChip(label: 'All', value: 'all', current: _filter,
                      primaryColor: primaryColor, isDark: isDark,
                      onTap: () => setState(() => _filter = 'all')),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(label: 'Published', value: 'published',
                      current: _filter, primaryColor: primaryColor,
                      isDark: isDark,
                      onTap: () => setState(() => _filter = 'published')),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(label: 'Draft', value: 'draft', current: _filter,
                      primaryColor: primaryColor, isDark: isDark,
                      onTap: () => setState(() => _filter = 'draft')),
                  const SizedBox(width: AppSpacing.sm),
                  _FilterChip(label: 'Closed', value: 'closed',
                      current: _filter, primaryColor: primaryColor,
                      isDark: isDark,
                      onTap: () => setState(() => _filter = 'closed')),
                ],
              ),
            ),

            // ── Exam list ────────────────────────────────────────────────
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(examsProvider.notifier).reload(),
                child: examsAsync.hasError && teacherExams.isEmpty
                    ? AppErrorWidget(
                        message: 'Failed to load exams.\nPull down to retry.',
                        onRetry: () => ref.read(examsProvider.notifier).reload(),
                      )
                    : isLoading && teacherExams.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.assignment_outlined,
                              size: 56, color: textSecondary),
                          const SizedBox(height: AppSpacing.lg),
                          Text('No exams found',
                              style: AppTextStyles.h4(isDark: isDark)),
                          const SizedBox(height: AppSpacing.sm),
                          Text('Try a different filter or create a new exam.',
                              style: AppTextStyles.bodyMedium(isDark: isDark)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding, 0,
                        AppSpacing.screenPadding, AppSpacing.screenPadding,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (ctx, i) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (ctx, i) {
                        final exam = filtered[i];
                        return _ExamCard(
                          exam: exam,
                          isDark: isDark,
                          onTap: () => context.go(
                              AppRoutes.teacherExamDetailsPath(exam.id)),
                        );
                      },
                    ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar:
          const TeacherBottomNav(currentRoute: '/teacher-exams'),
    );
  }
}

// ── Filter Chip ─────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final String value;
  final String current;
  final Color primaryColor;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.current,
    required this.primaryColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = value == current;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: 7),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: AppRadius.fullRadius,
          border: Border.all(
              color: selected ? primaryColor : border,
              width: selected ? 1.5 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Icon(Icons.check, size: 12, color: primaryColor),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                color: selected ? primaryColor : textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Exam Card ───────────────────────────────────────────────────────────────

String _formatDate(DateTime d) =>
    '${d.day} ${_months[d.month - 1]} ${d.year}';
const _months = [
  'Jan','Feb','Mar','Apr','May','Jun',
  'Jul','Aug','Sep','Oct','Nov','Dec'
];

class _ExamCard extends StatelessWidget {
  final ExamModel exam;
  final bool isDark;
  final VoidCallback onTap;

  const _ExamCard({
    required this.exam,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Material(
      color: surface,
      borderRadius: AppRadius.mdRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdRadius,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdRadius,
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(exam.title,
                        style: AppTextStyles.bodyLarge(isDark: isDark)
                            .copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  StatusBadge(status: exam.status),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(exam.description,
                  style: AppTextStyles.bodySmall(isDark: isDark),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  _Meta(icon: Icons.help_outline,
                      label: '${exam.questionCount}q', isDark: isDark),
                  const SizedBox(width: AppSpacing.md),
                  _Meta(icon: Icons.timer_outlined,
                      label: '${exam.durationMinutes}m', isDark: isDark),
                  const SizedBox(width: AppSpacing.md),
                  _Meta(
                    icon: Icons.calendar_today_outlined,
                    label: _formatDate(exam.createdAt),
                    isDark: isDark,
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

class _Meta extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;

  const _Meta({required this.icon, required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final color = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        Text(label, style: AppTextStyles.labelSmall(isDark: isDark).copyWith(color: color)),
      ],
    );
  }
}
