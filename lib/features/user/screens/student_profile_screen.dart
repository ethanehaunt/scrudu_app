import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../app/router/app_router.dart';
import '../../../features/auth/providers/auth_providers.dart';
import '../../../shared/widgets/student_bottom_nav.dart';

class StudentProfileScreen extends ConsumerWidget {
  const StudentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final attempts = ref.watch(currentStudentAttemptsProvider);
    final themeMode = ref.watch(themeProvider);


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
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Profile hero ──────────────────────────────────────────────
              Container(
                color: context.colors.surface,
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
                        color: context.colors.primary,
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: context.ts.h2.copyWith(
                            color: context.colors.textInverse,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    Text(
                      user.name,
                      style: context.ts.h3,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      user.email,
                      style: context.ts.bodySmall
                          .copyWith(color: context.colors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Role badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.primary.withValues(alpha: 0.1),
                        borderRadius: AppRadius.fullRadius,
                        border: Border.all(
                          color: context.colors.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.school_outlined,
                              color: context.colors.primary, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'Student',
                            style: context.ts.labelSmall
                                .copyWith(
                              color: context.colors.primary,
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
                  color: context.colors.surface,
                  borderRadius: AppRadius.lgRadius,
                  border: Border.all(color: context.colors.border),
                ),
                child: Row(
                  children: [
                    _StatItem(
                      value: '${attempts.length}',
                      label: 'Exams Taken',
                    ),
                    _Divider(color: context.colors.border),
                    _StatItem(
                      value: '$passCount',
                      label: 'Passed',
                    ),
                    _Divider(color: context.colors.border),
                    _StatItem(
                      value: '${avgScore.toStringAsFixed(0)}%',
                      label: 'Avg Score',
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
                    style: context.ts.labelMedium
                        .copyWith(color: context.colors.textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),

              _SettingsGroup(
                surfaceColor: context.colors.surface,
                borderColor: context.colors.border,
                children: [
                  _ToggleTile(
                    icon: Theme.of(context).brightness == Brightness.dark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    label: 'Dark Mode',
                    value: themeMode == ThemeMode.dark,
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
                    style: context.ts.labelMedium
                        .copyWith(color: context.colors.textSecondary)),
              ),
              const SizedBox(height: AppSpacing.sm),

              // ── Danger zone ───────────────────────────────────────────────
              _SettingsGroup(
                  surfaceColor: context.colors.surface,
                  borderColor: context.colors.border,
                  children: [
                    _ActionTile(
                      icon: Icons.logout_rounded,
                      label: 'Sign Out',
                      destructive: true,
                      onTap: () async {
                        final confirm = await _confirmSignOut(context);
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

  Future<bool> _confirmSignOut(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text('Sign out?',
                style: context.ts.h4),
            content: Text('You will be returned to the login screen.',
                style: context.ts.bodyMedium),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text('Sign Out',
                    style: TextStyle(color: context.colors.error)),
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

  const _StatItem({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(
          children: [
            Text(value, style: context.ts.h3),
            const SizedBox(height: AppSpacing.xs),
            Text(label,
                style: context.ts.labelSmall,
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
          color: context.colors.surface,
          borderRadius: AppRadius.lgRadius,
          border: Border.all(color: context.colors.border),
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
  final bool destructive;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive
        ? context.colors.error
        : (context.colors.textPrimary);
    final iconColor = destructive
        ? context.colors.error
        : (context.colors.textSecondary);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        child: Row(
          children: [
            Icon(icon, color: context.colors.textSecondary, size: 20),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Text(label,
                  style: context.ts.bodyMedium
                      .copyWith(color: color)),
            ),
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

class _ToggleTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(icon, color: context.colors.textSecondary, size: 20),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Text(label,
                style: context.ts.bodyMedium),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: context.colors.primary,
            activeTrackColor: context.colors.primary.withValues(alpha: 0.4),
          ),
        ],
      ),
    );
  }
}
