import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_tokens.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bouncing_pressable.dart';
import '../../widgets/stat_tile.dart';

/// The banner at the top of the profile: the academy header, the student
/// badge, the figures we actually have and the completion bar.
///
/// This was the first 470 lines of `StudentProfileScreen.build()`. Pulling it
/// out means switching tabs no longer rebuilds it.
///
/// Every nullable field below is left off the card when it is null or empty -
/// nothing here prints a 0, a dash or a stand-in value in place of a figure we
/// do not have.
class ProfileHeroCard extends StatelessWidget {
  final String userName;
  final String? userEmail;

  /// The account's own identifier. There is no roll-number field on the
  /// account, so this is the account id, labelled as such.
  final String? studentId;
  final String? userCourse;
  final String? userClass;
  final bool isVerified;

  /// Null until the classes controller has loaded a catalogue - which is not
  /// the same as "enrolled in none".
  final int? enrolledCount;

  /// Null until the test-series controller has loaded.
  final int? testsCount;

  /// How much of the account's optional detail is filled in, 0..1. Worked out
  /// from the fields on the account itself; null when there is no account
  /// loaded, in which case the bar is left off.
  final double? profileCompletion;

  final VoidCallback onEditProfile;

  const ProfileHeroCard({
    super.key,
    required this.userName,
    this.userEmail,
    this.studentId,
    this.userCourse,
    this.userClass,
    required this.isVerified,
    this.enrolledCount,
    this.testsCount,
    this.profileCompletion,
    required this.onEditProfile,
  });

  void _copyStudentId(BuildContext context) {
    final id = studentId;
    if (id == null || id.isEmpty) return;
    Clipboard.setData(ClipboardData(text: id));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Student ID "$id" copied!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0284C7),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final hasEmail = userEmail != null && userEmail!.isNotEmpty;
    final hasStudentId = studentId != null && studentId!.isNotEmpty;
    final hasCourse = userCourse != null && userCourse!.isNotEmpty;
    final hasClass = userClass != null && userClass!.isNotEmpty;

    // The programme line reads "<course> • Class <class>" when we have both,
    // and just the part we have when we only have one. With neither, the whole
    // capsule is left off rather than showing "• Class".
    final programmeLabel = hasCourse && hasClass
        ? '${userCourse!} • Class ${userClass!}'
        : hasCourse
            ? userCourse!
            : hasClass
                ? 'Class ${userClass!}'
                : null;

    // Two figures used to sit in this row for every student regardless of who
    // they were: "94.8% Attendance" and "Top 1% Center Rank". Neither came
    // from anywhere - there is no attendance or rank field on the account and
    // no endpoint that serves one - so both tiles are gone.
    // TODO(backend): to show attendance the server would need the student's
    // own lectures-attended and lectures-held counts (e.g. `attendance:
    // { attended, held }` on the profile response); to show a rank it would
    // need the student's position and the size and name of the group it is
    // measured in.
    final metrics = <Widget>[
      if (enrolledCount != null)
        StatTile(
          value: '${enrolledCount!}',
          label: 'Batches',
          icon: Icons.school_rounded,
          tone: const Color(0xFF0284C7),
        ),
      if (testsCount != null)
        StatTile(
          value: '${testsCount!}',
          label: 'Tests',
          icon: Icons.analytics_rounded,
          tone: const Color(0xFF7C3AED),
        ),
    ];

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
                                'EXCELLENCE • EST. 2012',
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

                  // A gold "RSAT 100% SCHOLAR" ribbon used to sit here for
                  // every student. Nothing on the account says who holds that
                  // scholarship.
                  // TODO(backend): to show it again the server would have to
                  // send the student's own awards - e.g. a `scholarships` list
                  // on the profile response with a name, the award year and
                  // the waiver percentage.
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
                            // No email on the account, no email line.
                            if (hasEmail) ...[
                              const SizedBox(height: AppSpace.xxs),
                              Text(
                                userEmail!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.caption,
                              ),
                            ],

                            // The copyable pill. It said "Roll No" and showed
                            // a number made up on the phone from the hash of
                            // the account id; there is no roll number on the
                            // account. It shows the account's own id now, and
                            // is left out when we have none.
                            // TODO(backend): send the centre's real roll number
                            // (e.g. `rollNumber` on the profile response) if
                            // this is to read "Roll No" again.
                            if (hasStudentId) ...[
                              const SizedBox(height: AppSpace.sm),
                              InkWell(
                                onTap: () => _copyStudentId(context),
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
                                      Flexible(
                                        child: Text(
                                          'Student ID: ${studentId!}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.caption
                                              .copyWith(
                                                fontWeight: FontWeight.w700,
                                                color: palette.textPrimary,
                                              )
                                              .tabular,
                                        ),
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

                  // Program Capsule Tag - only when we know the programme.
                  if (programmeLabel != null) ...[
                    const SizedBox(height: AppSpace.md),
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
                              programmeLabel,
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
                        ],
                      ),
                    ),
                  ],

                  // The figures we have. Hidden entirely while neither count
                  // is known, so an empty box never stands in for data.
                  if (metrics.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.md),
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
                          for (var i = 0; i < metrics.length; i++) ...[
                            if (i > 0) const _MetricDivider(),
                            Expanded(child: metrics[i]),
                          ],
                        ],
                      ),
                    ),
                  ],

                  // Profile Completion Mini Bar.
                  //
                  // This was a flat "Profile 85% Completed" with a bar fixed
                  // at 0.85 for everyone. It is counted from the account's own
                  // fields now, and left off when there is no account loaded.
                  if (profileCompletion != null) ...[
                    const SizedBox(height: AppSpace.sm),
                    Row(
                      children: [
                        const Icon(Icons.verified_user_rounded, size: 12, color: Color(0xFF10B981)),
                        const SizedBox(width: AppSpace.xs),
                        Text(
                          'Profile ${(profileCompletion! * 100).round()}% Completed',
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
                              value: profileCompletion!,
                              minHeight: 4,
                              backgroundColor: palette.border,
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                            ),
                          ),
                        ),
                        if (profileCompletion! < 1) ...[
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
                      ],
                    ),
                  ],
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
