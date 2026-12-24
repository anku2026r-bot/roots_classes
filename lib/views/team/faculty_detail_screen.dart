import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import '../../models/team_member_model.dart';
import '../widgets/app_card.dart';
import '../widgets/contact_card.dart';
import '../widgets/network_photo.dart';

/// One teacher. Every line is what the server says about a real person; what
/// it does not say is left out.
class FacultyDetailScreen extends StatelessWidget {
  final TeamMemberModel member;

  const FacultyDetailScreen({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    final name = member.name.trim();
    final bio = member.bio.trim();
    final badges = [
      member.subject.trim(),
      member.experience.trim(),
    ].where((t) => t.isNotEmpty);

    return Scaffold(
      appBar: AppBar(title: const Text('Teacher')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          const SizedBox(height: AppSpace.sm),
          Center(
            child: ClipOval(
              child: SizedBox.square(
                dimension: 136,
                child: NetworkPhoto(
                  url: member.avatarUrl,
                  alignment: Alignment.topCenter,
                  placeholder: ColoredBox(
                    color: context.palette.primarySoft,
                    child: Icon(
                      Icons.person_rounded,
                      size: 44,
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          if (name.isNotEmpty)
            Text(
              name,
              textAlign: TextAlign.center,
              style: context.headline.copyWith(fontWeight: FontWeight.w700),
            ),
          if (badges.isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpace.sm,
              runSpacing: AppSpace.xs,
              children: [for (final b in badges) AppBadge(label: b)],
            ),
          ],
          if (bio.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xl),
            AppCard(
              padding: const EdgeInsets.all(AppSpace.lg),
              radius: AppRadii.lg,
              child: Text(bio, style: context.body),
            ),
          ],
          const SizedBox(height: AppSpace.xl),
          Text(
            'Have a question?',
            style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpace.md),
          const ContactCard(),
        ],
      ),
    );
  }
}
