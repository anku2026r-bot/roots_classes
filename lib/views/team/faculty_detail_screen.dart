import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/team_member_model.dart';
import '../counseling/academic_counseling_screen.dart';
import '../widgets/app_card.dart';

class FacultyDetailScreen extends StatelessWidget {
  final TeamMemberModel member;

  const FacultyDetailScreen({
    super.key,
    required this.member,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = context.colors.primary;

    return Scaffold(
      appBar: AppBar(
        // A generic heading when the server did not name this person, rather
        // than a blank app bar.
        title: Text(member.name.trim().isEmpty ? 'Faculty Profile' : member.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Faculty Profile',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing faculty profile...'), duration: Duration(milliseconds: 600)),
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
                // Faculty Header Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpace.xl),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: context.isDark
                          ? [palette.card, palette.background]
                          : const [AppColors.primary, Color(0xFF1D4ED8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: AppRadii.xlAll,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white24,
                        backgroundImage: member.avatarUrl != null && member.avatarUrl!.isNotEmpty
                            ? NetworkImage(member.avatarUrl!)
                            : null,
                        child: member.avatarUrl == null || member.avatarUrl!.isEmpty
                            // An initial only when there is a name to take it
                            // from; otherwise a plain person icon rather than
                            // a made-up letter.
                            ? (member.name.trim().isEmpty
                                ? const Icon(
                                    Icons.person_rounded,
                                    size: 40,
                                    color: Colors.white,
                                  )
                                : Text(
                                    member.name[0],
                                    style: context.display.copyWith(
                                      color: Colors.white,
                                    ),
                                  ))
                            : null,
                      ),
                      const SizedBox(width: AppSpace.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Subject pill, name and experience: each line
                            // appears only if the server sent it. These are
                            // claims about a real person.
                            if (member.subject.trim().isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpace.sm,
                                  vertical: AppSpace.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: AppRadii.smAll,
                                ),
                                child: Text(
                                  member.subject.toUpperCase(),
                                  style: context.caption.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                            if (member.name.trim().isNotEmpty) ...[
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                member.name,
                                style: context.title.copyWith(color: Colors.white),
                              ),
                            ],
                            if (member.experience.trim().isNotEmpty) ...[
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                member.experience,
                                style: context.label.copyWith(
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xl),

                // Academic credentials. Each row needs a value from the server;
                // the heading and the card go when none of them has one, so
                // the screen never shows a label with nothing beside it.
                ..._buildCredentialsBlock(context, palette.inputFill),

                // About Mentor - the bio as written, or nothing. The old
                // fallback paragraph described this teacher's dedication and
                // pedagogy without anybody having said so.
                if (member.bio.trim().isNotEmpty) ...[
                  Text('About Mentor', style: context.subtitle),
                  const SizedBox(height: AppSpace.md),
                  Text(member.bio, style: context.bodyMuted),
                  const SizedBox(height: AppSpace.xl),
                ],

                // Mentorship CTA
                Container(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: AppRadii.xlAll,
                    border: Border.all(color: accent.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.school_rounded, color: accent),
                          const SizedBox(width: AppSpace.sm),
                          Text('Want 1-on-1 Guidance?', style: context.subtitle),
                        ],
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        member.name.trim().isEmpty
                            ? 'Book a personalized doubt clearance and study roadmap session.'
                            : 'Book a personalized doubt clearance and study roadmap session with ${member.name}.',
                        style: context.label.copyWith(
                          fontWeight: FontWeight.w400,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            AppNavigator.push(
                              context,
                              AcademicCounselingScreen(initialStream: member.subject),
                            );
                          },
                          child: const Text('Schedule Mentorship Session'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The credentials card: one row per field the server actually filled in,
  /// with dividers only between the rows that survive. Returns nothing - not
  /// even the heading - when all three fields are empty.
  List<Widget> _buildCredentialsBlock(BuildContext context, Color cardColor) {
    final fields = <(String, String)>[
      ('Designation', member.designation.trim()),
      ('Subject Domain', member.subject.trim()),
      ('Teaching Experience', member.experience.trim()),
    ].where((f) => f.$2.isNotEmpty).toList();

    if (fields.isEmpty) return const [];

    final rows = <Widget>[];
    for (final field in fields) {
      if (rows.isNotEmpty) {
        rows.add(const Divider(height: AppSpace.lg));
      }
      rows.add(_buildDetailRow(context, field.$1, field.$2));
    }

    return [
      Text('Academic Credentials & Role', style: context.subtitle),
      const SizedBox(height: AppSpace.md),
      AppCard(
        color: cardColor,
        child: Column(children: rows),
      ),
      const SizedBox(height: AppSpace.xl),
    ];
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: context.label.copyWith(
            fontWeight: FontWeight.w400,
            color: context.palette.textSecondary,
          ),
        ),
        Text(
          value,
          style: context.label.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
