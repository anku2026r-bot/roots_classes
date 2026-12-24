import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import 'app_card.dart';
import 'contact_card.dart';

/// A page that explains something and gives the ways to reach the centre.
/// Doubts and counselling are both this.
class HelpPage extends StatelessWidget {
  final String appBarTitle;
  final IconData icon;
  final String title;
  final String message;

  /// Short numbered steps, under the message.
  final List<String> steps;

  const HelpPage({
    super.key,
    required this.appBarTitle,
    required this.icon,
    required this.title,
    required this.message,
    this.steps = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(appBarTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            const SizedBox(height: AppSpace.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: AppIconTile(
                icon: icon,
                color: context.colors.primary,
                size: 44,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            Text(
              title,
              style: context.headline.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(message, style: context.bodyMuted),
            for (final (i, step) in steps.indexed) ...[
              const SizedBox(height: AppSpace.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: context.palette.primarySoft,
                    child: Text(
                      '${i + 1}',
                      style: context.caption.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Text(step, style: context.body),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpace.xl),
            const ContactCard(),
          ],
        ),
      ),
    );
  }
}
