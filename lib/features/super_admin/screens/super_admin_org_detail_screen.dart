import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/models/profile_model.dart';
import '../../../shared/widgets/super_admin_bottom_nav.dart';
import '../../../app/router/app_router.dart';

class SuperAdminOrgDetailScreen extends ConsumerWidget {
  final String orgId;
  final String from;

  const SuperAdminOrgDetailScreen({
    required this.orgId,
    this.from = 'dashboard',
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profilesAsync = ref.watch(orgProfilesProvider(orgId));
    final examsAsync = ref.watch(orgExamsProvider(orgId));
    final orgs = ref.watch(allOrgsListProvider);
    final orgName =
        orgs.where((o) => o.id == orgId).firstOrNull?.name ?? 'Organisation';

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        foregroundColor: context.colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.go(
            from == 'orgs'
                ? AppRoutes.superAdminOrgsList
                : AppRoutes.superAdminDashboard,
          ),
        ),
        title: Text(orgName, style: context.ts.h4),
        centerTitle: false,
      ),
      bottomNavigationBar: const SuperAdminBottomNav(
          currentRoute: '/super-admin-org'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          // ── Stats grid ──────────────────────────────────────────
          profilesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (profiles) {
              final admins = profiles.where((p) => p.role == UserRole.admin).toList();
              final teachers = profiles.where((p) => p.role == UserRole.teacher).toList();
              final students = profiles.where((p) => p.role == UserRole.student).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.6,
                    crossAxisSpacing: AppSpacing.md,
                    mainAxisSpacing: AppSpacing.md,
                    children: [
                      _StatCard(
                          icon: Icons.admin_panel_settings_outlined,
                          iconColor: context.colors.accentAmber,
                          value: '${admins.length}',
                          label: 'Admins'),
                      _StatCard(
                          icon: Icons.person_outline,
                          iconColor: context.colors.accentPurple,
                          value: '${teachers.length}',
                          label: 'Teachers'),
                      _StatCard(
                          icon: Icons.groups_outlined,
                          iconColor: context.colors.primary,
                          value: '${students.length}',
                          label: 'Students'),
                      examsAsync.when(
                        loading: () => _StatCard(
                            icon: Icons.assignment_outlined,
                            iconColor: context.colors.accentGreen,
                            value: '...',
                            label: 'Exams'),
                        error: (_, __) => _StatCard(
                            icon: Icons.assignment_outlined,
                            iconColor: context.colors.accentGreen,
                            value: '!',
                            label: 'Exams'),
                        data: (exams) => _StatCard(
                            icon: Icons.assignment_outlined,
                            iconColor: context.colors.accentGreen,
                            value: '${exams.length}',
                            label: 'Exams'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Admin ──────────────────────────────────────
                  Text('Admin', style: context.ts.h4),
                  const SizedBox(height: AppSpacing.sm),
                  if (admins.isEmpty)
                    _EmptyHint(text: 'No admin assigned')
                  else
                    ...admins.map((p) => _PersonTile(profile: p)),

                  const SizedBox(height: AppSpacing.xl),

                  // ── Teachers + their exams ─────────────────────
                  Text('Teachers', style: context.ts.h4),
                  const SizedBox(height: AppSpacing.sm),
                  if (teachers.isEmpty)
                    _EmptyHint(text: 'No teachers yet')
                  else
                    ...teachers.map((t) => _TeacherWithExams(
                        teacher: t, orgId: orgId)),

                  const SizedBox(height: AppSpacing.xl),

                  // ── Students + attempts ────────────────────────
                  Text('Students', style: context.ts.h4),
                  const SizedBox(height: AppSpacing.sm),
                  if (students.isEmpty)
                    _EmptyHint(text: 'No students yet')
                  else
                    ...students.map((s) => _StudentWithAttempts(
                        student: s, orgId: orgId)),

                  const SizedBox(height: AppSpacing.xxxl),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TeacherWithExams extends ConsumerWidget {
  final ProfileModel teacher;
  final String orgId;

  const _TeacherWithExams({required this.teacher, required this.orgId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final examsAsync = ref.watch(orgExamsProvider(orgId));

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: AppRadius.lgRadius,
          border: Border.all(color: context.colors.border),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PersonRow(profile: teacher),
            examsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (exams) {
                final teacherExams =
                    exams.where((e) => e.teacherId == teacher.id).toList();
                if (teacherExams.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    '${teacherExams.length} exam${teacherExams.length != 1 ? 's' : ''} created',
                    style: context.ts.labelSmall
                        .copyWith(color: context.colors.accentGreen),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StudentWithAttempts extends ConsumerWidget {
  final ProfileModel student;
  final String orgId;

  const _StudentWithAttempts({required this.student, required this.orgId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attemptsAsync = ref.watch(orgAttemptsProvider(orgId));

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: AppRadius.lgRadius,
          border: Border.all(color: context.colors.border),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PersonRow(profile: student),
            attemptsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
              data: (attempts) {
                final studentAttempts =
                    attempts.where((a) => a.studentId == student.id).toList();
                if (studentAttempts.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(
                    '${studentAttempts.length} attempt${studentAttempts.length != 1 ? 's' : ''} taken',
                    style: context.ts.labelSmall
                        .copyWith(color: context.colors.primary),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  final ProfileModel profile;

  const _PersonTile({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: AppRadius.lgRadius,
          border: Border.all(color: context.colors.border),
        ),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: _PersonRow(profile: profile),
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  final ProfileModel profile;

  const _PersonRow({required this.profile});

  @override
  Widget build(BuildContext context) {
    final initials = profile.name
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: context.colors.primary.withValues(alpha: 0.12),
          ),
          child: Center(
            child: Text(initials,
                style: context.ts.labelSmall.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w700)),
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
                  style: context.ts.bodySmall
                      .copyWith(color: context.colors.textSecondary),
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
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
                  style: context.ts.labelSmall
                      .copyWith(color: context.colors.textSecondary)),
            ],
          ),
        ],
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
      child: Text(text,
          style: context.ts.bodySmall
              .copyWith(color: context.colors.textSecondary)),
    );
  }
}
