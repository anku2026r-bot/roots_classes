import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../widgets/app_card.dart';
import '../widgets/app_logo.dart';
import '../widgets/contact_card.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  static const _points = [
    (
      Icons.lightbulb_rounded,
      Color(0xFFD97706),
      'Concepts first',
      'We build each formula from the beginning, so students understand it '
          'instead of memorising it.',
    ),
    (
      Icons.edit_note_rounded,
      AppColors.primary,
      'Regular practice',
      'Lectures and tests let students revise each topic at their own pace.',
    ),
    (
      Icons.groups_rounded,
      Color(0xFF059669),
      'Small batches',
      'At most 30 students in a batch, so every student gets attention.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    Widget heading(String text) => Padding(
          padding: const EdgeInsets.only(
            top: AppSpace.xl,
            bottom: AppSpace.md,
          ),
          child: Text(
            text,
            style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('About us')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          const SizedBox(height: AppSpace.sm),
          const AppLogo(iconSize: 72, showTagline: false),
          const SizedBox(height: AppSpace.lg),
          Text(
            'Roots Classes is a coaching institute in Ludhiana, Punjab. We '
            'prepare students for JEE Main & Advanced, NEET UG, CBSE boards '
            'and foundation exams.',
            textAlign: TextAlign.center,
            style: context.bodyMuted,
          ),
          heading('How we teach'),
          AppCard(
            padding: const EdgeInsets.all(AppSpace.lg),
            radius: AppRadii.lg,
            child: Column(
              children: [
                for (final (i, (icon, color, title, text)) in _points.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpace.lg),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppIconTile(icon: icon, color: color),
                        const SizedBox(width: AppSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: context.label.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpace.xxs),
                              Text(
                                text,
                                style: context.caption.copyWith(
                                  fontSize: 13.5,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          heading('From our founder'),
          AppCard(
            padding: const EdgeInsets.all(AppSpace.lg),
            radius: AppRadii.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '“At Roots Classes, we believe that competitive exam '
                  'excellence is not a matter of luck — it is the science of '
                  'conceptual mastery, systematic practice, and unyielding '
                  'discipline.”',
                  style: context.body,
                ),
                const SizedBox(height: AppSpace.md),
                Text(
                  'Akash Deep',
                  style: context.label.copyWith(fontWeight: FontWeight.w700),
                ),
                Text('Founder & Academic Director', style: context.caption),
              ],
            ),
          ),
          heading('Visit or contact us'),
          const ContactCard(showDirections: true),
        ],
      ),
    );
  }
}
