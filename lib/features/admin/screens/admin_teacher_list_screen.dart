import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';
import '../widgets/invite_teacher_sheet.dart';

class AdminTeacherListScreen extends ConsumerWidget {
  const AdminTeacherListScreen({super.key});

  void _showInviteSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const InviteTeacherSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final teachers = ref.watch(teacherProfilesProvider);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Teachers', style: AppTextStyles.h4(isDark: isDark)),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showInviteSheet(context),
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: teachers.isEmpty
          ? Center(
              child: Text(
                'No teachers yet.\nTap + to invite one.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(isDark: isDark)
                    .copyWith(color: textSecondary),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              itemCount: teachers.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) {
                final p = teachers[i];
                final initials = p.name
                    .split(' ')
                    .take(2)
                    .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
                    .join();
                final examCount = ref
                    .read(examsListProvider)
                    .where((e) => e.teacherId == p.id)
                    .length;

                return Container(
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: AppRadius.lgRadius,
                    border: Border.all(color: borderColor),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: AppTextStyles.labelMedium(isDark: isDark)
                                .copyWith(
                                    color: const Color(0xFF7C3AED),
                                    fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: AppTextStyles.bodyMedium(isDark: isDark)
                                    .copyWith(fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis),
                            Text(p.email,
                                style: AppTextStyles.bodySmall(isDark: isDark)
                                    .copyWith(color: textSecondary),
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: AppSpacing.xs),
                            Text('$examCount exam${examCount == 1 ? '' : 's'}',
                                style: AppTextStyles.labelSmall(isDark: isDark)
                                    .copyWith(color: textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _StatusBadge(isPending: p.mustChangePassword, isDark: isDark),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar:
          const AdminBottomNav(currentRoute: AppRoutes.adminTeachers),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isPending;
  final bool isDark;

  const _StatusBadge({required this.isPending, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final color = isPending
        ? (isDark ? AppColors.warningDark : AppColors.warningLight)
        : (isDark ? AppColors.successDark : AppColors.successLight);

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: AppRadius.fullRadius,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        isPending ? 'Pending' : 'Active',
        style: AppTextStyles.labelSmall(isDark: isDark)
            .copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
