import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Privacy Policy',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 350));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Roots Classes Privacy Policy',
                style: context.title,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                'How we collect, protect, and respect your academic data',
                style: context.caption,
              ),
              const SizedBox(height: AppSpace.xl),

              _buildSection(
                context,
                '1. Information We Collect',
                '• Account details: name, email address, mobile number, class, course target and password (stored only in hashed form).\n• Optional profile details: date of birth, gender and address.\n• Learning activity: enrolled courses, progress, test answers and results.\n• Technical data: IP address, device type and identifiers used by the YouTube video player.\n\nThe app does not ask for your location, contacts, camera, microphone or files, and it does not show ads.',
              ),
              _buildSection(
                context,
                '2. How We Use Student Data',
                'Your information is used solely to:\n• Provide online video lectures and personalized test analysis\n• Send crucial batch schedules, admit card notifications, and exam alerts\n• Share academic progress reports with parents or guardians\n• Verify fee receipts and scholarship eligibility.',
              ),
              _buildSection(
                context,
                '3. Non-Disclosure & Data Security',
                'Roots Classes maintains strict data confidentiality. We do NOT sell, rent, or trade your student phone numbers or contact details to third-party marketing companies.\n\nVideo lectures are played by YouTube, which receives data such as your IP address, device identifiers and what you watch, under the Google Privacy Policy. Our hosting, database and file storage providers handle data only to run the service. The full policy is at www.rootsclasses.in/privacy-policy.',
              ),
              _buildSection(
                context,
                '4. Payment Security',
                'All fee transactions are processed through RBI-approved encrypted payment gateways (such as Razorpay). We never store your credit card CVV, netbanking passwords, or UPI PINs.',
              ),
              _buildSection(
                context,
                '5. Account Rights & Deletion',
                'You can delete your account and its data at any time from Profile > Delete Account, or at www.rootsclasses.in/delete-account. For help, contact rootsclasses1313@gmail.com.',
              ),
              const SizedBox(height: AppSpace.xl),

              Center(
                child: Text(
                  'Roots Coaching Institute • Ludhiana, Punjab • rootsclasses1313@gmail.com',
                  textAlign: TextAlign.center,
                  style: context.caption,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildSection(BuildContext context, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.subtitle.copyWith(color: context.colors.primary),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            content,
            style: context.bodyMuted,
          ),
        ],
      ),
    );
  }
}
