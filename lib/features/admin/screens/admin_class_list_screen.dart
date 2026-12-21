import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';

class AdminClassListScreen extends ConsumerWidget {
  const AdminClassListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final classesAsync = ref.watch(classesProvider);

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Classes', style: context.ts.h4),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: context.colors.primary),
            onPressed: () => _showCreateSheet(context, ref),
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
                  Icon(Icons.class_outlined, size: 48, color: context.colors.textSecondary),
                  const SizedBox(height: AppSpacing.md),
                  Text('No classes yet',
                      style: context.ts.bodyLarge
                          .copyWith(color: context.colors.textSecondary)),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    onPressed: () => _showCreateSheet(context, ref),
                    icon: Icon(Icons.add, color: context.colors.primary),
                    label: Text('Create Class',
                        style: TextStyle(color: context.colors.primary)),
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
                    color: context.colors.surface,
                    borderRadius: AppRadius.mdRadius,
                    border: Border.all(color: context.colors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: context.colors.primary.withValues(alpha: 0.1),
                          borderRadius: AppRadius.smRadius,
                        ),
                        child: Icon(Icons.class_outlined,
                            color: context.colors.primary, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name,
                                style: context.ts.bodyMedium
                                    .copyWith(fontWeight: FontWeight.w600)),
                            Text(
                              '${c.teachers.length} teacher${c.teachers.length != 1 ? 's' : ''} · '
                              '${c.students.length} student${c.students.length != 1 ? 's' : ''}',
                              style: context.ts.bodySmall
                                  .copyWith(color: context.colors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: context.colors.textSecondary, size: 20),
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

  void _showCreateSheet(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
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
                style: context.ts.bodyLarge
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: ctrl,
              autofocus: true,
              style: context.ts.bodyMedium,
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
                  backgroundColor: context.colors.primary,
                  foregroundColor: context.colors.onPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonRadius),
                ),
                child: Text('Create', style: context.ts.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
