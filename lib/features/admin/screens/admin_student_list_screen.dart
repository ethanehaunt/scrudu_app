import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';

class AdminStudentListScreen extends ConsumerWidget {
  const AdminStudentListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final students = ref.watch(studentProfilesProvider);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Students', style: AppTextStyles.h4(isDark: isDark)),
        centerTitle: false,
      ),
      body: students.isEmpty
          ? Center(
              child: Text(
                'No students yet.',
                style: AppTextStyles.bodyMedium(isDark: isDark)
                    .copyWith(color: textSecondary),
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
                          color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: AppTextStyles.labelMedium(isDark: isDark)
                                .copyWith(
                                    color: const Color(0xFF2563EB),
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
