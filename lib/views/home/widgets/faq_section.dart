import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../widgets/app_card.dart';
import '../../widgets/section_header.dart';

class FaqSection extends StatelessWidget {
  const FaqSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;
    final isTablet = context.isTablet;

    final faqs = [
      _FaqItem(
        question: 'What courses are offered at Roots Classes?',
        answer:
            'We provide structured, result-driven programs for Foundation (Classes 8th, 9th, 10th), Medical Entrance (NEET-UG), Engineering Entrance (IIT-JEE Main + Advanced), and our signature 100-Day Board Percentage Booster courses.',
      ),
      _FaqItem(
        question: 'How are live classes and recorded lectures conducted?',
        answer:
            'Lectures are streamed in ultra-HD with real-time interactive chat for instant doubt resolution. High-quality recorded archives, digital notes, and Daily Practice Problems (DPPs) are available 24/7 on our platform.',
      ),
      _FaqItem(
        question: 'Do you provide mock test series with detailed solutions?',
        answer:
            'Yes! Every student gets access to weekly chapter-wise tests and full-length all-India mock tests mirroring official NTA/CBSE exam patterns with detailed AI-powered performance diagnostics and video solutions.',
      ),
      _FaqItem(
        question: 'How can I apply for the 100% Scholarship Program?',
        answer:
            'You can appear for the Roots Scholarship Admission Test (RSAT) conducted online and at our Ludhiana centre to qualify for up to 100% scholarship on program tuition fees.',
      ),
      _FaqItem(
        question: 'Is 1-on-1 personal doubt mentorship available?',
        answer:
            'Yes. Beyond regular classes, we host scheduled 1-on-1 doubt counters and dedicated WhatsApp mentor groups where teachers personally guide you through every complex problem.',
      ),
      _FaqItem(
        question: 'Are printed study materials and NCERT notes included?',
        answer:
            'Complete study packages including NCERT line-by-line concept maps, formula cheat sheets, past 15 years question banks, and mock question books are included with full programs.',
      ),
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop
            ? AppSpace.xxl
            : (isTablet ? AppSpace.xl : AppSpace.lg),
        vertical: AppSpace.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'FREQUENTLY ASKED QUESTIONS',
            title: 'Got Questions? We Have Answers',
            subtitle:
                'Everything you need to know about our batches, admission process, test series, and scholarship test.',
          ),
          const SizedBox(height: AppSpace.lg),

          // FAQ Accordion List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: faqs.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
            itemBuilder: (context, index) {
              final faq = faqs[index];
              return AppCard(
                padding: EdgeInsets.zero,
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.lg,
                      vertical: AppSpace.xs,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      AppSpace.lg,
                      0,
                      AppSpace.lg,
                      AppSpace.lg,
                    ),
                    iconColor: context.colors.primary,
                    collapsedIconColor: context.palette.textSecondary,
                    title: Text(faq.question, style: context.subtitle),
                    children: [
                      Text(faq.answer, style: context.bodyMuted),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});
}
