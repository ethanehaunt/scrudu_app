import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/theme.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/models/profile_model.dart';
import '../../../app/router/app_router.dart';
import '../providers/auth_providers.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState
    extends ConsumerState<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  final _focusNode = FocusNode();
  bool _isLoading = false;
  bool _isSending = false;
  int _secondsLeft = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _sendOtp();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _userEmail {
    final user = Supabase.instance.client.auth.currentUser;
    return user?.email ?? '';
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_secondsLeft > 0) {
          _secondsLeft--;
        } else {
          t.cancel();
        }
      });
    });
  }

  Future<void> _sendOtp() async {
    final email = _userEmail;
    if (email.isEmpty) return;
    setState(() => _isSending = true);
    try {
      await Supabase.instance.client.auth
          .resend(type: OtpType.email, email: email);
      _startCountdown();
    } catch (_) {
      _startCountdown();
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _verify() async {
    final code = _otpController.text.trim();
    if (code.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please enter the 6-digit code'),
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client.auth.verifyOTP(
        email: _userEmail,
        token: code,
        type: OtpType.email,
      );

      // Fetch profile and navigate to the correct dashboard
      final supabase = ref.read(supabaseClientProvider);
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (userId != null) {
        final data =
            await supabase.from('profiles').select().eq('id', userId).single();
        final profile = ProfileModel.fromJson(data);
        ref.read(currentUserProvider.notifier).state = profile;
        if (!mounted) return;
        if (profile.role == UserRole.admin) {
          context.go(AppRoutes.adminDashboard);
        } else if (profile.role == UserRole.teacher) {
          context.go(AppRoutes.teacherDashboard);
        } else {
          context.go(AppRoutes.studentDashboard);
        }
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.message),
        behavior: SnackBarBehavior.floating,
      ));
      _otpController.clear();
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString()),
        behavior: SnackBarBehavior.floating,
      ));
      _otpController.clear();
      setState(() {});
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildOtpBoxes() {
final textStyle = context.ts.h3;

    final digits = _otpController.text.padRight(6).split('');
    final currentPos = _otpController.text.length.clamp(0, 6);

    return Stack(
      children: [
        // Visible boxes
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(6, (i) {
            final isActive = i == currentPos;
            final char = i < _otpController.text.length ? digits[i] : '';
            return GestureDetector(
              onTap: () => _focusNode.requestFocus(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 48,
                height: 56,
                decoration: BoxDecoration(
                  color: context.colors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isActive ? context.colors.primary : context.colors.border,
                    width: isActive ? 2 : 1,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: context.colors.primary.withValues(alpha: 0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    char.trim(),
                    style: textStyle,
                  ),
                ),
              ),
            );
          }),
        ),
        // Invisible real input
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: _otpController,
              focusNode: _focusNode,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = _userEmail;

    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: AppBar(
        backgroundColor: context.colors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left,
              size: 28,
              color: context.colors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text('Verify Email', style: context.ts.h4),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RichText(
                text: TextSpan(
                  style: context.ts.bodyMedium,
                  children: [
                    const TextSpan(text: 'We sent a 6-digit code to '),
                    TextSpan(
                      text: email,
                      style: context.ts.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Info note
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.colors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.colors.info.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: context.colors.info, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Code expires in 10 minutes. Check your spam folder.',
                        style: context.ts.bodySmall
                            .copyWith(color: context.colors.info),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // OTP boxes
              _buildOtpBoxes(),
              const SizedBox(height: AppSpacing.lg),

              // Resend row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Didn't get it? ",
                      style: context.ts.bodyMedium
                          .copyWith(color: context.colors.textSecondary)),
                  if (_secondsLeft > 0)
                    Text(
                      'Resend in 0:${_secondsLeft.toString().padLeft(2, '0')}',
                      style: context.ts.bodyMedium
                          .copyWith(color: context.colors.textSecondary),
                    )
                  else
                    GestureDetector(
                      onTap: _isSending ? null : _sendOtp,
                      child: Text(
                        _isSending ? 'Sending...' : 'Resend',
                        style: context.ts.bodyMedium
                            .copyWith(
                                color: context.colors.primary,
                                fontWeight: FontWeight.w600),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),

              SizedBox(
                width: double.infinity,
                height: AppSpacing.buttonHeightLarge,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _verify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.colors.primary,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text('Verify', style: context.ts.button),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              TextButton(
                onPressed: () {
                  ref.read(authProvider.notifier).logout(context);
                },
                child: Text(
                  'Wrong account?',
                  style: context.ts.bodyMedium
                      .copyWith(color: context.colors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
