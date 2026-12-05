import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/supabase_service.dart';

class InviteTeacherSheet extends ConsumerStatefulWidget {
  const InviteTeacherSheet({super.key});

  @override
  ConsumerState<InviteTeacherSheet> createState() => _InviteTeacherSheetState();
}

class _InviteTeacherSheetState extends ConsumerState<InviteTeacherSheet> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendInvite() async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    if (name.isEmpty || email.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      final orgId = ref.read(currentUserProvider).orgId ?? '';
      await ref.read(supabaseServiceProvider).inviteTeacher(
            name: name,
            email: email,
            orgId: orgId,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invite sent to $email'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      // Invalidate profiles so the list refreshes.
      ref.invalidate(allProfilesProvider);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final surfaceColor = isDark ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textSecondary =
        isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final primaryColor =
        isDark ? AppColors.primaryDark : AppColors.primaryLight;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screenPadding,
        AppSpacing.lg,
        AppSpacing.screenPadding,
        MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('Invite Teacher', style: AppTextStyles.h4(isDark: isDark)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'They will receive a temporary password to log in.',
            style: AppTextStyles.bodySmall(isDark: isDark)
                .copyWith(color: textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          TextField(
            controller: _nameCtrl,
            style: AppTextStyles.bodyLarge(isDark: isDark),
            decoration: InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline, color: textSecondary),
            ),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _emailCtrl,
            style: AppTextStyles.bodyLarge(isDark: isDark),
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined, color: textSecondary),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: AppSpacing.buttonHeightLarge,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _sendInvite,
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
                  : Text('Send Invite', style: AppTextStyles.button()),
            ),
          ),
        ],
      ),
    );
  }
}
