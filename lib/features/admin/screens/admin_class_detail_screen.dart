import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../app/router/app_router.dart';
import '../../../shared/models/class_model.dart';
import '../../../shared/models/profile_model.dart';

class AdminClassDetailScreen extends ConsumerStatefulWidget {
  final String classId;
  const AdminClassDetailScreen({super.key, required this.classId});

  @override
  ConsumerState<AdminClassDetailScreen> createState() =>
      _AdminClassDetailScreenState();
}

class _AdminClassDetailScreenState
    extends ConsumerState<AdminClassDetailScreen> {
  bool _isDeleting = false;

  Future<void> _addMember(
      BuildContext context, ClassModel cls, bool isDark, Color primaryColor) async {
    final allProfiles =
        await ref.read(supabaseServiceProvider).fetchAllProfiles();
    final existing = {...cls.teachers.map((p) => p.id), ...cls.students.map((p) => p.id)};
    final available = allProfiles
        .where((p) => !existing.contains(p.id) && p.role != UserRole.admin)
        .toList();

    if (!context.mounted) return;
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No more users to add'),
            behavior: SnackBarBehavior.floating),
      );
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => _AddMemberSheet(
          classId: widget.classId,
          available: available,
          isDark: isDark,
          primaryColor: primaryColor,
          onAdded: () {
            ref.invalidate(classDetailProvider(widget.classId));
            ref.read(classesProvider.notifier).reload();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final errorColor = isDark ? AppColors.errorDark : AppColors.errorLight;

    final classAsync = ref.watch(classDetailProvider(widget.classId));

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, size: 28,
              color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.adminClasses),
        ),
        title: classAsync.when(
          data: (c) => Text(c.name, style: AppTextStyles.h4(isDark: isDark)),
          loading: () => Text('Class', style: AppTextStyles.h4(isDark: isDark)),
          error: (_, __) => Text('Class', style: AppTextStyles.h4(isDark: isDark)),
        ),
        actions: [
          classAsync.when(
            data: (c) => IconButton(
              icon: Icon(Icons.edit_outlined, color: primaryColor),
              onPressed: () => _showRenameSheet(context, c, isDark, primaryColor),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          IconButton(
            icon: _isDeleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(Icons.delete_outline, color: errorColor),
            onPressed: _isDeleting
                ? null
                : () => _confirmDelete(context, isDark, errorColor),
          ),
        ],
      ),
      body: classAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (cls) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              _SectionHeader(
                title: 'Teachers (${cls.teachers.length})',
                isDark: isDark,
                action: TextButton.icon(
                  onPressed: () => _addMember(context, cls, isDark, primaryColor),
                  icon: Icon(Icons.person_add_outlined, size: 16, color: primaryColor),
                  label: Text('Add', style: TextStyle(color: primaryColor, fontSize: 13)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (cls.teachers.isEmpty)
                _EmptyHint(text: 'No teachers in this class', isDark: isDark, textSecondary: textSecondary)
              else
                ...cls.teachers.map((p) => _MemberTile(
                      profile: p,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      textSecondary: textSecondary,
                      errorColor: errorColor,
                      onRemove: () => _removeMember(cls, p),
                    )),

              const SizedBox(height: AppSpacing.xl),
              _SectionHeader(
                title: 'Students (${cls.students.length})',
                isDark: isDark,
                action: TextButton.icon(
                  onPressed: () => _addMember(context, cls, isDark, primaryColor),
                  icon: Icon(Icons.person_add_outlined, size: 16, color: primaryColor),
                  label: Text('Add', style: TextStyle(color: primaryColor, fontSize: 13)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (cls.students.isEmpty)
                _EmptyHint(text: 'No students in this class', isDark: isDark, textSecondary: textSecondary)
              else
                ...cls.students.map((p) => _MemberTile(
                      profile: p,
                      isDark: isDark,
                      surfaceColor: surfaceColor,
                      borderColor: borderColor,
                      textSecondary: textSecondary,
                      errorColor: errorColor,
                      onRemove: () => _removeMember(cls, p),
                    )),
            ],
          );
        },
      ),
      floatingActionButton: classAsync.maybeWhen(
        data: (cls) => FloatingActionButton.extended(
          onPressed: () => _addMember(context, cls, isDark, primaryColor),
          backgroundColor: primaryColor,
          foregroundColor: AppColors.textInverseLight,
          icon: const Icon(Icons.person_add_outlined),
          label: const Text('Add Member'),
        ),
        orElse: () => null,
      ),
    );
  }

  Future<void> _removeMember(ClassModel cls, ProfileModel profile) async {
    try {
      await ref
          .read(supabaseServiceProvider)
          .removeClassMember(widget.classId, profile.id);
      ref.invalidate(classDetailProvider(widget.classId));
      ref.read(classesProvider.notifier).reload();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove member: $e'),
              behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  void _showRenameSheet(BuildContext context, ClassModel cls, bool isDark, Color primaryColor) {
    final ctrl = TextEditingController(text: cls.name);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.lg,
            AppSpacing.screenPadding,
            MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rename Class',
                style: AppTextStyles.bodyLarge(isDark: isDark)
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: ctrl,
              autofocus: true,
              style: AppTextStyles.bodyMedium(isDark: isDark),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: AppSpacing.buttonHeightLarge,
              child: ElevatedButton(
                onPressed: () async {
                  final name = ctrl.text.trim();
                  if (name.isEmpty) return;
                  Navigator.of(ctx).pop();
                  try {
                    await ref
                        .read(supabaseServiceProvider)
                        .updateClassName(widget.classId, name);
                    ref.invalidate(classDetailProvider(widget.classId));
                    ref.read(classesProvider.notifier).reload();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to rename: $e'),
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
                child: Text('Save', style: AppTextStyles.button()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, bool isDark, Color errorColor) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Class'),
        content: const Text(
            'This will remove the class and unlink all its exams. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Delete', style: TextStyle(color: errorColor)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _isDeleting = true);
    try {
      await ref.read(supabaseServiceProvider).deleteClass(widget.classId);
      ref.read(classesProvider.notifier).removeClass(widget.classId);
      if (mounted) context.canPop() ? context.pop() : context.go(AppRoutes.adminClasses);
    } catch (e) {
      if (mounted) {
        setState(() => _isDeleting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete: $e'),
              behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}

// ── Add Member Sheet ───────────────────────────────────────────────────────────

class _AddMemberSheet extends ConsumerWidget {
  final String classId;
  final List<ProfileModel> available;
  final bool isDark;
  final Color primaryColor;
  final VoidCallback onAdded;
  const _AddMemberSheet(
      {required this.classId,
      required this.available,
      required this.isDark,
      required this.primaryColor,
      required this.onAdded});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Column(
      children: [
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(color: borderColor, borderRadius: AppRadius.fullRadius),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
              AppSpacing.lg, AppSpacing.screenPadding, AppSpacing.md),
          child: Row(
            children: [
              Text('Add Member',
                  style: AppTextStyles.bodyLarge(isDark: isDark)
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding, 0,
                AppSpacing.screenPadding, AppSpacing.xxxl),
            itemCount: available.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.xs),
            itemBuilder: (_, i) {
              final p = available[i];
              return InkWell(
                onTap: () async {
                  Navigator.of(context).pop();
                  try {
                    await ref
                        .read(supabaseServiceProvider)
                        .addClassMember(classId, p.id);
                    onAdded();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to add member: $e'),
                            behavior: SnackBarBehavior.floating),
                      );
                    }
                  }
                },
                borderRadius: AppRadius.smRadius,
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: AppRadius.smRadius,
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: primaryColor.withValues(alpha: 0.1),
                        child: Text(
                          p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
                          style: TextStyle(color: primaryColor, fontSize: 13,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: AppTextStyles.bodySmall(isDark: isDark)
                                    .copyWith(fontWeight: FontWeight.w600)),
                            Text(p.role.name,
                                style: AppTextStyles.labelSmall(isDark: isDark)
                                    .copyWith(color: textSecondary)),
                          ],
                        ),
                      ),
                      Icon(Icons.add_circle_outline, color: primaryColor, size: 20),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool isDark;
  final Widget? action;
  const _SectionHeader({required this.title, required this.isDark, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title,
            style: AppTextStyles.bodyLarge(isDark: isDark)
                .copyWith(fontWeight: FontWeight.w700, fontSize: 14)),
        const Spacer(),
        if (action != null) action!,
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  final bool isDark;
  final Color textSecondary;
  const _EmptyHint(
      {required this.text, required this.isDark, required this.textSecondary});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text(text,
          style: AppTextStyles.bodySmall(isDark: isDark)
              .copyWith(color: textSecondary)),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final ProfileModel profile;
  final bool isDark;
  final Color surfaceColor;
  final Color borderColor;
  final Color textSecondary;
  final Color errorColor;
  final VoidCallback onRemove;
  const _MemberTile(
      {required this.profile,
      required this.isDark,
      required this.surfaceColor,
      required this.borderColor,
      required this.textSecondary,
      required this.errorColor,
      required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: AppRadius.smRadius,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: textSecondary.withValues(alpha: 0.15),
            child: Text(
              profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                  color: textSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(profile.name,
                style: AppTextStyles.bodySmall(isDark: isDark)
                    .copyWith(fontWeight: FontWeight.w500)),
          ),
          IconButton(
            icon: Icon(Icons.remove_circle_outline, color: errorColor, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
