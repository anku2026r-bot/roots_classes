import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_tokens.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bouncing_pressable.dart';
import '../../widgets/stat_tile.dart';

/// The banner at the top of the profile: the academy header, the student
/// badge, the four figures and the completion bar.
///
/// This was the first 470 lines of `StudentProfileScreen.build()`. Pulling it
/// out means switching tabs no longer rebuilds it.
class ProfileHeroCard extends StatelessWidget {
  final String userName;
  final String userEmail;
  final String studentId;
  final String userCourse;
  final String userClass;
  final bool isVerified;
  final int enrolledCount;
  final int testsCount;
  final VoidCallback onEditProfile;

  const ProfileHeroCard({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.studentId,
    required this.userCourse,
    required this.userClass,
    required this.isVerified,
    required this.enrolledCount,
    required this.testsCount,
    required this.onEditProfile,
  });

  void _copyRollNumber(BuildContext context) {
    Clipboard.setData(ClipboardData(text: studentId));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Roll No "$studentId" copied!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0284C7),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AppCard(
      raised: true,
      radius: AppRadii.xl,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: AppRadii.xlAll,
        child: Column(
          children: [
            // Top Curved Academy Header Banner
            Container(
              height: 96,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.md,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0B132B), // Obsidian Slate
                    Color(0xFF1E3A8A), // Prestige Royal Navy
                    Color(0xFF0284C7), // Electric Ocean Blue
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Brand Tagline
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AppSpace.xs),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white30, width: 0.8),
                          ),
                          child: const Icon(
                            Icons.school_rounded,
                            size: 14,
                            color: Color(0xFFFBBF24),
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'ROOTS CLASSES',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.caption.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'EXCELLENCE â€¢ EST. 2012',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.8,
                                  color: Colors.white.withValues(alpha: 0.75),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: AppSpace.sm),

                  // Top Right Gold Scholarship Ribbon
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.sm,
                      vertical: AppSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
                      ),
                      borderRadius: AppRadii.lgAll,
                      boxShadow: AppShadows.glow(const Color(0xFFF59E0B)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.stars_rounded, size: 12.5, color: Color(0xFFB45309)),
                        const SizedBox(width: AppSpace.xs),
                        Text(
                          'RSAT 100% SCHOLAR',
                          style: context.caption.copyWith(
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFFB45309),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Student Info Body Section
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                children: [
                  // Profile Avatar & Info Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Glowing Avatar with Camera Badge
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 68,
                            height: 68,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2563EB), Color(0xFF0284C7)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: AppShadows.glow(const Color(0xFF0284C7)),
                            ),
                            child: Center(
                              child: Text(
                                userName.isNotEmpty ? userName[0].toUpperCase() : 'S',
                                style: context.headline.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: -2,
                            right: -2,
                            child: InkWell(
                              onTap: onEditProfile,
                              child: Container(
                                padding: const EdgeInsets.all(AppSpace.xs),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0284C7),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: palette.card,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 10,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(width: AppSpace.md),

                      // Student Name, Email, Copyable Roll Number
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    userName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.subtitle.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (isVerified) ...[
                                  const SizedBox(width: AppSpace.xs),
                                  const Icon(
                                    Icons.verified_rounded,
                                    size: 17,
                                    color: Color(0xFF0284C7),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: AppSpace.xxs),
                            Text(
                              userEmail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.caption,
                            ),
                            const SizedBox(height: AppSpace.sm),

                            // Interactive Copy Roll Number Pill
                            InkWell(
                              onTap: () => _copyRollNumber(context),
                              borderRadius: AppRadii.smAll,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpace.sm,
                                  vertical: AppSpace.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.inputFill,
                                  borderRadius: AppRadii.smAll,
                                  border: Border.all(
                                    color: palette.border,
                                    width: 0.8,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.content_copy_rounded,
                                      size: 10,
                                      color: Color(0xFF0284C7),
                                    ),
                                    const SizedBox(width: AppSpace.xs),
                                    Text(
                                      'Roll No: $studentId',
                                      style: context.caption
                                          .copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: palette.textPrimary,
                                          )
                                          .tabular,
                                    ),
                                    const SizedBox(width: AppSpace.xs),
                                    Text(
                                      '(Tap to copy)',
                                      style: context.caption,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Edit Profile Pill Button
                      BouncingPressable(
                        onTap: onEditProfile,
                        borderRadius: AppRadii.lgAll,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: AppSpace.xs,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0284C7).withValues(alpha: 0.08),
                            borderRadius: AppRadii.lgAll,
                            border: Border.all(
                              color: const Color(0xFF0284C7).withValues(alpha: 0.3),
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.edit_outlined, size: 11, color: Color(0xFF0284C7)),
                              const SizedBox(width: AppSpace.xs),
                              Text(
                                'Edit',
                                style: context.caption.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0284C7),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpace.md),

                  // Program Capsule Tag
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.sm,
                      vertical: AppSpace.xs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.primarySoft,
                      borderRadius: AppRadii.smAll,
                      border: Border.all(
                        color: context.colors.primary.withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.school_rounded, size: 12.5, color: Color(0xFF2563EB)),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: Text(
                            '$userCourse • Class $userClass',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: context.isDark
                                  ? const Color(0xFF93C5FD)
                                  : const Color(0xFF1E40AF),
                            ),
                          ),
                        ),
                        const AppBadge(
                          label: 'ACTIVE',
                          color: Color(0xFF15803D),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpace.md),

                  // Integrated 4-Metric Grid inside Hero Card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpace.sm,
                      horizontal: AppSpace.sm,
                    ),
                    decoration: BoxDecoration(
                      color: palette.background,
                      borderRadius: AppRadii.smAll,
                      border: Border.all(color: palette.border, width: 0.8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: StatTile(
                            value: '$enrolledCount',
                            label: 'Batches',
                            icon: Icons.school_rounded,
                            tone: const Color(0xFF0284C7),
                          ),
                        ),
                        const _MetricDivider(),
                        Expanded(
                          child: StatTile(
                            value: '$testsCount',
                            label: 'Tests',
                            icon: Icons.analytics_rounded,
                            tone: const Color(0xFF7C3AED),
                          ),
                        ),
                        const _MetricDivider(),
                        const Expanded(
                          child: StatTile(
                            value: '94.8%',
                            label: 'Attendance',
                            icon: Icons.check_circle_rounded,
                            tone: Color(0xFF10B981),
                          ),
                        ),
                        const _MetricDivider(),
                        const Expanded(
                          child: StatTile(
                            value: 'Top 1%',
                            label: 'Center Rank',
                            icon: Icons.military_tech_rounded,
                            tone: Color(0xFFD97706),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpace.sm),

                  // Profile Completion Mini Bar
                  Row(
                    children: [
                      const Icon(Icons.verified_user_rounded, size: 12, color: Color(0xFF10B981)),
                      const SizedBox(width: AppSpace.xs),
                      Text(
                        'Profile 85% Completed',
                        style: context.caption
                            .copyWith(
                              fontWeight: FontWeight.w700,
                              color: palette.textPrimary,
                            )
                            .tabular,
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: AppRadii.pillAll,
                          child: LinearProgressIndicator(
                            value: 0.85,
                            minHeight: 4,
                            backgroundColor: palette.border,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      InkWell(
                        onTap: onEditProfile,
                        child: Text(
                          'Complete Now >',
                          style: context.caption.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0284C7),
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
      ),
    );
  }
}

/// The hairline between two figures in the metric row.
class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      color: context.palette.border,
    );
  }
}
