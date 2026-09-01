import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../shared/widgets/student_bottom_nav.dart';

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = context.isDarkMode;
    final user = ref.watch(currentUserProvider);
    final attempts = ref.watch(currentStudentAttemptsProvider);
    final themeMode = ref.watch(themeProvider);

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final initials = user.name
        .split(' ')
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    final passCount = attempts.where((a) => a.percentage >= 70).length;
    final avgScore = attempts.isEmpty
        ? 0.0
        : attempts.fold<double>(0, (s, a) => s + a.percentage) / attempts.length;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Profile hero ──────────────────────────────────────────────
              Container(
                color: surfaceColor,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.xl,
                  AppSpacing.screenPadding,
                  AppSpacing.xl,
                ),
                child: Column(
                  children: [
                    // Avatar
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryColor,
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: AppTextStyles.h2(isDark: false).copyWith(
                            color: AppColors.textInverseLight,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    Text(
                      user.name,
                      style: AppTextStyles.h3(isDark: isDark),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      user.email,
                      style: AppTextStyles.bodySmall(isDark: isDark)
                          .copyWith(color: textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Role badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        borderRadius: AppRadius.fullRadius,
                        border: Border.all(
                          color: primaryColor.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.school_outlined,
                              color: primaryColor, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Student',
                            style: AppTextStyles.labelSmall(isDark: isDark)
                                .copyWith(
                              color: primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Quick stats ───────────────────────────────────────────────
              Container(
                margin: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.xl,
                  AppSpacing.screenPadding,
                  0,
                ),
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    _StatItem(
                      value: '${attempts.length}',
                      label: 'Exams Taken',
                      isDark: isDark,
                    ),
                    _Divider(color: borderColor),
                    _StatItem(
                      value: '$passCount',
                      label: 'Passed',
                      isDark: isDark,
                    ),
                    _Divider(color: borderColor),
                    _StatItem(
                      value: '${avgScore.toStringAsFixed(0)}%',
                      label: 'Avg Score',
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // ── Preferences section ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                child: Text('Preferences',
                    style: AppTextStyles.labelMedium(isDark: isDark)
                        .copyWith(color: textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),

              _SettingsGroup(
                surfaceColor: surfaceColor,
                borderColor: borderColor,
                children: [
                  _ToggleTile(
                    icon: isDark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    label: 'Dark Mode',
                    value: themeMode == ThemeMode.dark,
                    isDark: isDark,
                    onChanged: (_) {
                      ref.read(themeProvider.notifier).toggle();
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              
              // ── Account section ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding),
                child: Text('Account',
                    style: AppTextStyles.labelMedium(isDark: isDark)
                        .copyWith(color: textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),

              // ── Danger zone ───────────────────────────────────────────────
              _SettingsGroup(
                  surfaceColor: surfaceColor,
                  borderColor: borderColor,
                  children: [
                    _ActionTile(
                      icon: Icons.logout_rounded,
                      label: 'Sign Out',
                      isDark: isDark,
                      destructive: true,
                      onTap: () async {
                        final confirm = await _confirmSignOut(context, isDark);
                        if (confirm && context.mounted) {
                          ref.read(authProvider.notifier).logout(context);
                          context.go(AppRoutes.login);
                        }
                      },
                    ),
                  ],
              ),
              const SizedBox(height: AppSpacing.xxxl),
            ],
          ),
        ),
      ),
      bottomNavigationBar:
          const StudentBottomNav(currentRoute: '/student-profile'),
    );
  }

  Future<bool> _confirmSignOut(BuildContext context, bool isDark) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Sign out?',
                style: AppTextStyles.h4(isDark: isDark)),
            content: Text('You will be returned to the login screen.',
                style: AppTextStyles.bodyMedium(isDark: isDark)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Sign Out',
                    style: TextStyle(color: AppColors.errorLight)),
              ),
            ],
          ),
        ) ??
        false;
  }
}

// ── Helpers ─────────────────────────────────────────────────────────────────

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final bool isDark;

  const _StatItem({
    required this.value,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value, style: AppTextStyles.h3(isDark: isDark)),
            const SizedBox(height: AppSpacing.xs),
            Text(label,
                style: AppTextStyles.labelSmall(isDark: isDark),
                textAlign: TextAlign.center),
          ],
        ),
      );
}

class _Divider extends StatelessWidget {
  final Color color;
  const _Divider({required this.color});

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 40, color: color);
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  final Color surfaceColor;
  final Color borderColor;

  const _SettingsGroup({
    required this.children,
    required this.surfaceColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: AppRadius.lgRadius,
          border: Border.all(color: borderColor),
        ),
        child: ClipRRect(
          borderRadius: AppRadius.lgRadius,
          child: Column(children: children),
        ),
      );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final bool destructive;
  final VoidCallback onTap;

  const _ActionTile({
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
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Text(label,
                  style: AppTextStyles.bodyMedium(isDark: isDark)
                      .copyWith(color: color)),
            ),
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

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final bool isDark;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.isDark,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final primary = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Text(label,
                style: AppTextStyles.bodyMedium(isDark: isDark)),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: primary,
            activeTrackColor: primary.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}
