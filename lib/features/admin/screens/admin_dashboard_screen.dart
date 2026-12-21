import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/models/profile_model.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(examsListProvider);
    final attempts = ref.watch(studentAttemptsListProvider);
    final teachers = ref.watch(teacherProfilesProvider);
    final students = ref.watch(studentProfilesProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Admin', style: context.ts.h4),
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
                iconColor: context.colors.primary,
                value: '${students.length}',
                label: 'Students',
              ),
              _StatCard(
                icon: Icons.person_outline_rounded,
                iconColor: context.colors.accentPurple,
                value: '${teachers.length}',
                label: 'Teachers',
              ),
              _StatCard(
                icon: Icons.assignment_outlined,
                iconColor: context.colors.accentGreen,
                value: '${exams.length}',
                label: 'Exams',
              ),
              _StatCard(
                icon: Icons.bar_chart_rounded,
                iconColor: context.colors.accentAmber,
                value: '${attempts.length}',
                label: 'Attempts',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          // ── Teachers ──────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Teachers', style: context.ts.h4),
              TextButton(
                onPressed: () => context.go(AppRoutes.adminTeachers),
                child: Text('See all',
                    style: context.ts.bodySmall.copyWith(
                        color: context.colors.primary)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...teachers.take(3).map((p) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _PersonRow(
                  profile: p,
                  showBadge: true,
                ),
              )),
          if (teachers.isEmpty)
            const _EmptyHint(text: 'No teachers yet'),

          const SizedBox(height: AppSpacing.xl),

          // ── Students ──────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Students', style: context.ts.h4),
              TextButton(
                onPressed: () => context.go(AppRoutes.adminStudents),
                child: Text('See all',
                    style: context.ts.bodySmall.copyWith(
                        color: context.colors.primary)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...students.take(3).map((p) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _PersonRow(
                  profile: p,
                  showBadge: false,
                ),
              )),
          if (students.isEmpty)
            const _EmptyHint(text: 'No students yet'),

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

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: context.colors.border),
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
              Text(value, style: context.ts.h3),
              const SizedBox(height: 2),
              Text(label,
                  style: context.ts.labelSmall.copyWith(
                      color: context.colors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  final ProfileModel profile;
  final bool showBadge;

  const _PersonRow({
    required this.profile,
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
        ? context.colors.accentPurple
        : context.colors.primary;

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: context.colors.border),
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
                style: context.ts.labelMedium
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
                    style: context.ts.bodyMedium
                        .copyWith(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis),
                Text(profile.email,
                    style: context.ts.bodySmall.copyWith(
                        color: context.colors.textSecondary),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (showBadge) ...[
            const SizedBox(width: AppSpacing.sm),
            _Badge(
              label: profile.mustChangePassword ? 'Pending' : 'Active',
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
  final bool isPending;

  const _Badge(
      {required this.label, required this.isPending});

  @override
  Widget build(BuildContext context) {
    final color = isPending
        ? (context.colors.warning)
        : (context.colors.success);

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
        style: context.ts.labelSmall
            .copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;

  const _EmptyHint({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(
        text,
        style: context.ts.bodySmall.copyWith(
            color: context.colors.textSecondary),
      ),
    );
  }
}
