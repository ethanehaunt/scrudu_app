import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';
import '../../../app/router/app_router.dart';

class AdminOrgScreen extends ConsumerWidget {
  const AdminOrgScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orgAsync = ref.watch(orgProvider);


    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: AppSpacing.screenPadding,
        automaticallyImplyLeading: false,
        title: Text('Organisation', style: context.ts.h4),
      ),
      bottomNavigationBar: AdminBottomNav(currentRoute: AppRoutes.adminOrg),
      body: orgAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Failed to load: $e',
              style: context.ts.bodyMedium),
        ),
        data: (org) {
          if (org == null) {
            return Center(
              child: Text('No organisation found.',
                  style: context.ts.bodyMedium),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              // ── Org Name card ─────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: context.colors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: context.colors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.domain_outlined,
                              color: context.colors.primary, size: 22),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(org.name,
                                  style: context.ts.h4),
                              Text('Organisation',
                                  style: context.ts.labelSmall
                                      .copyWith(color: context.colors.textSecondary)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.edit_outlined,
                              size: 18, color: context.colors.primary),
                          tooltip: 'Rename',
                          onPressed: () =>
                              _showRenameSheet(context, ref, org.name),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── Join Code card ────────────────────────────────────────
              Text('Student Join Code',
                  style: context.ts.bodyLarge
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Share this code with students when they sign up.',
                style: context.ts.bodySmall
                    .copyWith(color: context.colors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: context.colors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      org.joinCode,
                      style: context.ts.h2.copyWith(
                        letterSpacing: 6,
                        color: context.colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                              ClipboardData(text: org.joinCode));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Code copied to clipboard'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy_outlined, size: 16),
                        label: const Text('Copy Code'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: context.colors.primary,
                          side: BorderSide(
                              color: context.colors.primary.withValues(alpha: 0.4)),
                          shape: RoundedRectangleBorder(
                              borderRadius: AppRadius.buttonRadius),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── Info row ──────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: context.colors.primary.withValues(alpha: 0.06),
                  borderRadius: AppRadius.mdRadius,
                  border: Border.all(
                      color: context.colors.primary.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: context.colors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Students enter this code on the signup screen. Teachers are invited directly by you.',
                        style: context.ts.bodySmall
                            .copyWith(color: context.colors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showRenameSheet(
      BuildContext context, WidgetRef ref, String current) {
    final ctrl = TextEditingController(text: current);
    final formKey = GlobalKey<FormState>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor:
          context.colors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            AppSpacing.lg,
            AppSpacing.screenPadding,
            AppSpacing.xl +
                MediaQuery.of(ctx).viewInsets.bottom),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Rename Organisation',
                  style: context.ts.h4),
              const SizedBox(height: AppSpacing.xl),
              TextFormField(
                controller: ctrl,
                autofocus: true,
                style: context.ts.bodyMedium,
                decoration: const InputDecoration(
                    hintText: 'Organisation name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                height: AppSpacing.buttonHeightLarge,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.of(ctx).pop();
                    await ref
                        .read(orgProvider.notifier)
                        .rename(ctrl.text.trim());
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Organisation renamed'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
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
      ),
    );
  }
}
