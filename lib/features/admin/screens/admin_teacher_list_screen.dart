import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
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
    final teachers = ref.watch(teacherProfilesProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Teachers', style: context.ts.h4),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showInviteSheet(context),
        backgroundColor: context.colors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: teachers.isEmpty
          ? Center(
              child: Text(
                'No teachers yet.\nTap + to invite one.',
                textAlign: TextAlign.center,
                style: context.ts.bodyMedium
                    .copyWith(color: context.colors.textSecondary),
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
                    color: context.colors.surface,
                    borderRadius: AppRadius.lgRadius,
                    border: Border.all(color: context.colors.border),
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
                          color: context.colors.accentPurple.withValues(alpha: 0.12),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: context.ts.labelMedium
                                .copyWith(
                                    color: context.colors.accentPurple,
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
                                style: context.ts.bodyMedium
                                    .copyWith(fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis),
                            Text(p.email,
                                style: context.ts.bodySmall
                                    .copyWith(color: context.colors.textSecondary),
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: AppSpacing.xs),
                            Text('$examCount exam${examCount == 1 ? '' : 's'}',
                                style: context.ts.labelSmall
                                    .copyWith(color: context.colors.textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _StatusBadge(isPending: p.mustChangePassword),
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

  const _StatusBadge({required this.isPending});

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
        isPending ? 'Pending' : 'Active',
        style: context.ts.labelSmall
            .copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
