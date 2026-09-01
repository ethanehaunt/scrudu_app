import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/models/exam_model.dart';
import '../../../shared/widgets/student_bottom_nav.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../../shared/widgets/error_widget.dart';
import '../../../app/router/app_router.dart';

class ExamListScreen extends ConsumerStatefulWidget {
  const ExamListScreen({super.key});

  @override
  ConsumerState<ExamListScreen> createState() => _ExamListScreenState();
}

class _ExamListScreenState extends ConsumerState<ExamListScreen> {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _sortBy = 'newest'; // newest | marks | duration

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final examsAsync = ref.watch(examsProvider);
    final isLoading = examsAsync.isLoading;
    final exams = ref.watch(publishedExamsProvider);
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    // Filter by search
    var filtered = exams.where((e) =>
      e.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      e.description.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();

    // Sort
    if (_sortBy == 'newest') {
      filtered.sort((a, b) => (b.publishedAt ?? b.createdAt)
          .compareTo(a.publishedAt ?? a.createdAt));
    } else if (_sortBy == 'marks') {
      filtered.sort((a, b) => b.totalMarks.compareTo(a.totalMarks));
    } else if (_sortBy == 'duration') {
      filtered.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
    }

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenPadding,
                AppSpacing.lg,
                AppSpacing.screenPadding,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Available Exams', style: AppTextStyles.h2(isDark: isDark)),
                  const SizedBox(height: AppSpacing.lg),

                  // Search field (white bg)
                  TextField(
                    controller: _searchCtrl,
                    style: AppTextStyles.bodyMedium(isDark: isDark),
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search exams...',
                      filled: true,
                      fillColor: surfaceColor,
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.fullRadius,
                        borderSide: BorderSide(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppRadius.fullRadius,
                        borderSide: BorderSide(
                            color: isDark
                                ? AppColors.borderDark
                                : AppColors.borderLight),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppRadius.fullRadius,
                        borderSide: BorderSide(
                            color: isDark
                                ? AppColors.primaryDark
                                : AppColors.primaryLight,
                            width: 1.5),
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Icon(Icons.search, color: textSecondary, size: 24),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: Icon(Icons.close, color: textSecondary, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Filter chips (outline, toggleable)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'Newest',
                          selected: _sortBy == 'newest',
                          isDark: isDark,
                          surfaceBg: surfaceColor,
                          onTap: () => setState(
                              () => _sortBy = _sortBy == 'newest' ? '' : 'newest'),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _FilterChip(
                          label: 'By Marks',
                          selected: _sortBy == 'marks',
                          isDark: isDark,
                          surfaceBg: surfaceColor,
                          onTap: () => setState(
                              () => _sortBy = _sortBy == 'marks' ? '' : 'marks'),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _FilterChip(
                          label: 'By Duration',
                          selected: _sortBy == 'duration',
                          isDark: isDark,
                          surfaceBg: surfaceColor,
                          onTap: () => setState(() =>
                              _sortBy = _sortBy == 'duration' ? '' : 'duration'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Exam List ───────────────────────────────────────────────
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(examsProvider.notifier).reload(),
                child: examsAsync.hasError && exams.isEmpty
                    ? AppErrorWidget(
                        message: 'Failed to load exams.\nPull down to retry.',
                        onRetry: () => ref.read(examsProvider.notifier).reload(),
                      )
                    : isLoading && exams.isEmpty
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
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'Try a different search term'
                                : 'No published exams yet',
                            style: AppTextStyles.bodyMedium(isDark: isDark),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        0,
                        AppSpacing.screenPadding,
                        AppSpacing.screenPadding,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (ctx2, i2) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (ctx, i) => _ExamCard(
                        exam: filtered[i],
                        isDark: isDark,
                        onTap: () => context.go(
                          AppRoutes.studentExamDetailsPath(filtered[i].id),
                        ),
                      ),
                  ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const StudentBottomNav(currentRoute: '/student-exams'),
    );
  }
}

// ── Filter Chip ──────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isDark;
  final Color surfaceBg;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.surfaceBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final border = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.fast,
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: 7),
        decoration: BoxDecoration(
          color: surfaceBg,
          borderRadius: AppRadius.fullRadius,
          border: Border.all(
              color: selected ? primary : border, width: selected ? 1.5 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Icon(Icons.check, size: 12, color: primary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                color: selected ? primary : textSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Exam Card ──────────────────────────────────────────────────────────────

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
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;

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
              // Title row + status badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      exam.title,
                      style: AppTextStyles.bodyLarge(isDark: isDark).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  StatusBadge(status: exam.status),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),

              // Description
              Text(
                exam.description,
                style: AppTextStyles.bodySmall(isDark: isDark),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),

              // Created on + by
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 12,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(exam.createdAt),
                    style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                        fontSize: 11),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Icon(Icons.person_outline,
                      size: 12,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight),
                  const SizedBox(width: 4),
                  Text(
                    exam.teacherName ?? 'Teacher',
                    style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                        color: isDark
                            ? AppColors.textTertiaryDark
                            : AppColors.textTertiaryLight,
                        fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Info badges + pass mark
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _InfoBadge(
                    icon: Icons.help_outline,
                    label: '${exam.questionCount} questions',
                    isDark: isDark,
                  ),
                  _InfoBadge(
                    icon: Icons.timer_outlined,
                    label: '${exam.durationMinutes} mins',
                    isDark: isDark,
                  ),
                  _InfoBadge(
                    icon: Icons.star_outline,
                    label: '${exam.totalMarks} marks',
                    isDark: isDark,
                  ),
                  _InfoBadge(
                    icon: Icons.verified_outlined,
                    label: 'Pass: 70%',
                    isDark: isDark,
                    accent: primary,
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

String _formatDate(DateTime dt) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
}

// ── Info Badge ─────────────────────────────────────────────────────────────

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final Color? accent;

  const _InfoBadge({
    required this.icon,
    required this.label,
    required this.isDark,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final iconColor = accent ?? textSecondary;
    final textColor = accent ?? textSecondary;
    final bgColor = accent != null
        ? accent!.withValues(alpha: 0.08)
        : surface;

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.smRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: iconColor),
          const SizedBox(width: 4),
          Text(label,
              style: AppTextStyles.labelSmall(isDark: isDark)
                  .copyWith(color: textColor)),
        ],
      ),
    );
  }
}
