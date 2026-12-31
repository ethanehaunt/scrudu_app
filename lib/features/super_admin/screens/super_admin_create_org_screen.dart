import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';
import '../../../app/router/app_router.dart';

class SuperAdminCreateOrgScreen extends ConsumerStatefulWidget {
  const SuperAdminCreateOrgScreen({super.key});

  @override
  ConsumerState<SuperAdminCreateOrgScreen> createState() =>
      _SuperAdminCreateOrgScreenState();
}

class _SuperAdminCreateOrgScreenState
    extends ConsumerState<SuperAdminCreateOrgScreen> {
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

      ref.invalidate(allOrgsProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Organisation "${_orgNameCtrl.text.trim()}" created'),
        backgroundColor: context.colors.success,
        behavior: SnackBarBehavior.floating,
      ));
      context.go(AppRoutes.superAdminDashboard);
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
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        foregroundColor: context.colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left_rounded, size: 28),
          onPressed: () => context.go(AppRoutes.superAdminOrgsList),
        ),
        title: Text('Create Organisation', style: context.ts.h4),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
              ],
            ),
        ),
      ),
    );
  }
}
