import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/contact_card.dart';

/// Answers about using the app. Each one describes what the app does today.
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  static const _faqs = [
    (
      'How do I join a course?',
      'Open the Classes tab, choose a course and tap Enroll. It then appears '
          'under Learning.',
    ),
    (
      'Where are my lectures and notes?',
      'Open a course you have joined. Lectures play inside the app, and notes '
          'open as PDFs.',
    ),
    (
      'How do the tests work?',
      'Open the Tests tab, choose a test and read its instructions. The timer '
          'starts when you begin, and the test is submitted by itself when '
          'the time is over.',
    ),
    (
      'Where can I see my test scores?',
      'Open Learning and choose Test results.',
    ),
    (
      'I forgot my password. What should I do?',
      'On the sign-in page tap Forgot Password. We send a code to your email, '
          'and you can then set a new password.',
    ),
    (
      'How do I get a doubt solved?',
      'Send a photo of the question on WhatsApp, call us, or visit the '
          'Ludhiana centre.',
    ),
    (
      'How do I delete my account?',
      'Open Profile and choose Delete account. This cannot be undone.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & FAQs')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            AppCard(
              padding: EdgeInsets.zero,
              radius: AppRadii.lg,
              child: Column(
                children: [
                  for (final (i, (question, answer)) in _faqs.indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    ExpansionTile(
                      shape: const Border(),
                      collapsedShape: const Border(),
                      tilePadding:
                          const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                      childrenPadding: const EdgeInsets.fromLTRB(
                        AppSpace.lg,
                        0,
                        AppSpace.lg,
                        AppSpace.lg,
                      ),
                      expandedAlignment: Alignment.centerLeft,
                      title: Text(
                        question,
                        style: context.label
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      children: [
                        Text(
                          answer,
                          style: context.bodyMuted.copyWith(fontSize: 13.5),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            Text(
              'Still need help?',
              style: context.title.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.md),
            const ContactCard(),
          ],
        ),
      ),
    );
  }
}
