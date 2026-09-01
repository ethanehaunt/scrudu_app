import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../shared/widgets/admin_bottom_nav.dart';

class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final user = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeProvider);

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final initials = user.name
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Hero ─────────────────────────────────────────────────
              Container(
                color: surfaceColor,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding, AppSpacing.xl,
                    AppSpacing.screenPadding, AppSpacing.xl),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: primaryColor),
                      child: Center(
                        child: Text(initials,
                            style: AppTextStyles.h2(isDark: false).copyWith(
                                color: AppColors.textInverseLight,
                                fontWeight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(user.name, style: AppTextStyles.h3(isDark: isDark)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(user.email,
                        style: AppTextStyles.bodySmall(isDark: isDark)
                            .copyWith(color: textSecondary)),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: AppRadius.fullRadius,
                        border: Border.all(
                            color: primaryColor.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.shield_outlined,
                              color: primaryColor, size: 14),
                          const SizedBox(width: 4),
                          Text('Admin',
                              style: AppTextStyles.labelSmall(isDark: isDark)
                                  .copyWith(
                                      color: primaryColor,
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
                    style: AppTextStyles.labelMedium(isDark: isDark)
                        .copyWith(color: textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                margin: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: borderColor),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: Row(
                    children: [
                      Icon(
                        isDark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        color: textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                          child: Text('Dark Mode',
                              style:
                                  AppTextStyles.bodyMedium(isDark: isDark))),
                      Switch(
                        value: themeMode == ThemeMode.dark,
                        onChanged: (_) {
                          ref.read(themeProvider.notifier).toggle();
                        },
                        activeThumbColor: primaryColor,
                        activeTrackColor: primaryColor.withValues(alpha: 0.4),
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
                    style: AppTextStyles.labelMedium(isDark: isDark)
                        .copyWith(color: textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Change Password
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                child: Container(
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: AppRadius.lgRadius,
                    border: Border.all(color: borderColor),
                  ),
                  child: _Tile(
                    icon: Icons.lock_outline_rounded,
                    label: 'Change Password',
                    isDark: isDark,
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
                    color: surfaceColor,
                    borderRadius: AppRadius.lgRadius,
                    border: Border.all(color: borderColor),
                  ),
                  child: _Tile(
                    icon: Icons.logout_rounded,
                    label: 'Sign Out',
                    isDark: isDark,
                    destructive: true,
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('Sign out?',
                                  style: AppTextStyles.h4(isDark: isDark)),
                              content: Text(
                                  'You will be returned to the login screen.',
                                  style: AppTextStyles.bodyMedium(
                                      isDark: isDark)),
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
                                            color: AppColors.errorLight))),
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
  final bool isDark;
  final bool destructive;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive
        ? AppColors.errorLight
        : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight);
    final iconColor = destructive
        ? AppColors.errorLight
        : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight);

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
                    style: AppTextStyles.bodyMedium(isDark: isDark)
                        .copyWith(color: color))),
            if (!destructive)
              Icon(Icons.chevron_right,
                  size: 18,
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight),
          ],
        ),
      ),
    );
  }
}
