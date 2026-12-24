import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

import '../legal/privacy_policy_screen.dart';
import '../legal/terms_conditions_screen.dart';
import '../../core/utils/app_navigator.dart';

class TermsConditionsSheet extends StatelessWidget {
  final bool isPrivacyPolicy;

  const TermsConditionsSheet({
    super.key,
    this.isPrivacyPolicy = false,
  });

  static void show(BuildContext context, {bool isPrivacyPolicy = false}) {
    AppNavigator.push(
      context,
      isPrivacyPolicy ? const PrivacyPolicyScreen() : const TermsConditionsScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final title = isPrivacyPolicy ? 'Privacy Policy' : 'Terms of Service';

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: AppRadii.sheetTop,
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(
                top: AppSpace.md,
                bottom: AppSpace.sm,
              ),
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: AppRadii.pillAll,
              ),
            ),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.xl,
              vertical: AppSpace.md,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: context.title),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpace.xl),
              child: isPrivacyPolicy
                  ? _buildPrivacyContent(context)
                  : _buildTermsContent(context),
            ),
          ),
          // Accept Button
          Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: SizedBox(
              width: double.infinity,
              height: AppSizes.button,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('I Understand & Close'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, '1. Educational Services'),
        _buildParagraph(
          context,
          'Roots Classes provides educational curriculum, mock tests, video lessons, and interactive tutoring. By enrolling and creating an account, you agree to access content solely for non-commercial educational purposes.',
        ),
        _buildSectionHeader(context, '2. Account Integrity & Security'),
        _buildParagraph(
          context,
          'You are responsible for maintaining the confidentiality of your login credentials. Sharing accounts or attempting unauthorized access to teacher assessments or protected batches is strictly prohibited.',
        ),
        _buildSectionHeader(context, '3. Code of Conduct'),
        _buildParagraph(
          context,
          'Students and faculty must treat one another with mutual respect in discussion forums, live classrooms, and feedback portals. Any abusive, harassing, or spammy conduct will result in account suspension.',
        ),
        _buildSectionHeader(context, '4. Intellectual Property'),
        _buildParagraph(
          context,
          'All lecture materials, notes, test series, and design assets are the exclusive intellectual property of Roots Classes.',
        ),
      ],
    );
  }

  Widget _buildPrivacyContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, '1. Data We Collect'),
        _buildParagraph(
          context,
          'Roots Classes collects your full name, email address, password hash, device identifiers, and academic progress data to provide a personalized learning journey.',
        ),
        _buildSectionHeader(context, '2. How We Use Information'),
        _buildParagraph(
          context,
          'Your information is used strictly to authenticate you, secure your student profile, deliver course updates, and provide academic support.',
        ),
        _buildSectionHeader(context, '3. Data Security & Cryptography'),
        _buildParagraph(
          context,
          'All passwords are salted and cryptographically hashed using standard cryptographic algorithms. Plaintext passwords are never saved or exposed.',
        ),
        _buildSectionHeader(context, '4. Third-Party Sharing'),
        _buildParagraph(
          context,
          'We do not sell your personal data to marketing vendors. Academic records remain private between you and your instructors.',
        ),
      ],
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.md, bottom: AppSpace.xs),
      child: Text(
        title,
        style: context.body.copyWith(
          fontWeight: FontWeight.w700,
          color: context.isDark
              ? context.palette.textPrimary
              : context.colors.primary,
        ),
      ),
    );
  }

  Widget _buildParagraph(BuildContext context, String text) {
    return Text(text, style: context.bodyMuted);
  }
}
