import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_tokens.dart';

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
    final isDark = context.isDark;

    final hasEmail = userEmail != null && userEmail!.isNotEmpty;
    final hasStudentId = studentId != null && studentId!.isNotEmpty;
    final hasCourse = userCourse != null && userCourse!.isNotEmpty;
    final hasClass = userClass != null && userClass!.isNotEmpty;

    final programmeLabel = hasCourse && hasClass
        ? '${userCourse!} • ${userClass!}'
        : hasCourse
            ? userCourse!
            : hasClass
                ? userClass!
                : null;

    final shortId = hasStudentId && studentId!.length > 8
        ? '••${studentId!.substring(studentId!.length - 6)}'
        : studentId;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF0F1D36), Color(0xFF132748)]
              : const [Color(0xFFFFFFFF), Color(0xFFF4F8FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadii.mdAll,
        border: Border.all(
          color: isDark
              ? const Color(0xFF2563EB).withValues(alpha: 0.28)
              : palette.border,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Avatar + Name/Email + Edit icon
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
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
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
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
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            size: 15,
                            color: Color(0xFF38BDF8),
                          ),
                        ],
                      ],
                    ),
                    if (hasEmail) ...[
                      const SizedBox(height: 1),
                      Text(
                        userEmail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              InkWell(
                onTap: onEditProfile,
                borderRadius: AppRadii.smAll,
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: context.colors.primary.withValues(alpha: 0.12),
                    borderRadius: AppRadii.smAll,
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: context.colors.primary,
                  ),
                ),
              ),
            ],
          ),

          // Compact Meta Chips: Programme & Copyable Short ID
          if (programmeLabel != null || hasStudentId) ...[
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (programmeLabel != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.primary.withValues(alpha: 0.12),
                      borderRadius: AppRadii.pillAll,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.school_rounded,
                          size: 12,
                          color: context.colors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          programmeLabel,
                          style: context.caption.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isDark
                                ? const Color(0xFF93C5FD)
                                : const Color(0xFF1E40AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (hasStudentId)
                  InkWell(
                    onTap: () => _copyStudentId(context),
                    borderRadius: AppRadii.pillAll,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : const Color(0xFFE2E8F0).withValues(alpha: 0.6),
                        borderRadius: AppRadii.pillAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ID $shortId',
                            style: context.caption.copyWith(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: palette.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.copy_rounded,
                            size: 11,
                            color: palette.textSecondary,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],

          // Bottom Inline Stats & Completion Strip
          if (enrolledCount != null ||
              testsCount != null ||
              (profileCompletion != null && profileCompletion! < 1)) ...[
            const SizedBox(height: AppSpace.sm),
            Divider(height: 1, color: palette.border),
            const SizedBox(height: AppSpace.sm),
            Row(
              children: [
                if (enrolledCount != null) ...[
                  Text(
                    '$enrolledCount',
                    style: context.label.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.colors.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Batches',
                    style: context.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
                if (enrolledCount != null && testsCount != null) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '•',
                      style: context.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                ],
                if (testsCount != null) ...[
                  Text(
                    '$testsCount',
                    style: context.label.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF8B5CF6),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Tests',
                    style: context.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
                const Spacer(),
                if (profileCompletion != null && profileCompletion! < 1)
                  InkWell(
                    onTap: onEditProfile,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 42,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: profileCompletion!,
                              minHeight: 4,
                              backgroundColor: palette.border,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF10B981),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${(profileCompletion! * 100).round()}%',
                          style: context.caption.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
