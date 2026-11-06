import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Terms of Service',
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Terms',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing terms of service...'), duration: Duration(milliseconds: 600)),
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
                'Roots Classes Terms & Conditions',
                style: context.title,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                'Last Updated: January 2025 • Official Student Policy',
                style: context.caption,
              ),
              const SizedBox(height: AppSpace.xl),

              _buildSection(
                context,
                '1. Acceptance of Terms',
                'By accessing or registering with Roots Classes (Roots Coaching Institute, Ludhiana), you agree to be bound by these Terms of Service. If you do not agree to these terms, please do not use our app or enrolled services.',
              ),
              _buildSection(
                context,
                '2. Course Access & Content Licensing',
                'All study materials, video lectures, test series, DPPs, and problem solutions provided in this application are the copyrighted property of Roots Classes. Students are granted a non-transferable, single-user license solely for personal educational use.',
              ),
              _buildSection(
                context,
                '3. Student Account Security',
                'You are responsible for safeguarding your login credentials. Sharing accounts, recording lectures, or distributing copyrighted PDF question papers will result in immediate termination of account access without refund.',
              ),
              _buildSection(
                context,
                '4. Tuition Fees, RSAT Scholarships & Refunds',
                'All fees paid for online or offline classroom courses are strictly subject to Roots Classes enrollment guidelines. Scholarship waivers awarded through RSAT are non-transferable and applicable exclusively to the recipient student.',
              ),
              _buildSection(
                context,
                '5. Online Test Conduct & Honor Code',
                'Students appearing for all-India mock test series must adhere to the examination rules. Unfair means or multi-device attempts will invalidate predicted rank and analytics certificates.',
              ),
              _buildSection(
                context,
                '6. Governing Law & Contact Jurisdiction',
                'These terms are governed by the laws of India. Any disputes are subject to the exclusive jurisdiction of the competent courts in Ludhiana, Punjab.',
              ),
              const SizedBox(height: AppSpace.xl),

              Center(
                child: Text(
                  'Roots Classes • Gill Rd, Ludhiana • rootsclasses1313@gmail.com',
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
