import 'package:flutter/material.dart';
import '../widgets/help_page.dart';

/// Admission, counselling and the scholarship test, all arranged by phone.
class AcademicCounselingScreen extends StatelessWidget {
  /// What the student was looking at, so they know what to ask about.
  final String? topic;

  const AcademicCounselingScreen({super.key, this.topic});

  @override
  Widget build(BuildContext context) {
    final about = topic?.trim() ?? '';
    return HelpPage(
      appBarTitle: 'Admission & counselling',
      icon: Icons.support_agent_rounded,
      title: about.isEmpty || about == 'Roots Classes'
          ? 'Talk to our team'
          : about,
      message: 'We will help you choose the right course and explain '
          'admission, fees and the RSAT scholarship test at our Ludhiana '
          'centre.',
    );
  }
}
