import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/utils/app_logger.dart';
import '../../../shared/models/profile_model.dart';
import '../../../app/router/app_router.dart';

class AuthState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const AuthState({this.isLoading = false, this.error, this.successMessage});

  AuthState copyWith({bool? isLoading, String? error, String? successMessage}) =>
      AuthState(
        isLoading: isLoading ?? this.isLoading,
        error: error,
        successMessage: successMessage,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;

  AuthNotifier(this._ref) : super(const AuthState());

  void clearState() => state = const AuthState();

  SupabaseClient get _supabase => _ref.read(supabaseClientProvider);

  Future<ProfileModel?> _fetchProfile(String userId) async {
    final data = await _supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return ProfileModel.fromJson(data);
  }

  Future<void> login({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      AppLogger.auth('login attempt', email);
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final userId = response.user?.id;
      if (userId == null) throw Exception('Login failed. Please try again.');

      final profile = await _fetchProfile(userId);
      if (profile == null) throw Exception('Profile not found.');

      _ref.read(currentUserProvider.notifier).state = profile;
      state = const AuthState();
      AppLogger.auth('login success', '${profile.role.name} → ${profile.name}');

      if (!context.mounted) return;

      // If email not confirmed, redirect to OTP verification
      final emailConfirmed =
          response.user?.emailConfirmedAt != null;
      if (!emailConfirmed) {
        context.go(AppRoutes.verifyEmail);
        return;
      }

      // Forced password change (invited teachers)
      if (profile.mustChangePassword) {
        context.go(AppRoutes.changePassword);
        return;
      }

      if (profile.role == UserRole.admin) {
        context.go(AppRoutes.adminDashboard);
      } else if (profile.role == UserRole.teacher) {
        context.go(AppRoutes.teacherDashboard);
      } else {
        context.go(AppRoutes.studentDashboard);
      }
    } on AuthException catch (e) {
      AppLogger.error('login failed', e);
      state = state.copyWith(isLoading: false, error: _friendlyAuthError(e.message));
    } catch (e) {
      AppLogger.error('login error', e);
      state = state.copyWith(isLoading: false, error: 'Network error. Check your connection.');
    }
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? joinCode,
    required BuildContext context,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      AppLogger.auth('signup attempt', '$email (${role.name})');
      final meta = <String, dynamic>{'name': name, 'role': role.name};
      if (joinCode != null && joinCode.isNotEmpty) {
        meta['join_code'] = joinCode;
      }
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: meta,
      );
      final userId = response.user?.id;
      if (userId == null) {
        // Supabase returns null user when email confirmation is required.
        // Treat as success — navigate to login and show a confirmation prompt.
        state = state.copyWith(
          isLoading: false,
          successMessage: 'Account created! Check your email to confirm, then sign in.',
        );
        if (!context.mounted) return;
        context.go(AppRoutes.login);
        return;
      }

      // Trigger creates the profile row; give it a moment then fetch
      await Future.delayed(const Duration(milliseconds: 500));
      final profile = await _fetchProfile(userId);
      if (profile == null) throw Exception('Profile creation failed.');

      _ref.read(currentUserProvider.notifier).state = profile;
      state = const AuthState();
      AppLogger.auth('signup success', '${profile.role.name} → ${profile.name}');

      if (!context.mounted) return;
      context.go(role == UserRole.teacher
          ? AppRoutes.teacherDashboard
          : AppRoutes.studentDashboard);
    } on AuthException catch (e) {
      AppLogger.error('signup failed', e);
      state = state.copyWith(isLoading: false, error: _friendlyAuthError(e.message));
    } catch (e) {
      AppLogger.error('signup error', e);
      state = state.copyWith(isLoading: false, error: 'Network error. Check your connection.');
    }
  }

  String _friendlyAuthError(String message) {
    final m = message.toLowerCase();
    if (m.contains('invalid login credentials') || m.contains('invalid credentials')) {
      return 'Incorrect email or password.';
    }
    if (m.contains('email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }
    if (m.contains('user already registered') || m.contains('already been registered')) {
      return 'An account with this email already exists.';
    }
    if (m.contains('password should be')) {
      return 'Password must be at least 6 characters.';
    }
    if (m.contains('failed to fetch') || m.contains('network')) {
      return 'Network error. Check your connection.';
    }
    return message;
  }

  Future<void> logout(BuildContext context) async {
    AppLogger.auth('logout');
    final router = GoRouter.of(context);
    await _supabase.auth.signOut();
    _ref.read(currentUserProvider.notifier).state = ProfileModel(id: '', name: '', email: '', role: UserRole.student, createdAt: DateTime(0));
    _ref.invalidate(examsProvider);
    _ref.invalidate(studentAttemptsProvider);
    _ref.invalidate(allProfilesProvider);
    _ref.invalidate(classesProvider);
    _ref.invalidate(orgProvider);
    state = const AuthState();
    router.go(AppRoutes.login);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref),
);
