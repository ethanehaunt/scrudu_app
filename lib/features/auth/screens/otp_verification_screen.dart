import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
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
        context.go(profile.role == UserRole.teacher
            ? AppRoutes.teacherDashboard
            : AppRoutes.studentDashboard);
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

  Widget _buildOtpBoxes(bool isDark) {
    final borderColor =
        isDark ? AppColors.borderDark : AppColors.borderLight;
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final bgColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textStyle = AppTextStyles.h3(isDark: isDark);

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
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isActive ? primaryColor : borderColor,
                    width: isActive ? 2 : 1,
                  ),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: primaryColor.withValues(alpha: 0.2),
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
    final isDark = context.isDarkMode;
    final bgColor =
        isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final infoColor = isDark ? AppColors.infoDark : AppColors.infoLight;

    final email = _userEmail;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.chevron_left,
              size: 28,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight),
          onPressed: () => context.pop(),
        ),
        title: Text('Verify Email', style: AppTextStyles.h4(isDark: isDark)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RichText(
                text: TextSpan(
                  style: AppTextStyles.bodyMedium(isDark: isDark),
                  children: [
                    const TextSpan(text: 'We sent a 6-digit code to '),
                    TextSpan(
                      text: email,
                      style: AppTextStyles.bodyMedium(isDark: isDark).copyWith(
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
                  color: infoColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: infoColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: infoColor, size: 18),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Code expires in 10 minutes. Check your spam folder.',
                        style: AppTextStyles.bodySmall(isDark: isDark)
                            .copyWith(color: infoColor),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // OTP boxes
              _buildOtpBoxes(isDark),
              const SizedBox(height: AppSpacing.lg),

              // Resend row
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Didn't get it? ",
                      style: AppTextStyles.bodyMedium(isDark: isDark)
                          .copyWith(color: textSecondary)),
                  if (_secondsLeft > 0)
                    Text(
                      'Resend in 0:${_secondsLeft.toString().padLeft(2, '0')}',
                      style: AppTextStyles.bodyMedium(isDark: isDark)
                          .copyWith(color: textSecondary),
                    )
                  else
                    GestureDetector(
                      onTap: _isSending ? null : _sendOtp,
                      child: Text(
                        _isSending ? 'Sending...' : 'Resend',
                        style: AppTextStyles.bodyMedium(isDark: isDark)
                            .copyWith(
                                color: primaryColor,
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
                    backgroundColor: primaryColor,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text('Verify', style: AppTextStyles.button()),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              TextButton(
                onPressed: () {
                  ref.read(authProvider.notifier).logout(context);
                },
                child: Text(
                  'Wrong account?',
                  style: AppTextStyles.bodyMedium(isDark: isDark)
                      .copyWith(color: textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
