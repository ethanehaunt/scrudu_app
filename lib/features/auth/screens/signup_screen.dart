import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../shared/models/profile_model.dart';
import '../../../app/router/app_router.dart';
import '../providers/auth_providers.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _joinCodeCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _agreedToTerms = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authProvider.notifier).clearState();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _joinCodeCtrl.dispose();
    super.dispose();
  }

  int get _passwordStrength {
    final p = _passwordCtrl.text;
    if (p.length < 6) return 0;
    int score = 0;
    if (p.length >= 8) score++;
    if (p.contains(RegExp(r'[A-Z]'))) score++;
    if (p.contains(RegExp(r'[0-9]'))) score++;
    if (p.contains(RegExp(r'[!@#\$%^&*]'))) score++;
    return score;
  }

  String get _strengthLabel =>
      ['Weak', 'Fair', 'Good', 'Strong', 'Very Strong'][_passwordStrength];

  Color _strengthColor(bool isDark) {
    final colors = [
      isDark ? AppColors.errorDark : AppColors.errorLight,
      isDark ? AppColors.warningDark : AppColors.warningLight,
      isDark ? AppColors.warningDark : AppColors.warningLight,
      isDark ? AppColors.successDark : AppColors.successLight,
      isDark ? AppColors.successDark : AppColors.successLight,
    ];
    return colors[_passwordStrength];
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to the terms')),
      );
      return;
    }
    ref.read(authProvider.notifier).signup(
          name: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          password: _passwordCtrl.text,
          role: UserRole.student,
          joinCode: _joinCodeCtrl.text.trim().toUpperCase(),
          context: context,
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final authState = ref.watch(authProvider);

    // Show error/success as snackbar
    ref.listen<AuthState>(authProvider, (_, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.error!),
          backgroundColor: isDark ? AppColors.errorDark : AppColors.errorLight,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ));
      }
      if (next.successMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.successMessage!),
          backgroundColor: isDark ? AppColors.successDark : AppColors.successLight,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
        ));
      }
    });

    final bgColor = isDark ? AppColors.backgroundDark : AppColors.backgroundLight;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final textSecondary = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final primaryColor = isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.xxl),

                  Text('Create account',
                      style: AppTextStyles.h2(isDark: isDark),
                      textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Join Scrúdú today',
                      style: AppTextStyles.bodyMedium(isDark: isDark),
                      textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.xxxl),

                  const SizedBox(height: AppSpacing.xxl),

                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Name
                        TextFormField(
                          controller: _nameCtrl,
                          style: AppTextStyles.bodyLarge(isDark: isDark),
                          decoration: InputDecoration(
                            labelText: 'Full Name',
                            hintText: 'Your name',
                            prefixIcon: Icon(Icons.person_outline,
                                color: textSecondary),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Name is required';
                            }
                            if (v.trim().length < 2) {
                              return 'Name is too short';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Email
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          style: AppTextStyles.bodyLarge(isDark: isDark),
                          decoration: InputDecoration(
                            labelText: 'Email',
                            hintText: 'you@example.com',
                            prefixIcon: Icon(Icons.email_outlined,
                                color: textSecondary),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Email is required';
                            }
                            if (!v.contains('@')) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.08),
                            borderRadius: AppRadius.smRadius,
                            border: Border.all(
                                color: primaryColor.withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.mark_email_unread_outlined,
                                  size: 16, color: primaryColor),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'We\'ll send a verification code to this email',
                                  style:
                                      AppTextStyles.labelSmall(isDark: isDark)
                                          .copyWith(
                                              color: primaryColor,
                                              fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Organisation join code
                        TextFormField(
                          controller: _joinCodeCtrl,
                          style: AppTextStyles.bodyLarge(isDark: isDark),
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            labelText: 'Organisation Code',
                            hintText: 'e.g. SCH01',
                            prefixIcon: Icon(Icons.domain_outlined,
                                color: textSecondary),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Organisation code is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Password
                        TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          style: AppTextStyles.bodyLarge(isDark: isDark),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: '••••••••',
                            prefixIcon: Icon(Icons.lock_outline_rounded,
                                color: textSecondary),
                            suffixIcon: IconButton(
                              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.getTextSecondary(isDark),
                              ),
                              onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Password is required';
                            }
                            if (v.length < 6) {
                              return 'Minimum 6 characters';
                            }
                            return null;
                          },
                        ),

                        // Strength indicator
                        if (_passwordCtrl.text.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              ...List.generate(
                                4,
                                (i) => Expanded(
                                  child: Container(
                                    margin: EdgeInsets.only(
                                        right: i < 3 ? AppSpacing.xs : 0),
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: i < _passwordStrength
                                          ? _strengthColor(isDark)
                                          : borderColor,
                                      borderRadius: AppRadius.fullRadius,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                _strengthLabel,
                                style: AppTextStyles.labelSmall(isDark: isDark)
                                    .copyWith(
                                        color: _strengthColor(isDark)),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),

                        // Confirm password
                        TextFormField(
                          controller: _confirmCtrl,
                          obscureText: _obscureConfirm,
                          style: AppTextStyles.bodyLarge(isDark: isDark),
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            hintText: '••••••••',
                            prefixIcon: Icon(Icons.lock_outline_rounded,
                                color: textSecondary),
                            suffixIcon: IconButton(
                              tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                              icon: Icon(
                                _obscureConfirm
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.getTextSecondary(isDark),
                              ),
                              onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return 'Please confirm your password';
                            }
                            if (v != _passwordCtrl.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // Terms checkbox
                        Row(
                          children: [
                            Checkbox(
                              value: _agreedToTerms,
                              onChanged: (v) =>
                                  setState(() => _agreedToTerms = v ?? false),
                              activeColor: primaryColor,
                            ),
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  text: 'I agree to the ',
                                  style:
                                      AppTextStyles.bodySmall(isDark: isDark),
                                  children: [
                                    TextSpan(
                                      text: 'Terms & Conditions',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxl),

                        // Submit
                        SizedBox(
                          width: double.infinity,
                          height: AppSpacing.buttonHeightLarge,
                          child: ElevatedButton(
                            onPressed: authState.isLoading ? null : _submit,
                            child: authState.isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white),
                                  )
                                : Text('Create Account',
                                    style: AppTextStyles.button()),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Already have an account? ',
                          style: AppTextStyles.bodyMedium(isDark: isDark)),
                      GestureDetector(
                        onTap: () => context.go(AppRoutes.login),
                        child: Text(
                          'Sign in',
                          style: AppTextStyles.bodyMedium(isDark: isDark)
                              .copyWith(
                            color: primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxxl),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
