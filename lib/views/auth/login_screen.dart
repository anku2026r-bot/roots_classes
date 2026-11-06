import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../core/utils/validators.dart';
import '../../controllers/auth_controller.dart';
import '../widgets/app_card.dart';
import '../widgets/app_logo.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'forgot_password_screen.dart';
import 'signup_screen.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();

  int _currentStep = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    // Pre-fill remembered email if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthController>();
      if (auth.rememberedEmail.isNotEmpty) {
        _emailController.text = auth.rememberedEmail;
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _goToStep(int step) {
    setState(() => _currentStep = step);
    _pageController.animateToPage(
      step,
      duration: AppMotion.slow,
      curve: AppMotion.enter,
    );
    if (step == 1) {
      Future.delayed(AppMotion.slow, () {
        if (mounted) {
          _passwordFocusNode.requestFocus();
        }
      });
    }
  }

  void _handleContinueToPassword() {
    final auth = context.read<AuthController>();
    auth.clearMessages();

    if (_emailFormKey.currentState?.validate() ?? false) {
      _goToStep(1);
    }
  }

  Future<void> _handleLogin() async {
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;

    final auth = context.read<AuthController>();
    auth.clearMessages();

    final success = await auth.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      final name = auth.currentUser?.name ?? 'Student';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login Successful! Welcome, $name.'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );

      AppNavigator.pushAndRemoveUntil(
        context,
        const HomeScreen(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return PopScope(
      canPop: _currentStep == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _currentStep > 0) {
          _goToStep(0);
        }
      },
      child: Scaffold(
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
                    // Brand Logo
                    const AppLogo(iconSize: 60),
                    const SizedBox(height: AppSpace.xl),

                    // Multi-Step Progress Indicator Header
                    _buildStepIndicator(),
                    const SizedBox(height: AppSpace.xl),

                    // Error Banner (if any)
                    if (auth.errorMessage != null) ...[
                      _ErrorBanner(
                        message: auth.errorMessage!,
                        onDismiss: auth.clearMessages,
                      ),
                      const SizedBox(height: AppSpace.lg),
                    ],

                    // Multi-Step Content View
                    AnimatedSize(
                      duration: AppMotion.normal,
                      curve: AppMotion.enter,
                      child: _currentStep == 0
                          ? _buildStepOne(auth)
                          : _buildStepTwo(auth),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Visual Stepper Header
  Widget _buildStepIndicator() {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      color: context.palette.surface,
      child: Row(
        children: [
          // Step 1 Chip
          _buildStepNode(
            stepNumber: 1,
            title: 'Account',
            isActive: _currentStep == 0,
            isCompleted: _currentStep > 0,
            onTap: () {
              if (_currentStep > 0) _goToStep(0);
            },
          ),

          // Connecting Line
          Expanded(
            child: Container(
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
              decoration: BoxDecoration(
                color: _currentStep > 0
                    ? context.colors.primary
                    : context.palette.border,
                borderRadius: AppRadii.pillAll,
              ),
            ),
          ),

          // Step 2 Chip
          _buildStepNode(
            stepNumber: 2,
            title: 'Security',
            isActive: _currentStep == 1,
            isCompleted: false,
            onTap: () {
              if (_emailFormKey.currentState?.validate() ?? false) {
                _goToStep(1);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStepNode({
    required int stepNumber,
    required String title,
    required bool isActive,
    required bool isCompleted,
    required VoidCallback onTap,
  }) {
    final palette = context.palette;
    final activeColor = context.colors.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.pillAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.xs,
          vertical: AppSpace.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.success
                    : (isActive ? activeColor : palette.inputFill),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isCompleted
                      ? AppColors.success
                      : (isActive ? activeColor : Colors.transparent),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: isCompleted
                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                    : Text(
                        '$stepNumber',
                        style: context.label.copyWith(
                          fontWeight: FontWeight.w700,
                          color: (isActive || isCompleted)
                              ? Colors.white
                              : palette.textPrimary,
                        ).tabular,
                      ),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Text(
              title,
              style: context.label.copyWith(
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? palette.textPrimary : palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Step 1: Account Identifier (Email or Student ID)
  Widget _buildStepOne(AuthController auth) {
    final accent = context.colors.primary;

    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Greeting Header
          Text(
            AppStrings.welcomeBack,
            textAlign: TextAlign.center,
            style: context.headline,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            'Step 1 of 2: Enter your registered email address or student account.',
            textAlign: TextAlign.center,
            style: context.bodyMuted,
          ),
          const SizedBox(height: AppSpace.xl),

          // Quick account chip if remembered
          if (auth.rememberedEmail.isNotEmpty && _emailController.text != auth.rememberedEmail) ...[
            InkWell(
              onTap: () {
                setState(() {
                  _emailController.text = auth.rememberedEmail;
                });
              },
              borderRadius: AppRadii.mdAll,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: AppSpace.md,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.08),
                  borderRadius: AppRadii.mdAll,
                  border: Border.all(color: accent.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.history_rounded, size: 18, color: accent),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        'Recent: ${auth.rememberedEmail}',
                        style: context.caption.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      'Use',
                      style: context.caption.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpace.lg),
          ],

          // Email Field
          CustomTextField(
            label: AppStrings.emailLabel,
            hint: AppStrings.emailHint,
            controller: _emailController,
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.validateEmail,
            onSubmitted: (_) => _handleContinueToPassword(),
          ),
          const SizedBox(height: AppSpace.xl),

          // Next Step Button
          CustomButton(
            text: 'Continue to Password →',
            onPressed: _handleContinueToPassword,
          ),
          const SizedBox(height: AppSpace.xl),

          // Sign Up Navigation Link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(AppStrings.noAccountPrompt, style: context.bodyMuted),
              const SizedBox(width: AppSpace.xs),
              GestureDetector(
                onTap: () {
                  auth.clearMessages();
                  AppNavigator.push(
                    context,
                    const SignUpScreen(),
                  );
                },
                child: Text(
                  AppStrings.signUpNow,
                  style: context.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Step 2: Security & Password Verification
  Widget _buildStepTwo(AuthController auth) {
    final emailText = _emailController.text.trim();
    final accent = context.colors.primary;

    return Form(
      key: _passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Account Badge Chip
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.md,
            ),
            color: context.palette.surface,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: accent,
                  child: Text(
                    emailText.isNotEmpty ? emailText[0].toUpperCase() : 'S',
                    style: context.label.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        emailText,
                        style: context.label.copyWith(fontWeight: FontWeight.w700),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Roots Classes Student Account',
                        style: context.caption,
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _goToStep(0),
                  icon: const Icon(Icons.edit_rounded, size: 14),
                  label: const Text('Change'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.sm,
                      vertical: AppSpace.xs,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),

          // Password Step Header
          Text(
            'Enter Your Password',
            textAlign: TextAlign.center,
            style: context.title,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            'Step 2 of 2: Confirm your security password to log in.',
            textAlign: TextAlign.center,
            style: context.bodyMuted,
          ),
          const SizedBox(height: AppSpace.xl),

          // Password Field
          CustomTextField(
            label: AppStrings.passwordLabel,
            hint: AppStrings.passwordHint,
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            prefixIcon: Icons.lock_outline_rounded,
            isPassword: true,
            textInputAction: TextInputAction.done,
            validator: Validators.validateLoginPassword,
            onSubmitted: (_) => _handleLogin(),
          ),
          const SizedBox(height: AppSpace.md),

          // Remember Me & Forgot Password Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Remember Me Checkbox
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: auth.rememberMe,
                        onChanged: (val) {
                          auth.setRememberMe(val ?? false);
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Flexible(
                      child: GestureDetector(
                        onTap: () {
                          auth.setRememberMe(!auth.rememberMe);
                        },
                        child: Text(
                          AppStrings.rememberMe,
                          overflow: TextOverflow.ellipsis,
                          style: context.label.copyWith(
                            fontWeight: FontWeight.w500,
                            color: context.palette.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),

              // Forgot Password Link
              Flexible(
                child: TextButton(
                  onPressed: () {
                    auth.clearMessages();
                    AppNavigator.push(
                      context,
                      const ForgotPasswordScreen(),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    AppStrings.forgotPassword,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),

          // Action Buttons: Back + Sign In
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => _goToStep(0),
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back'),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: CustomButton(
                  text: AppStrings.loginButton,
                  isLoading: auth.isLoading,
                  onPressed: _handleLogin,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),

          // Switch Account Option
          Center(
            child: TextButton(
              onPressed: () {
                _passwordController.clear();
                _goToStep(0);
              },
              child: const Text('Log in with a different account'),
            ),
          ),
        ],
      ),
    );
  }
}

/// The red strip that shows what went wrong with a sign-in attempt.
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
