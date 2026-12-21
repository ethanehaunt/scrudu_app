import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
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
    final examsAsync = ref.watch(examsProvider);
    final isLoading = examsAsync.isLoading;
    final exams = ref.watch(publishedExamsProvider);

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
      backgroundColor: context.colors.background,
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
                  Text('Available Exams', style: context.ts.h2),
                  const SizedBox(height: AppSpacing.lg),

                  // Search field (white bg)
                  TextField(
                    controller: _searchCtrl,
                    style: context.ts.bodyMedium,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Search exams...',
                      filled: true,
                      fillColor: context.colors.surface,
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.fullRadius,
                        borderSide: BorderSide(
                            color: context.colors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: AppRadius.fullRadius,
                        borderSide: BorderSide(
                            color: context.colors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: AppRadius.fullRadius,
                        borderSide: BorderSide(
                            color: context.colors.primary,
                            width: 1.5),
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Icon(Icons.search, color: context.colors.textSecondary, size: 24),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Clear search',
                              icon: Icon(Icons.close, color: context.colors.textSecondary, size: 18),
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
                          surfaceBg: context.colors.surface,
                          onTap: () => setState(
                              () => _sortBy = _sortBy == 'newest' ? '' : 'newest'),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _FilterChip(
                          label: 'By Marks',
                          selected: _sortBy == 'marks',
                          surfaceBg: context.colors.surface,
                          onTap: () => setState(
                              () => _sortBy = _sortBy == 'marks' ? '' : 'marks'),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        _FilterChip(
                          label: 'By Duration',
                          selected: _sortBy == 'duration',
                          surfaceBg: context.colors.surface,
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
                              size: 56, color: context.colors.textSecondary),
                          const SizedBox(height: AppSpacing.lg),
                          Text('No exams found',
                              style: context.ts.h4),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'Try a different search term'
                                : 'No published exams yet',
                            style: context.ts.bodyMedium,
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
  final Color surfaceBg;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.surfaceBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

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
              color: selected ? context.colors.primary : context.colors.border, width: selected ? 1.5 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              Icon(Icons.check, size: 12, color: context.colors.primary),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: context.ts.labelSmall.copyWith(
                color: selected ? context.colors.primary : context.colors.textSecondary,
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
  final VoidCallback onTap;

  const _ExamCard({
    required this.exam,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return Material(
      color: context.colors.surface,
      borderRadius: AppRadius.mdRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdRadius,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: AppRadius.mdRadius,
            border: Border.all(color: context.colors.border),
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
                      style: context.ts.bodyLarge.copyWith(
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
                style: context.ts.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),

              // Created on + by
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 12,
                      color: context.colors.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(exam.createdAt),
                    style: context.ts.labelSmall.copyWith(
                        color: context.colors.textTertiary,
                        fontSize: 11),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Icon(Icons.person_outline,
                      size: 12,
                      color: context.colors.textTertiary),
                  const SizedBox(width: 4),
                  Text(
                    exam.teacherName ?? 'Teacher',
                    style: context.ts.labelSmall.copyWith(
                        color: context.colors.textTertiary,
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
                  ),
                  _InfoBadge(
                    icon: Icons.timer_outlined,
                    label: '${exam.durationMinutes} mins',
                  ),
                  _InfoBadge(
                    icon: Icons.star_outline,
                    label: '${exam.totalMarks} marks',
                  ),
                  _InfoBadge(
                    icon: Icons.verified_outlined,
                    label: 'Pass: 70%',
                    accent: context.colors.primary,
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
  final Color? accent;

  const _InfoBadge({
    required this.icon,
    required this.label,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {

    final iconColor = accent ?? context.colors.textSecondary;
    final textColor = accent ?? context.colors.textSecondary;
    final bgColor = accent != null
        ? accent!.withValues(alpha: 0.08)
        : context.colors.surface;

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: context.colors.background,
        borderRadius: AppRadius.smRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: iconColor),
          const SizedBox(width: 4),
          Text(label,
              style: context.ts.labelSmall
                  .copyWith(color: textColor)),
        ],
      ),
    );
  }
}
