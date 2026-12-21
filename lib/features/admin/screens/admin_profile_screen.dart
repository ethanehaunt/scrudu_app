import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';

class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeProvider);


    final initials = user.name
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Hero ─────────────────────────────────────────────────
              Container(
                color: context.colors.surface,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding, AppSpacing.xl,
                    AppSpacing.screenPadding, AppSpacing.xl),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: context.colors.primary),
                      child: Center(
                        child: Text(initials,
                            style: context.ts.h2.copyWith(
                                color: context.colors.onPrimary,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(user.name, style: context.ts.h3),
                    const SizedBox(height: AppSpacing.xs),
                    Text(user.email,
                        style: context.ts.bodySmall
                            .copyWith(color: context.colors.textSecondary)),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: context.colors.primary.withValues(alpha: 0.1),
                        borderRadius: AppRadius.fullRadius,
                        border: Border.all(
                            color: context.colors.primary.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.shield_outlined,
                              color: context.colors.primary, size: 14),
                          const SizedBox(width: 4),
                          Text('Admin',
                              style: context.ts.labelSmall
                                  .copyWith(
                                      color: context.colors.primary,
                                      fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.xl),

              // ── Preferences ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                child: Text('Preferences',
                    style: context.ts.labelMedium
                        .copyWith(color: context.colors.textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: context.colors.border),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      Icon(
                        themeMode == ThemeMode.dark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        color: context.colors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                          child: Text('Dark Mode',
                              style:
                                  context.ts.bodyMedium)),
                      Switch(
                        value: themeMode == ThemeMode.dark,
                        onChanged: (_) {
                          ref.read(themeProvider.notifier).toggle();
                        },
                        activeThumbColor: context.colors.primary,
                        activeTrackColor: context.colors.primary.withValues(alpha: 0.4),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── Account ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                child: Text('Account',
                    style: context.ts.labelMedium
                        .copyWith(color: context.colors.textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Change Password
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: AppRadius.lgRadius,
                    border: Border.all(color: context.colors.border),
                  ),
                  child: _Tile(
                    icon: Icons.lock_outline_rounded,
                    label: 'Change Password',
                    onTap: () => context.push(AppRoutes.changePassword),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Sign Out
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                child: Container(
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: AppRadius.lgRadius,
                    border: Border.all(color: context.colors.border),
                  ),
                  child: _Tile(
                    icon: Icons.logout_rounded,
                    label: 'Sign Out',
                    destructive: true,
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('Sign out?',
                                  style: context.ts.h4),
                              content: Text(
                                  'You will be returned to the login screen.',
                                  style: context.ts.bodyMedium),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, false),
                                    child: const Text('Cancel')),
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, true),
                                    child: Text('Sign Out',
                                        style: TextStyle(
                                            color: context.colors.error))),
                              ],
                            ),
                          ) ??
                          false;
                      if (confirm && context.mounted) {
                        ref.read(authProvider.notifier).logout(context);
                        context.go(AppRoutes.login);
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          const AdminBottomNav(currentRoute: AppRoutes.adminProfile),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool destructive;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive
        ? context.colors.error
        : context.colors.textPrimary;
    final iconColor = destructive
        ? context.colors.error
        : context.colors.textSecondary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
                child: Text(label,
                    style: context.ts.bodyMedium
                        .copyWith(color: color))),
            if (!destructive)
              Icon(Icons.chevron_right,
                  size: 18,
                  color: context.colors.textSecondary),
          ],
        ),
      ),
    );
  }
}
