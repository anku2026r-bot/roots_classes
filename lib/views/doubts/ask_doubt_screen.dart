import 'package:flutter/material.dart';
import '../widgets/help_page.dart';

/// How to get a doubt answered. The server has nowhere to send one, so there
/// is no form; WhatsApp reaches a teacher directly.
class AskDoubtScreen extends StatelessWidget {
  const AskDoubtScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const HelpPage(
      appBarTitle: 'Doubts',
      icon: Icons.forum_rounded,
      title: 'Stuck on a question?',
      message: 'Send it to our teachers and get help understanding it.',
      steps: [
        'Take a clear photo of the question.',
        'Send it on WhatsApp with your class and subject.',
        'Or call us, or visit the Ludhiana centre.',
      ],
    );
  }
}
