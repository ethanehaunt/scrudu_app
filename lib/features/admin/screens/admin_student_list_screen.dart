import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';

class AdminStudentListScreen extends ConsumerWidget {
  const AdminStudentListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final students = ref.watch(studentProfilesProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Students', style: context.ts.h4),
        centerTitle: false,
      ),
      body: students.isEmpty
          ? Center(
              child: Text(
                'No students yet.',
                style: context.ts.bodyMedium
                    .copyWith(color: context.colors.textSecondary),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              itemCount: students.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, i) {
                final p = students[i];
                final initials = p.name
                    .split(' ')
                    .take(2)
                    .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
                    .join();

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
                          color: context.colors.primary.withValues(alpha: 0.12),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: context.ts.labelMedium
                                .copyWith(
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
                            Text(p.name,
                                style: context.ts.bodyMedium
                                    .copyWith(fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis),
                            Text(p.email,
                                style: context.ts.bodySmall
                                    .copyWith(color: context.colors.textSecondary),
                                overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar:
          const AdminBottomNav(currentRoute: AppRoutes.adminStudents),
    );
  }
}
