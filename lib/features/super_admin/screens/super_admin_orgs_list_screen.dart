import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../shared/models/profile_model.dart';
import '../../../shared/widgets/super_admin_bottom_nav.dart';
import '../../../app/router/app_router.dart';

class SuperAdminOrgsListScreen extends ConsumerWidget {
  const SuperAdminOrgsListScreen({super.key});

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
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.go(AppRoutes.superAdminDashboard),
        ),
        title: Text('All Organisations', style: context.ts.h4),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateOrgSheet(context, ref),
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        child: const Icon(Icons.add_rounded),
      ),
      body: orgsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('Error: $e', style: context.ts.bodyMedium),
        ),
        data: (orgs) {
          if (orgs.isEmpty) {
            return Center(
              child: Text('No organisations yet',
                  style: context.ts.bodyMedium
                      .copyWith(color: context.colors.textSecondary)),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(allOrgsProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              itemCount: orgs.length,
              itemBuilder: (context, i) {
                final org = orgs[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _OrgCard(
                      orgId: org.id,
                      orgName: org.name,
                      joinCode: org.joinCode),
                );
              },
            ),
          );
        },
      ),
      bottomNavigationBar:
          const SuperAdminBottomNav(currentRoute: '/super-admin-orgs'),
    );
  }

  void _showCreateOrgSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CreateOrgSheet(parentRef: ref),
    );
  }
}

class _CreateOrgSheet extends ConsumerStatefulWidget {
  final WidgetRef parentRef;

  const _CreateOrgSheet({required this.parentRef});

  @override
  ConsumerState<_CreateOrgSheet> createState() => _CreateOrgSheetState();
}

class _CreateOrgSheetState extends ConsumerState<_CreateOrgSheet> {
  final _formKey = GlobalKey<FormState>();
  final _orgNameCtrl = TextEditingController();
  final _adminNameCtrl = TextEditingController();
  final _adminEmailCtrl = TextEditingController();
  final _adminPasswordCtrl = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _orgNameCtrl.dispose();
    _adminNameCtrl.dispose();
    _adminEmailCtrl.dispose();
    _adminPasswordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await ref.read(supabaseServiceProvider).createOrg(
            orgName: _orgNameCtrl.text.trim(),
            adminName: _adminNameCtrl.text.trim(),
            adminEmail: _adminEmailCtrl.text.trim(),
            adminPassword: _adminPasswordCtrl.text,
          );

      widget.parentRef.invalidate(allOrgsProvider);

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Organisation "${_orgNameCtrl.text.trim()}" created'),
        backgroundColor: context.colors.success,
        behavior: SnackBarBehavior.floating,
      ));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error: $e'),
        backgroundColor: context.colors.error,
        behavior: SnackBarBehavior.floating,
      ));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: context.colors.border,
                    borderRadius: AppRadius.fullRadius,
                  ),
                ),
              ),
              Text('Create Organisation', style: context.ts.h4),
              const SizedBox(height: AppSpacing.xl),

              Text('Organisation', style: context.ts.labelMedium),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _orgNameCtrl,
                style: context.ts.bodyLarge,
                decoration: InputDecoration(
                  labelText: 'Organisation Name',
                  prefixIcon: Icon(Icons.domain_outlined,
                      color: context.colors.textSecondary),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.xxl),

              Text('Admin Account', style: context.ts.labelMedium),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _adminNameCtrl,
                style: context.ts.bodyLarge,
                decoration: InputDecoration(
                  labelText: 'Admin Name',
                  prefixIcon: Icon(Icons.person_outline,
                      color: context.colors.textSecondary),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _adminEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: context.ts.bodyLarge,
                decoration: InputDecoration(
                  labelText: 'Admin Email',
                  prefixIcon: Icon(Icons.email_outlined,
                      color: context.colors.textSecondary),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (!v.contains('@')) return 'Invalid email';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _adminPasswordCtrl,
                obscureText: _obscurePassword,
                style: context.ts.bodyLarge,
                decoration: InputDecoration(
                  labelText: 'Admin Password',
                  prefixIcon: Icon(Icons.lock_outline_rounded,
                      color: context.colors.textSecondary),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: context.colors.textSecondary,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  if (v.length < 8) return 'Min 8 characters';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'The admin will be prompted to change this password on first login.',
                style: context.ts.labelSmall
                    .copyWith(color: context.colors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.xxl),

              SizedBox(
                height: AppSpacing.buttonHeightLarge,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text('Create Organisation',
                          style: context.ts.button),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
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
            '${AppRoutes.superAdminOrgDetailPath(orgId)}?from=orgs'),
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
