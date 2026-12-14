import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_tokens.dart';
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

    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: palette.border,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Student Profile Header Row (Compact & Flat)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Clean Avatar (No Glow Shadow)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF0078FF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        userName.isNotEmpty ? userName[0].toUpperCase() : 'S',
                        style: context.subtitle.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: InkWell(
                      onTap: onEditProfile,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0078FF),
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

              // Name, Email & Student ID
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
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: AppSpace.xs),
                          const Icon(
                            Icons.verified_rounded,
                            size: 16,
                            color: Color(0xFF0078FF),
                          ),
                        ],
                      ],
                    ),
                    if (hasEmail) ...[
                      const SizedBox(height: 2),
                      Text(
                        userEmail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                    if (hasStudentId) ...[
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => _copyStudentId(context),
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: context.isDark
                                ? Colors.white.withValues(alpha: 0.06)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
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
                                color: Color(0xFF0078FF),
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Student ID: ${studentId!}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.caption.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(Tap)',
                                style: context.caption.copyWith(
                                  fontSize: 9,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Edit Button (Clean & Compact)
              InkWell(
                onTap: onEditProfile,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0078FF).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF0078FF).withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.edit_outlined,
                        size: 12,
                        color: Color(0xFF0078FF),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Edit',
                        style: context.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0078FF),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // 2. Program Capsule (if present)
          if (programmeLabel != null) ...[
            const SizedBox(height: AppSpace.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.sm,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: palette.primarySoft,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: context.colors.primary.withValues(alpha: 0.2),
                  width: 0.8,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.school_rounded, size: 13, color: Color(0xFF0078FF)),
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

          // 3. Compact Metrics Row
          if (metrics.isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpace.xs,
                horizontal: AppSpace.sm,
              ),
              decoration: BoxDecoration(
                color: context.isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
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

          // 4. Clean Profile Completion Progress
          if (profileCompletion != null) ...[
            const SizedBox(height: AppSpace.sm),
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 13,
                  color: Color(0xFF10B981),
                ),
                const SizedBox(width: 5),
                Text(
                  'Profile ${(profileCompletion! * 100).round()}% Completed',
                  style: context.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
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
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0078FF),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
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
