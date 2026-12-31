import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/models/profile_model.dart';
import '../../../shared/widgets/super_admin_bottom_nav.dart';
import '../../../app/router/app_router.dart';


class SuperAdminDashboardScreen extends ConsumerWidget {
  const SuperAdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgsAsync = ref.watch(allOrgsProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        foregroundColor: context.colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Super Admin', style: context.ts.h4),
        centerTitle: false,
      ),
      body: orgsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Error: $e', style: context.ts.bodyMedium),
        ),
        data: (orgs) {
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(allOrgsProvider),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
                _AnalyticsSection(orgs: orgs),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recent Organisations', style: context.ts.h4),
                    if (orgs.isNotEmpty)
                      TextButton(
                        onPressed: () =>
                            context.go(AppRoutes.superAdminOrgsList),
                        child: Text('Show all',
                            style: context.ts.labelMedium
                                .copyWith(color: context.colors.primary)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (orgs.isEmpty)
                  _EmptyOrgs()
                else
                  ...orgs.take(5).map((org) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _OrgCard(
                            orgId: org.id,
                            orgName: org.name,
                            joinCode: org.joinCode),
                      )),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: const SuperAdminBottomNav(
          currentRoute: AppRoutes.superAdminDashboard),
    );
  }
}

class _AnalyticsSection extends ConsumerWidget {
  final List orgs;

  const _AnalyticsSection({required this.orgs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    int totalTeachers = 0;
    int totalStudents = 0;
    int totalExams = 0;

    final profileCounts = <String, _Counts>{};
    for (final org in orgs) {
      final profilesAsync = ref.watch(orgProfilesProvider(org.id));
      final examsAsync = ref.watch(orgExamsProvider(org.id));

      profilesAsync.whenData((profiles) {
        final teachers =
            profiles.where((p) => p.role == UserRole.teacher).length;
        final students =
            profiles.where((p) => p.role == UserRole.student).length;
        profileCounts[org.id] = _Counts(teachers, students);
      });

      examsAsync.whenData((exams) {
        totalExams += exams.length;
      });
    }

    for (final c in profileCounts.values) {
      totalTeachers += c.teachers;
      totalStudents += c.students;
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.6,
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      children: [
        _StatCard(
          icon: Icons.domain_outlined,
          iconColor: context.colors.accentAmber,
          value: '${orgs.length}',
          label: 'Organisations',
        ),
        _StatCard(
          icon: Icons.person_outline,
          iconColor: context.colors.accentPurple,
          value: '$totalTeachers',
          label: 'Teachers',
        ),
        _StatCard(
          icon: Icons.groups_outlined,
          iconColor: context.colors.primary,
          value: '$totalStudents',
          label: 'Students',
        ),
        _StatCard(
          icon: Icons.assignment_outlined,
          iconColor: context.colors.accentGreen,
          value: '$totalExams',
          label: 'Exams',
        ),
      ],
    );
  }
}

class _Counts {
  final int teachers;
  final int students;
  const _Counts(this.teachers, this.students);
}

class _EmptyOrgs extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Column(
          children: [
            Icon(Icons.domain_disabled_outlined,
                size: 48, color: context.colors.textSecondary),
            const SizedBox(height: AppSpacing.md),
            Text('No organisations yet',
                style: context.ts.bodyMedium
                    .copyWith(color: context.colors.textSecondary)),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: () =>
                  context.go(AppRoutes.superAdminCreateOrg),
              icon: const Icon(Icons.add),
              label: const Text('Create Organisation'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrgCard extends ConsumerWidget {
  final String orgId;
  final String orgName;
  final String joinCode;

  const _OrgCard({
    required this.orgId,
    required this.orgName,
    required this.joinCode,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profilesAsync = ref.watch(orgProfilesProvider(orgId));

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.lgRadius,
        border: Border.all(color: context.colors.border),
      ),
      child: InkWell(
        borderRadius: AppRadius.lgRadius,
        onTap: () => context.go(
            '${AppRoutes.superAdminOrgDetailPath(orgId)}?from=dashboard'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.primary.withValues(alpha: 0.12),
                    ),
                    child: Center(
                      child: Text(
                        orgName.isNotEmpty ? orgName[0].toUpperCase() : '?',
                        style: context.ts.labelMedium.copyWith(
                            color: context.colors.primary,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(orgName,
                            style: context.ts.bodyMedium
                                .copyWith(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis),
                        Text('Code: $joinCode',
                            style: context.ts.labelSmall
                                .copyWith(color: context.colors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              profilesAsync.when(
                loading: () => const SizedBox(
                    height: 20,
                    child: Center(
                        child: SizedBox(
                            width: 16,
                            height: 16,
                            child:
                                CircularProgressIndicator(strokeWidth: 2)))),
                error: (_, __) => Text('Error loading stats',
                    style: context.ts.labelSmall
                        .copyWith(color: context.colors.error)),
                data: (profiles) {
                  final admins =
                      profiles.where((p) => p.role == UserRole.admin).toList();
                  final teachers = profiles
                      .where((p) => p.role == UserRole.teacher)
                      .toList();
                  final students = profiles
                      .where((p) => p.role == UserRole.student)
                      .toList();
                  return Row(
                    children: [
                      _StatChip(
                          icon: Icons.admin_panel_settings_outlined,
                          label: '${admins.length} Admin',
                          color: context.colors.accentAmber),
                      const SizedBox(width: AppSpacing.sm),
                      _StatChip(
                          icon: Icons.person_outline,
                          label: '${teachers.length} Teachers',
                          color: context.colors.accentPurple),
                      const SizedBox(width: AppSpacing.sm),
                      _StatChip(
                          icon: Icons.groups_outlined,
                          label: '${students.length} Students',
                          color: context.colors.primary),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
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

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppRadius.smRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: context.ts.labelSmall
                  .copyWith(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
