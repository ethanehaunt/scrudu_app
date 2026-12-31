import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/models/profile_model.dart';
import '../../../app/router/app_router.dart' show AppRoutes;

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.slow,
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    Future.delayed(const Duration(milliseconds: 1500), () async {
      if (!mounted) return;
      final supabase = Supabase.instance.client;
      final session = supabase.auth.currentSession;

      if (session == null) {
        if (mounted) context.go(AppRoutes.login);
        return;
      }

      try {
        final data = await supabase
            .from('profiles')
            .select()
            .eq('id', session.user.id)
            .single();
        final profile = ProfileModel.fromJson(data);
        ref.read(currentUserProvider.notifier).state = profile;
        if (mounted) {
          if (profile.role == UserRole.superAdmin) {
            context.go(AppRoutes.superAdminDashboard);
          } else if (profile.role == UserRole.admin) {
            context.go(AppRoutes.adminDashboard);
          } else if (profile.role == UserRole.teacher) {
            context.go(AppRoutes.teacherDashboard);
          } else {
            context.go(AppRoutes.studentDashboard);
          }
        }
      } catch (_) {
        if (mounted) context.go(AppRoutes.login);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: context.colors.primary,
      body: FadeTransition(
        opacity: _fadeIn,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: context.colors.onPrimary.withValues(alpha: 0.15),
                  borderRadius: AppRadius.xxlRadius,
                ),
                child: Icon(
                  Icons.school_rounded,
                  size: 48,
                  color: context.colors.onPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Scrúdú',
                style: context.ts.h1.copyWith(
                  color: context.colors.onPrimary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Online Examination Platform',
                style: context.ts.bodyMedium.copyWith(
                  color: context.colors.onPrimary.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: AppSpacing.huge),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation(
                    context.colors.onPrimary.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
