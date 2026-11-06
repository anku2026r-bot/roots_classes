import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/validators.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/password_strength_bar.dart';

enum ForgotPasswordStep { email, otp, newPassword, completed }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _otpFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  ForgotPasswordStep _currentStep = ForgotPasswordStep.email;
  String _currentPasswordInput = '';

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _otpFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  // Step 1: Send OTP
  Future<void> _handleSendOtp() async {
    final auth = context.read<AuthController>();
    auth.clearMessages();

    if (!_emailFormKey.currentState!.validate()) {
      return;
    }

    final success = await auth.sendOtp(_emailController.text.trim());
    if (mounted && success) {
      setState(() {
        _currentStep = ForgotPasswordStep.otp;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.successMessage ?? 'OTP sent to your email'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  // Step 2: Verify OTP
  Future<void> _handleVerifyOtp() async {
    final auth = context.read<AuthController>();
    auth.clearMessages();

    if (!_otpFormKey.currentState!.validate()) {
      return;
    }

    final success = await auth.verifyOtp(
      email: _emailController.text.trim(),
      otp: _otpController.text.trim(),
    );

    if (mounted && success) {
      setState(() {
        _currentStep = ForgotPasswordStep.newPassword;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.successMessage ?? 'OTP verified successfully'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  // Step 3: Reset Password
  Future<void> _handleResetPassword() async {
    final auth = context.read<AuthController>();
    auth.clearMessages();

    if (!_passwordFormKey.currentState!.validate()) {
      return;
    }

    final success = await auth.resetPassword(
      email: _emailController.text.trim(),
      newPassword: _newPasswordController.text,
      confirmPassword: _confirmPasswordController.text,
    );

    if (mounted && success) {
      setState(() {
        _currentStep = ForgotPasswordStep.completed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final isDone = _currentStep == ForgotPasswordStep.completed;
    final tone = isDone ? AppColors.success : context.colors.primary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            auth.clearMessages();
            if (_currentStep == ForgotPasswordStep.otp) {
              setState(() => _currentStep = ForgotPasswordStep.email);
            } else if (_currentStep == ForgotPasswordStep.newPassword) {
              setState(() => _currentStep = ForgotPasswordStep.otp);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.xl,
              vertical: AppSpace.lg,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Step Indicator
                  _buildStepIndicator(),
                  const SizedBox(height: AppSpace.xl),

                  // Emblem Icon
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: tone.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_getStepIcon(), color: tone, size: 36),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),

                  // Title
                  Text(
                    _getStepTitle(),
                    textAlign: TextAlign.center,
                    style: context.headline,
                  ),
                  const SizedBox(height: AppSpace.sm),

                  // Subtitle
                  Text(
                    _getStepSubtitle(),
                    textAlign: TextAlign.center,
                    style: context.bodyMuted,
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

                  // Dynamic Step Form
                  if (_currentStep == ForgotPasswordStep.email)
                    _buildEmailForm(auth)
                  else if (_currentStep == ForgotPasswordStep.otp)
                    _buildOtpForm(auth)
                  else if (_currentStep == ForgotPasswordStep.newPassword)
                    _buildNewPasswordForm(auth)
                  else
                    _buildCompletedView(),

                  const SizedBox(height: AppSpace.xl),

                  // Back to Login Link
                  if (!isDone)
                    TextButton.icon(
                      onPressed: () {
                        auth.clearMessages();
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back_rounded, size: 16),
                      label: Text(AppStrings.backToLogin),
                      style: TextButton.styleFrom(
                        foregroundColor: context.palette.textSecondary,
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

  // Visual Step Progress Bar
  Widget _buildStepIndicator() {
    final steps = [
      {'num': '1', 'title': 'Email'},
      {'num': '2', 'title': 'OTP'},
      {'num': '3', 'title': 'Reset'},
    ];

    int activeIdx = 0;
    if (_currentStep == ForgotPasswordStep.otp) activeIdx = 1;
    if (_currentStep == ForgotPasswordStep.newPassword) activeIdx = 2;
    if (_currentStep == ForgotPasswordStep.completed) activeIdx = 3;

    final palette = context.palette;
    final accent = context.colors.primary;

    return Row(
      children: List.generate(steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          final isPast = (index ~/ 2) < activeIdx;
          return Expanded(
            child: Container(
              height: 2,
              color: isPast ? accent : palette.border,
            ),
          );
        }

        final stepIdx = index ~/ 2;
        final isCurrent = stepIdx == activeIdx;
        final isDone = stepIdx < activeIdx;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? accent
                    : isCurrent
                    ? accent.withValues(alpha: 0.15)
                    : Colors.transparent,
                border: Border.all(
                  color: (isDone || isCurrent) ? accent : palette.border,
                  width: 2,
                ),
              ),
              child: Center(
                child: isDone
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : Text(
                        steps[stepIdx]['num']!,
                        style: context.caption
                            .copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isCurrent ? accent : palette.textSecondary,
                            )
                            .tabular,
                      ),
              ),
            ),
          ],
        );
      }),
    );
  }

  // Step 1: Email Form
  Widget _buildEmailForm(AuthController auth) {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            label: AppStrings.emailLabel,
            hint: 'rahul@gmail.com',
            controller: _emailController,
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: Validators.validateEmail,
            onSubmitted: (_) => _handleSendOtp(),
          ),
          const SizedBox(height: AppSpace.xl),
          CustomButton(
            text: 'Send OTP',
            icon: Icons.send_rounded,
            isLoading: auth.isLoading,
            onPressed: _handleSendOtp,
          ),
        ],
      ),
    );
  }

  // Step 2: OTP Verification Form
  Widget _buildOtpForm(AuthController auth) {
    final palette = context.palette;
    final accent = context.colors.primary;

    return Form(
      key: _otpFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Current Email badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.md,
            ),
            decoration: BoxDecoration(
              color: palette.inputFill,
              borderRadius: AppRadii.mdAll,
            ),
            child: Row(
              children: [
                Icon(Icons.email_outlined, size: 18, color: accent),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Text(
                    _emailController.text.trim(),
                    style: context.label.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    auth.clearMessages();
                    setState(() => _currentStep = ForgotPasswordStep.email);
                  },
                  child: const Text('Change'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),

          // 6-digit OTP Field
          CustomTextField(
            label: 'Enter 6-Digit OTP',
            hint: '523841',
            controller: _otpController,
            focusNode: _otpFocus,
            prefixIcon: Icons.pin_rounded,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Please enter the OTP sent to your email';
              }
              if (val.trim().length < 4) {
                return 'Enter a valid OTP';
              }
              return null;
            },
            onSubmitted: (_) => _handleVerifyOtp(),
          ),
          const SizedBox(height: AppSpace.md),

          // Resend OTP countdown.
          //
          // The countdown lives on its own ValueNotifier, so only this button
          // rebuilds each second - not the whole screen, and not every other
          // screen watching AuthController.
          Align(
            alignment: Alignment.centerRight,
            child: ValueListenableBuilder<int>(
              valueListenable: auth.resetCooldownNotifier,
              builder: (context, cooldown, _) => TextButton.icon(
                onPressed: cooldown > 0 ? null : _handleSendOtp,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(
                  cooldown > 0 ? 'Resend OTP in ${cooldown}s' : 'Resend OTP',
                  // The countdown changes every second, so the digits must not
                  // change width.
                  style: context.label.tabular,
                ),
                style: TextButton.styleFrom(
                  disabledForegroundColor: palette.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),

          // Verify OTP Button
          CustomButton(
            text: 'Verify OTP',
            icon: Icons.check_circle_outline_rounded,
            isLoading: auth.isLoading,
            onPressed: _handleVerifyOtp,
          ),
        ],
      ),
    );
  }

  // Step 3: New Password Form
  Widget _buildNewPasswordForm(AuthController auth) {
    return Form(
      key: _passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CustomTextField(
            label: 'New Password',
            hint: 'Min. 6 characters',
            controller: _newPasswordController,
            prefixIcon: Icons.lock_outline_rounded,
            isPassword: true,
            textInputAction: TextInputAction.next,
            validator: Validators.validatePassword,
            onChanged: (val) => setState(() => _currentPasswordInput = val),
            onSubmitted: (_) => _confirmPasswordFocus.requestFocus(),
          ),
          const SizedBox(height: AppSpace.sm),
          PasswordStrengthBar(password: _currentPasswordInput),
          const SizedBox(height: AppSpace.lg),
          CustomTextField(
            label: 'Confirm New Password',
            hint: 'Re-enter your new password',
            controller: _confirmPasswordController,
            focusNode: _confirmPasswordFocus,
            prefixIcon: Icons.lock_reset_rounded,
            isPassword: true,
            textInputAction: TextInputAction.done,
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Please confirm your new password';
              }
              if (val != _newPasswordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
            onSubmitted: (_) => _handleResetPassword(),
          ),
          const SizedBox(height: AppSpace.xl),
          CustomButton(
            text: 'Reset Password',
            icon: Icons.lock_reset_rounded,
            isLoading: auth.isLoading,
            onPressed: _handleResetPassword,
          ),
        ],
      ),
    );
  }

  // Completed State View
  Widget _buildCompletedView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpace.lg),
          decoration: BoxDecoration(
            color: AppColors.success.withValues(
              alpha: context.isDark ? 0.16 : 0.08,
            ),
            borderRadius: AppRadii.lgAll,
            border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 48,
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                'Password Reset Successfully!',
                textAlign: TextAlign.center,
                style: context.subtitle.copyWith(color: AppColors.success),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                'You can now log in to Roots Classes with your new password.',
                textAlign: TextAlign.center,
                style: context.label.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        CustomButton(
          text: 'Login Now',
          icon: Icons.login_rounded,
          onPressed: () {
            context.read<AuthController>().clearMessages();
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  IconData _getStepIcon() {
    switch (_currentStep) {
      case ForgotPasswordStep.email:
        return Icons.lock_reset_rounded;
      case ForgotPasswordStep.otp:
        return Icons.mark_email_read_rounded;
      case ForgotPasswordStep.newPassword:
        return Icons.key_rounded;
      case ForgotPasswordStep.completed:
        return Icons.task_alt_rounded;
    }
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case ForgotPasswordStep.email:
        return 'Forgot Password';
      case ForgotPasswordStep.otp:
        return 'Verify OTP';
      case ForgotPasswordStep.newPassword:
        return 'Set New Password';
      case ForgotPasswordStep.completed:
        return 'Success!';
    }
  }

  String _getStepSubtitle() {
    switch (_currentStep) {
      case ForgotPasswordStep.email:
        return 'Enter your registered email address and we will send you a 6-digit verification OTP.';
      case ForgotPasswordStep.otp:
        return 'An OTP has been dispatched to your email. Please enter the 6-digit code below (valid for 10 minutes).';
      case ForgotPasswordStep.newPassword:
        return 'Please enter and confirm your new secure password.';
      case ForgotPasswordStep.completed:
        return 'Your password has been updated securely. Proceed to sign in.';
    }
  }
}

/// The red strip that shows what went wrong with a password reset attempt.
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
        crossAxisAlignment: CrossAxisAlignment.start,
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
