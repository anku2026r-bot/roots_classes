import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../widgets/app_card.dart';
import 'profile_tiles.dart';

/// Tab 1 of the profile: batches, test reports, performance and the
/// academic programme panel.
class AcademicsTab extends StatelessWidget {
  final int enrolledCount;
  final int testsCount;
  final String userClass;
  final String userCourse;

  const AcademicsTab({
    super.key,
    required this.enrolledCount,
    required this.testsCount,
    required this.userClass,
    required this.userCourse,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ProfileActionTile(
                title: 'My Batches',
                value: '$enrolledCount Enrolled',
                subtitle: 'Live & Classroom',
                icon: Icons.school_rounded,
                color: const Color(0xFF0284C7),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$enrolledCount active batches enrolled'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: const Color(0xFF0284C7),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: ProfileActionTile(
                title: 'Test Reports',
                value: '$testsCount Attempted',
                subtitle: 'Rank & Performance',
                icon: Icons.analytics_rounded,
                color: const Color(0xFF7C3AED),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Viewing comprehensive test analytics & ranking'),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Color(0xFF7C3AED),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpace.lg),

        // Performance & Mentorship Section
        ProfileSectionCard(
          title: 'Academic Performance & Mentorship',
          icon: Icons.military_tech_rounded,
          children: [
            AppCard(
              color: context.palette.inputFill,
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpace.sm),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 24),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Classroom Attendance: 94.8%',
                          style: context.label
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                color: context.palette.textPrimary,
                              )
                              .tabular,
                        ),
                        const SizedBox(height: AppSpace.xxs),
                        Text(
                          '54 out of 57 lectures attended • Excellent consistency',
                          style: context.caption.tabular,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.md),
            ProfileInfoTile(
              icon: Icons.leaderboard_rounded,
              iconColor: const Color(0xFFF59E0B),
              label: 'Overall Center Rank',
              value: '#14 in North Zone (Top 1%)',
              trailing: const AppBadge(
                label: 'Top 1%',
                color: Color(0xFFD97706),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            ProfileInfoTile(
              icon: Icons.person_pin_rounded,
              iconColor: const Color(0xFF0078FF),
              label: 'Academic Mentor',
              value: 'Er. Subhash Sir (Physics Lead)',
              trailing: const AppBadge(
                label: 'Assigned',
                color: Color(0xFF0078FF),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            const ProfileInfoTile(
              icon: Icons.alarm_rounded,
              iconColor: Color(0xFF7C3AED),
              label: 'Next Scheduled Lecture',
              value: 'Tomorrow • 09:00 AM (Organic Chemistry)',
            ),
          ],
        ),

        const SizedBox(height: AppSpace.lg),

        // Academic Program Overview Card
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
                      AppBadge(
                        label: 'Class $userClass',
                        color: const Color(0xFF0078FF),
                        solid: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    userCourse,
                    style: context.subtitle.copyWith(
                      fontWeight: FontWeight.w800,
                      color: context.palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 14, color: Color(0xFFFB0500)),
                      const SizedBox(width: AppSpace.xs),
                      Expanded(
                        child: Text(
                          'Roots Flagship Center, Ludhiana • Offline Batch',
                          style: context.caption.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
