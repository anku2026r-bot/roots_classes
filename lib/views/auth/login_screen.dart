import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../core/utils/validators.dart';
import '../../controllers/auth_controller.dart';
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
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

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
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final auth = context.read<AuthController>();
    auth.clearMessages();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final success = await auth.login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      final name = auth.currentUser?.name ?? 'Student';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome, $name!'),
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
    final accent = context.colors.primary;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.xl,
              vertical: AppSpace.lg,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Brand Logo
                  const AppLogo(iconSize: 84, isCompact: true),
                  const SizedBox(height: AppSpace.xl),
                  Text(
                    'Welcome back',
                    textAlign: TextAlign.center,
                    style: context.headline.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  Text(
                    'Sign in to continue learning',
                    textAlign: TextAlign.center,
                    style: context.bodyMuted,
                  ),
                  const SizedBox(height: AppSpace.xxl),

                  // Error Banner (if any)
                  if (auth.errorMessage != null) ...[
                    _ErrorBanner(
                      message: auth.errorMessage!,
                      onDismiss: auth.clearMessages,
                    ),
                    const SizedBox(height: AppSpace.lg),
                  ],

                  // Direct Single-Screen Sign In Form
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Email Field
                        CustomTextField(
                          label: AppStrings.emailLabel,
                          hint: AppStrings.emailHint,
                          controller: _emailController,
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: Validators.validateEmail,
                        ),
                        const SizedBox(height: AppSpace.lg),

                        // Password Field
                        CustomTextField(
                          label: AppStrings.passwordLabel,
                          hint: AppStrings.passwordHint,
                          controller: _passwordController,
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: Validators.validateLoginPassword,
                          onSubmitted: (_) => _handleLogin(),
                        ),
                        const SizedBox(height: AppSpace.sm),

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
                                  style: context.label.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpace.xl),

                        // Sign In Submit Button
                        CustomButton(
                          text: AppStrings.loginButton,
                          isLoading: auth.isLoading,
                          onPressed: _handleLogin,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpace.lg),

                  // Wraps rather than overflows on a small phone.
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        AppStrings.noAccountPrompt,
                        style: context.bodyMuted,
                      ),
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
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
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
