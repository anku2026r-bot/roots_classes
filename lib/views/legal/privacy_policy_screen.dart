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
        actions: [
          IconButton(
            tooltip: 'Refresh Policy',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing privacy policy...'), duration: Duration(milliseconds: 600)),
              );
              await Future.delayed(const Duration(milliseconds: 350));
            },
          ),
        ],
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
                'We collect student personal information necessary for academic enrollment, including full name, email address, mobile number, current class, competitive target (JEE/NEET/Boards), and test performance scores.',
              ),
              _buildSection(
                context,
                '2. How We Use Student Data',
                'Your information is used solely to:\n• Provide online video lectures and personalized test analysis\n• Send crucial batch schedules, admit card notifications, and exam alerts\n• Share academic progress reports with parents or guardians\n• Verify fee receipts and scholarship eligibility.',
              ),
              _buildSection(
                context,
                '3. Non-Disclosure & Data Security',
                'Roots Classes maintains strict data confidentiality. We do NOT sell, rent, or trade your student phone numbers or contact details to third-party marketing companies.',
              ),
              _buildSection(
                context,
                '4. Payment Security',
                'All fee transactions are processed through RBI-approved encrypted payment gateways (such as Razorpay). We never store your credit card CVV, netbanking passwords, or UPI PINs.',
              ),
              _buildSection(
                context,
                '5. Account Rights & Deletion',
                'Students may request updates or deletion of their account records at any time by contacting us at rootsclasses1313@gmail.com.',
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
