import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import 'profile_tiles.dart';

/// Tab 1 of the profile: batches, test reports and the academic programme
/// panel.
///
/// The "Academic Performance & Mentorship" panel that used to sit between them
/// has gone. Every line in it was the same for every student and came from
/// nowhere: "Classroom Attendance: 94.8%", "54 out of 57 lectures attended •
/// Excellent consistency", "Overall Center Rank: #14 in North Zone (Top 1%)",
/// "Academic Mentor: Er. Subhash Sir (Physics Lead)" and "Next Scheduled
/// Lecture: Tomorrow • 09:00 AM (Organic Chemistry)". With all five removed
/// the panel held nothing, so the panel went too.
///
/// TODO(backend): to bring that panel back the profile response would have to
/// carry, per student: attendance as attended/held lecture counts over a named
/// period; a rank as the student's position plus the size and name of the group
/// it is measured in; the assigned mentor's name and subject; and the next
/// scheduled lecture's start time and subject (which belongs to the timetable,
/// not the profile).
class AcademicsTab extends StatelessWidget {
  /// Null until the classes controller has loaded - not the same as being
  /// enrolled in none, so the tile is hidden rather than showing 0.
  final int? enrolledCount;

  /// Null until the test-series controller has loaded.
  final int? testsCount;

  final String? userClass;
  final String? userCourse;

  const AcademicsTab({
    super.key,
    this.enrolledCount,
    this.testsCount,
    this.userClass,
    this.userCourse,
  });

  @override
  Widget build(BuildContext context) {
    final hasCourse = userCourse != null && userCourse!.isNotEmpty;
    final hasClass = userClass != null && userClass!.isNotEmpty;

    final countTiles = <Widget>[
      if (enrolledCount != null)
        ProfileActionTile(
          title: 'My Batches',
          value: '${enrolledCount!} Enrolled',
          subtitle: 'Live & Classroom',
          icon: Icons.school_rounded,
          color: const Color(0xFF0284C7),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${enrolledCount!} active batches enrolled'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: const Color(0xFF0284C7),
              ),
            );
          },
        ),
      if (testsCount != null)
        ProfileActionTile(
          title: 'Test Reports',
          value: '${testsCount!} Attempted',
          subtitle: 'Rank & Performance',
          icon: Icons.analytics_rounded,
          color: const Color(0xFF7C3AED),
          onTap: () {
            // This used to say "Viewing comprehensive test analytics &
            // ranking" while opening nothing at all. It states the count it
            // has instead.
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${testsCount!} tests attempted'),
                behavior: SnackBarBehavior.floating,
                backgroundColor: const Color(0xFF7C3AED),
              ),
            );
          },
        ),
    ];

    // Nothing loaded and nothing on the account: say so, rather than render a
    // blank stretch of page.
    if (countTiles.isEmpty && !hasCourse && !hasClass) {
      return const EmptyState(
        icon: Icons.school_rounded,
        title: 'Nothing to show yet',
        message:
            'Your batches, test attempts and programme appear here once they '
            'have loaded.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (countTiles.isNotEmpty) ...[
          Row(
            children: [
              for (var i = 0; i < countTiles.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpace.md),
                Expanded(child: countTiles[i]),
              ],
            ],
          ),
          const SizedBox(height: AppSpace.lg),
        ],

        // Academic Program Overview Card - only when we know the programme.
        if (hasCourse || hasClass)
        ProfileSectionCard(
          title: 'Academic Program Details',
          icon: Icons.school_rounded,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: context.isDark
                      ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                      : [const Color(0xFFF0F7FF), const Color(0xFFE0EFFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadii.lgAll,
                border: Border.all(
                  color: const Color(0xFF0078FF).withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.school_rounded, color: Color(0xFF0078FF), size: 18),
                          const SizedBox(width: AppSpace.sm),
                          Text(
                            'ACADEMIC PROGRAM',
                            style: context.caption.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: const Color(0xFF0078FF),
                            ),
                          ),
                        ],
                      ),
                      if (hasClass)
                        AppBadge(
                          label: 'Class ${userClass!}',
                          color: const Color(0xFF0078FF),
                          solid: true,
                        ),
                    ],
                  ),
                  if (hasCourse) ...[
                    const SizedBox(height: AppSpace.sm),
                    Text(
                      userCourse!,
                      style: context.subtitle.copyWith(
                        fontWeight: FontWeight.w800,
                        color: context.palette.textPrimary,
                      ),
                    ),
                  ],
                  // "Roots Flagship Center, Ludhiana • Offline Batch" was
                  // printed here for every student. Nothing on the account
                  // says which centre a student attends, or whether their
                  // batch is offline.
                  // TODO(backend): send the enrolled batch's own centre name
                  // and mode (online/offline) with the profile or the
                  // enrolment.
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
