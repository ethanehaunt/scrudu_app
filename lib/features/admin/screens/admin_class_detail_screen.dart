import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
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
      BuildContext context, ClassModel cls) async {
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
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => _AddMemberSheet(
          classId: widget.classId,
          available: available,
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
    final classAsync = ref.watch(classDetailProvider(widget.classId));

    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, size: 28,
              color: context.colors.textPrimary),
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.adminClasses),
        ),
        title: classAsync.when(
          data: (c) => Text(c.name, style: context.ts.h4),
          loading: () => Text('Class', style: context.ts.h4),
          error: (_, __) => Text('Class', style: context.ts.h4),
        ),
        actions: [
          classAsync.when(
            data: (c) => IconButton(
              icon: Icon(Icons.edit_outlined, color: context.colors.primary),
              onPressed: () => _showRenameSheet(context, c),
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
                : Icon(Icons.delete_outline, color: context.colors.error),
            onPressed: _isDeleting
                ? null
                : () => _confirmDelete(context),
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
                action: TextButton.icon(
                  onPressed: () => _addMember(context, cls),
                  icon: Icon(Icons.person_add_outlined, size: 16, color: context.colors.primary),
                  label: Text('Add', style: TextStyle(color: context.colors.primary, fontSize: 13)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (cls.teachers.isEmpty)
                const _EmptyHint(text: 'No teachers in this class')
              else
                ...cls.teachers.map((p) => _MemberTile(
                      profile: p,
                      onRemove: () => _removeMember(cls, p),
                    )),

              const SizedBox(height: AppSpacing.xl),
              _SectionHeader(
                title: 'Students (${cls.students.length})',
                action: TextButton.icon(
                  onPressed: () => _addMember(context, cls),
                  icon: Icon(Icons.person_add_outlined, size: 16, color: context.colors.primary),
                  label: Text('Add', style: TextStyle(color: context.colors.primary, fontSize: 13)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (cls.students.isEmpty)
                const _EmptyHint(text: 'No students in this class')
              else
                ...cls.students.map((p) => _MemberTile(
                      profile: p,
                      onRemove: () => _removeMember(cls, p),
                    )),
            ],
          );
        },
      ),
      floatingActionButton: classAsync.maybeWhen(
        data: (cls) => FloatingActionButton.extended(
          onPressed: () => _addMember(context, cls),
          backgroundColor: context.colors.primary,
          foregroundColor: context.colors.onPrimary,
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

  void _showRenameSheet(BuildContext context, ClassModel cls) {
    final ctrl = TextEditingController(text: cls.name);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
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
                style: context.ts.bodyLarge
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: ctrl,
              autofocus: true,
              style: context.ts.bodyMedium,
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
                  backgroundColor: context.colors.primary,
                  foregroundColor: context.colors.onPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.buttonRadius),
                ),
                child: Text('Save', style: context.ts.button),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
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
            child: Text('Delete', style: TextStyle(color: context.colors.error)),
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
  final VoidCallback onAdded;
  const _AddMemberSheet(
      {required this.classId,
      required this.available,
      required this.onAdded});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return Column(
      children: [
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(color: context.colors.border, borderRadius: AppRadius.fullRadius),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenPadding,
              AppSpacing.lg, AppSpacing.screenPadding, AppSpacing.md),
          child: Row(
            children: [
              Text('Add Member',
                  style: context.ts.bodyLarge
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
                    color: context.colors.surface,
                    borderRadius: AppRadius.smRadius,
                    border: Border.all(color: context.colors.border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: context.colors.primary.withValues(alpha: 0.1),
                        child: Text(
                          p.name.isNotEmpty ? p.name[0].toUpperCase() : '?',
                          style: TextStyle(color: context.colors.primary, fontSize: 13,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: context.ts.bodySmall
                                    .copyWith(fontWeight: FontWeight.w600)),
                            Text(p.role.name,
                                style: context.ts.labelSmall
                                    .copyWith(color: context.colors.textSecondary)),
                          ],
                        ),
                      ),
                      Icon(Icons.add_circle_outline, color: context.colors.primary, size: 20),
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
  final Widget? action;
  const _SectionHeader({required this.title, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title,
            style: context.ts.bodyLarge
                .copyWith(fontWeight: FontWeight.w700, fontSize: 14)),
        const Spacer(),
        if (action != null) action!,
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint(
      {required this.text});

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

class _MemberTile extends StatelessWidget {
  final ProfileModel profile;
  final VoidCallback onRemove;
  const _MemberTile(
      {required this.profile,
      required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: AppRadius.smRadius,
        border: Border.all(color: context.colors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: context.colors.textSecondary.withValues(alpha: 0.15),
            child: Text(
              profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                  color: context.colors.textSecondary),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(profile.name,
                style: context.ts.bodySmall
                    .copyWith(fontWeight: FontWeight.w500)),
          ),
          IconButton(
            icon: Icon(Icons.remove_circle_outline, color: context.colors.error, size: 18),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
