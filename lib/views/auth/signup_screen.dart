import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/validators.dart';
import '../../controllers/auth_controller.dart';
import '../home/home_screen.dart';
import '../widgets/app_logo.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/password_strength_bar.dart';
import 'terms_conditions_sheet.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmPasswordFocus = FocusNode();

  String _selectedClass = '11th';
  String _selectedCourse = 'NEET';

  final List<String> _classList = const [
    '9th',
    '10th',
    '11th',
    '12th',
    'Dropper',
  ];

  final List<String> _courseList = const [
    'NEET',
    'JEE (Main + Adv)',
    'CUET',
    'Foundation',
    'CBSE Board',
  ];

  /// Consent has to be given, not assumed: this box starts empty and the
  /// student has to tick it themselves.
  bool _agreeToTerms = false;
  String _currentPassword = '';

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final auth = context.read<AuthController>();
    auth.clearMessages();

    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Terms of Service and Privacy Policy to continue.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final success = await auth.signUp(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      phone: _phoneController.text.trim(),
      currentClass: _selectedClass,
      interestedCourse: _selectedCourse,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.successMessage ?? 'Account created successfully!'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final accent = context.colors.primary;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            auth.clearMessages();
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.xl,
              vertical: AppSpace.sm,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Brand Logo
                    const AppLogo(iconSize: 52, showTagline: false),
                    const SizedBox(height: AppSpace.xl),

                    // Header
                    Text(
                      AppStrings.createAccountTitle,
                      textAlign: TextAlign.center,
                      style: context.headline,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      'Join Roots Classes to start your learning journey',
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
                      const SizedBox(height: AppSpace.lg),
                    ],

                    // Full Name Field
                    CustomTextField(
                      label: AppStrings.fullNameLabel,
                      hint: 'Rahul Sharma',
                      controller: _nameController,
                      prefixIcon: Icons.person_outline_rounded,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      validator: Validators.validateFullName,
                      onSubmitted: (_) => _emailFocus.requestFocus(),
                    ),
                    const SizedBox(height: AppSpace.lg),

                    // Email Field
                    CustomTextField(
                      label: AppStrings.emailLabel,
                      hint: 'rahul@gmail.com',
                      controller: _emailController,
                      focusNode: _emailFocus,
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.validateEmail,
                      onSubmitted: (_) => _phoneFocus.requestFocus(),
                    ),
                    const SizedBox(height: AppSpace.lg),

                    // Mobile Number Field
                    CustomTextField(
                      label: 'Mobile Number',
                      hint: '9876543210',
                      controller: _phoneController,
                      focusNode: _phoneFocus,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      validator: Validators.validatePhone,
                      onSubmitted: (_) => _passwordFocus.requestFocus(),
                    ),
                    const SizedBox(height: AppSpace.lg),

                    // Class & Course Selection Row
                    Row(
                      children: [
                        // Current Class Dropdown
                        Expanded(
                          child: _DropdownField(
                            label: 'Class',
                            value: _selectedClass,
                            options: _classList,
                            onChanged: (val) =>
                                setState(() => _selectedClass = val),
                          ),
                        ),
                        const SizedBox(width: AppSpace.md),

                        // Interested Course Dropdown
                        Expanded(
                          child: _DropdownField(
                            label: 'Course Target',
                            value: _selectedCourse,
                            options: _courseList,
                            onChanged: (val) =>
                                setState(() => _selectedCourse = val),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),

                    // Password Field
                    CustomTextField(
                      label: AppStrings.passwordLabel,
                      hint: 'Min. 6 characters',
                      controller: _passwordController,
                      focusNode: _passwordFocus,
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.next,
                      validator: Validators.validatePassword,
                      onChanged: (val) {
                        setState(() {
                          _currentPassword = val;
                        });
                      },
                      onSubmitted: (_) => _confirmPasswordFocus.requestFocus(),
                    ),

                    // Password Strength Indicator Bar
                    PasswordStrengthBar(password: _currentPassword),
                    const SizedBox(height: AppSpace.lg),

                    // Confirm Password Field
                    CustomTextField(
                      label: AppStrings.confirmPasswordLabel,
                      hint: AppStrings.confirmPasswordHint,
                      controller: _confirmPasswordController,
                      focusNode: _confirmPasswordFocus,
                      prefixIcon: Icons.lock_reset_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      validator: (val) => Validators.validateConfirmPassword(
                        val,
                        _passwordController.text,
                      ),
                      onSubmitted: (_) => _handleSignUp(),
                    ),
                    const SizedBox(height: AppSpace.lg),

                    // Terms and Conditions Checkbox
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _agreeToTerms,
                            onChanged: (val) {
                              setState(() {
                                _agreeToTerms = val ?? false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                AppStrings.termsAcceptPrefix,
                                style: context.caption.copyWith(fontSize: 12),
                              ),
                              GestureDetector(
                                onTap: () => TermsConditionsSheet.show(context, isPrivacyPolicy: false),
                                child: Text(
                                  AppStrings.termsAndConditions,
                                  style: context.caption.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                              Text(
                                AppStrings.and,
                                style: context.caption.copyWith(fontSize: 12),
                              ),
                              GestureDetector(
                                onTap: () => TermsConditionsSheet.show(context, isPrivacyPolicy: true),
                                child: Text(
                                  AppStrings.privacyPolicy,
                                  style: context.caption.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: accent,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xl),

                    // Sign Up Button
                    CustomButton(
                      text: AppStrings.signUpButton,
                      isLoading: auth.isLoading,
                      onPressed: _handleSignUp,
                    ),
                    const SizedBox(height: AppSpace.xl),

                    // Already have an account? Sign in
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          AppStrings.haveAccountPrompt,
                          style: context.bodyMuted,
                        ),
                        const SizedBox(width: AppSpace.xs),
                        GestureDetector(
                          onTap: () {
                            auth.clearMessages();
                            Navigator.pop(context);
                          },
                          child: Text(
                            AppStrings.signInNow,
                            style: context.body.copyWith(
                              fontWeight: FontWeight.w700,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xl),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A labelled dropdown that borrows the app's input styling.
class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.label.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpace.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
          decoration: BoxDecoration(
            color: palette.inputFill,
            borderRadius: AppRadii.mdAll,
            border: Border.all(color: palette.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: palette.card,
              borderRadius: AppRadii.mdAll,
              items: options.map((option) {
                return DropdownMenuItem(
                  value: option,
                  child: Text(
                    option,
                    overflow: TextOverflow.ellipsis,
                    style: context.body,
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) onChanged(val);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// The red strip that shows what went wrong with a sign-up attempt.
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
