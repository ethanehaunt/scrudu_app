import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';

class AdminClassListScreen extends ConsumerWidget {
  const AdminClassListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final classesAsync = ref.watch(classesProvider);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Classes', style: AppTextStyles.h4(isDark: isDark)),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: primaryColor),
            onPressed: () => _showCreateSheet(context, ref, isDark, primaryColor, bgColor, borderColor),
          ),
        ],
      ),
      bottomNavigationBar: const AdminBottomNav(currentRoute: AppRoutes.adminClasses),
      body: classesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (classes) {
          if (classes.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.class_outlined, size: 48, color: textSecondary),
                  const SizedBox(height: AppSpacing.md),
                  Text('No classes yet',
                      style: AppTextStyles.bodyLarge(isDark: isDark)
                          .copyWith(color: textSecondary)),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    onPressed: () => _showCreateSheet(context, ref, isDark, primaryColor, bgColor, borderColor),
                    icon: Icon(Icons.add, color: primaryColor),
                    label: Text('Create Class',
                        style: TextStyle(color: primaryColor)),
                  ),
                ],
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            itemCount: classes.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final c = classes[i];
              return InkWell(
                onTap: () => context.push(AppRoutes.adminClassDetailPath(c.id)),
                borderRadius: AppRadius.mdRadius,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: AppRadius.mdRadius,
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          borderRadius: AppRadius.smRadius,
                        ),
                        child: Icon(Icons.class_outlined,
                            color: primaryColor, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name,
                                style: AppTextStyles.bodyMedium(isDark: isDark)
                                    .copyWith(fontWeight: FontWeight.w600)),
                            Text(
                              '${c.teachers.length} teacher${c.teachers.length != 1 ? 's' : ''} · '
                              '${c.students.length} student${c.students.length != 1 ? 's' : ''}',
                              style: AppTextStyles.bodySmall(isDark: isDark)
                                  .copyWith(color: textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: textSecondary, size: 20),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showCreateSheet(BuildContext context, WidgetRef ref, bool isDark,
      Color primaryColor, Color bgColor, Color borderColor) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.lg,
            AppSpacing.screenPadding,
            MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Create Class',
                style: AppTextStyles.bodyLarge(isDark: isDark)
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: ctrl,
              autofocus: true,
              style: AppTextStyles.bodyMedium(isDark: isDark),
              decoration: const InputDecoration(hintText: 'e.g. Grade 10 Science'),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: AppSpacing.buttonHeightLarge,
              child: ElevatedButton(
                onPressed: () async {
                  final name = ctrl.text.trim();
                  if (name.isEmpty) return;
                  final adminId = ref.read(currentUserProvider).id;
                  Navigator.of(context).pop();
                  try {
                    final c = await ref
                        .read(supabaseServiceProvider)
                        .createClass(name, adminId);
                    ref.read(classesProvider.notifier).addClass(c);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to create class: $e'),
                            behavior: SnackBarBehavior.floating),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: AppColors.textInverseLight,
                  shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonRadius),
                ),
                child: Text('Create', style: AppTextStyles.button()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
