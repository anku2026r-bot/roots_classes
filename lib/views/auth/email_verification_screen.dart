import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/custom_button.dart';
import 'login_screen.dart';
import '../home/home_screen.dart';
import '../../core/utils/app_navigator.dart';
import 'email_verification_help_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _handleVerifyWithCode() async {
    final auth = context.read<AuthController>();
    auth.clearMessages();

    final code = _codeController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the 6-digit verification code.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    final success = await auth.verifyEmail(code: code);
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.successMessage ?? 'Email successfully verified!'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  Future<void> _handleCheckStatus() async {
    final auth = context.read<AuthController>();
    auth.clearMessages();

    // Refresh user status
    await auth.refreshUserStatus();

    if (!mounted) return;

    if (auth.isEmailVerified) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      // Navigate to dedicated verification status page
      _openVerificationStatusPage();
    }
  }

  void _openVerificationStatusPage() {
    AppNavigator.push(context, const EmailVerificationHelpScreen());
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final email = auth.currentUser?.email ?? 'your email';
    final palette = context.palette;
    final accent = context.colors.primary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.xl,
              vertical: AppSpace.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Icon
                  Center(
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.mark_email_unread_rounded,
                        color: AppColors.accent,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),

                  // Title
                  Text(
                    AppStrings.verifyEmailTitle,
                    textAlign: TextAlign.center,
                    style: context.headline,
                  ),
                  const SizedBox(height: AppSpace.sm),

                  // Subtitle
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: context.bodyMuted,
                      children: [
                        const TextSpan(
                          text: 'We have dispatched a verification email to\n',
                        ),
                        TextSpan(
                          text: email,
                          style: context.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                        const TextSpan(
                          text:
                              '.\nPlease enter your 6-digit code below or click the link in your email.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),

                  // Error Banner
                  if (auth.errorMessage != null) ...[
                    _ErrorBanner(
                      message: auth.errorMessage!,
                      onDismiss: auth.clearMessages,
                    ),
                    const SizedBox(height: AppSpace.xl),
                  ],

                  // 6-digit Verification Code Input
                  TextField(
                    controller: _codeController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    // Six digits side by side: tabular figures keep the boxes
                    // from shifting as the student types.
                    style: context.title.copyWith(letterSpacing: 8).tabular,
                    decoration: InputDecoration(
                      hintText: '• • • • • •',
                      hintStyle: context.title.copyWith(
                        letterSpacing: 6,
                        color: palette.textSecondary.withValues(alpha: 0.5),
                      ),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),

                  // Submit Code Button
                  CustomButton(
                    text: 'Confirm Code & Continue',
                    isLoading: auth.isLoading,
                    onPressed: _handleVerifyWithCode,
                  ),
                  const SizedBox(height: AppSpace.md),

                  // Check Status Button
                  OutlinedButton.icon(
                    onPressed: _handleCheckStatus,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(AppStrings.checkStatusButton),
                  ),
                  const SizedBox(height: AppSpace.xl),

                  // Resend code.
                  //
                  // The countdown is on its own ValueNotifier, so only this
                  // button rebuilds each second rather than the whole screen.
                  Center(
                    child: ValueListenableBuilder<int>(
                      valueListenable: auth.verificationCooldownNotifier,
                      builder: (context, cooldown, _) => TextButton(
                        onPressed: cooldown > 0
                            ? null
                            : auth.resendVerificationEmail,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.accent,
                          disabledForegroundColor: palette.textSecondary,
                        ),
                        child: Text(
                          cooldown > 0
                              ? 'Resend email in ${cooldown}s'
                              : AppStrings.resendVerificationButton,
                          // The countdown ticks every second.
                          style: context.body
                              .copyWith(fontWeight: FontWeight.w600)
                              .tabular,
                        ),
                      ),
                    ),
                  ),

                  // Switch Account
                  Center(
                    child: TextButton(
                      onPressed: () async {
                        await auth.logout();
                        if (context.mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: palette.textSecondary,
                      ),
                      child: Text(AppStrings.changeAccount),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The red strip that shows what went wrong while verifying.
class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;

  const _ErrorBanner({required this.message, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: context.isDark ? 0.16 : 0.08),
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 20,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              message,
              style: context.label.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            onTap: onDismiss,
            child: const Icon(
              Icons.close_rounded,
              color: AppColors.error,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}
