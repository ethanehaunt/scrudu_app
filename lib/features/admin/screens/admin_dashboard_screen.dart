import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/models/profile_model.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final exams = ref.watch(examsListProvider);
    final attempts = ref.watch(studentAttemptsListProvider);
    final teachers = ref.watch(teacherProfilesProvider);
    final students = ref.watch(studentProfilesProvider);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Admin', style: AppTextStyles.h4(isDark: isDark)),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          // ── Stat grid ─────────────────────────────────────────────────
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.4,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            children: [
              _StatCard(
                icon: Icons.people_outline_rounded,
                iconColor: const Color(0xFF2563EB),
                value: '${students.length}',
                label: 'Students',
                isDark: isDark,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
              ),
              _StatCard(
                icon: Icons.person_outline_rounded,
                iconColor: const Color(0xFF7C3AED),
                value: '${teachers.length}',
                label: 'Teachers',
                isDark: isDark,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
              ),
              _StatCard(
                icon: Icons.assignment_outlined,
                iconColor: const Color(0xFF059669),
                value: '${exams.length}',
                label: 'Exams',
                isDark: isDark,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
              ),
              _StatCard(
                icon: Icons.bar_chart_rounded,
                iconColor: const Color(0xFFD97706),
                value: '${attempts.length}',
                label: 'Attempts',
                isDark: isDark,
                surfaceColor: surfaceColor,
                borderColor: borderColor,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // ── Teachers ──────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Teachers', style: AppTextStyles.h4(isDark: isDark)),
              TextButton(
                onPressed: () => context.go(AppRoutes.adminTeachers),
                child: Text('See all',
                    style: AppTextStyles.bodySmall(isDark: isDark).copyWith(
                        color: isDark
                            ? AppColors.primaryDark
                            : AppColors.primaryLight)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...teachers.take(3).map((p) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _PersonRow(
                  profile: p,
                  isDark: isDark,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  showBadge: true,
                ),
              )),
          if (teachers.isEmpty)
            _EmptyHint(text: 'No teachers yet', isDark: isDark),

          const SizedBox(height: AppSpacing.xl),

          // ── Students ──────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Students', style: AppTextStyles.h4(isDark: isDark)),
              TextButton(
                onPressed: () => context.go(AppRoutes.adminStudents),
                child: Text('See all',
                    style: AppTextStyles.bodySmall(isDark: isDark).copyWith(
                        color: isDark
                            ? AppColors.primaryDark
                            : AppColors.primaryLight)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...students.take(3).map((p) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _PersonRow(
                  profile: p,
                  isDark: isDark,
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  showBadge: false,
                ),
              )),
          if (students.isEmpty)
            _EmptyHint(text: 'No students yet', isDark: isDark),

          const SizedBox(height: AppSpacing.xxxl),
        ],
      ),
      bottomNavigationBar:
          const AdminBottomNav(currentRoute: AppRoutes.adminDashboard),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
    required this.isDark,
    required this.surfaceColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: borderColor),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: iconColor, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: AppTextStyles.h3(isDark: isDark)),
              const SizedBox(height: 2),
              Text(label,
                  style: AppTextStyles.labelSmall(isDark: isDark).copyWith(
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  final ProfileModel profile;
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;
  final bool showBadge;

  const _PersonRow({
    required this.profile,
    required this.isDark,
    required this.surfaceColor,
    required this.borderColor,
    required this.showBadge,
  });

  @override
  Widget build(BuildContext context) {
    final initials = profile.name
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    final avatarColor = profile.role == UserRole.teacher
        ? const Color(0xFF7C3AED)
        : const Color(0xFF2563EB);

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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: avatarColor.withValues(alpha: 0.12),
            ),
            child: Center(
              child: Text(
                initials,
                style: AppTextStyles.labelMedium(isDark: isDark)
                    .copyWith(color: avatarColor, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name,
                    style: AppTextStyles.bodyMedium(isDark: isDark)
                        .copyWith(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis),
                Text(profile.email,
                    style: AppTextStyles.bodySmall(isDark: isDark).copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (showBadge) ...[
            const SizedBox(width: AppSpacing.sm),
            _Badge(
              label: profile.mustChangePassword ? 'Pending' : 'Active',
              isDark: isDark,
              isPending: profile.mustChangePassword,
            ),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final bool isDark;
  final bool isPending;

  const _Badge(
      {required this.label, required this.isDark, required this.isPending});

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
        label,
        style: AppTextStyles.labelSmall(isDark: isDark)
            .copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  final bool isDark;

  const _EmptyHint({required this.text, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(
        text,
        style: AppTextStyles.bodySmall(isDark: isDark).copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight),
      ),
    );
  }
}
