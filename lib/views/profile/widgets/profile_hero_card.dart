import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../widgets/app_card.dart';
import '../../widgets/network_photo.dart';

/// Who is signed in, how much they have done, and what is left to fill in.
///
/// Anything unknown is left out: no zeroes, dashes or stand-ins for a figure
/// that has not loaded.
class ProfileHeroCard extends StatelessWidget {
  final String userName;
  final String? userEmail;
  final String? photoUrl;
  final String? userCourse;
  final String? userClass;

  /// Null until the courses and the tests have loaded.
  final int? enrolledCount;
  final int? testsCount;

  /// How much of the profile is filled in, 0..1.
  final double? profileCompletion;

  final VoidCallback onEditProfile;

  const ProfileHeroCard({
    super.key,
    required this.userName,
    this.userEmail,
    this.photoUrl,
    this.userCourse,
    this.userClass,
    this.enrolledCount,
    this.testsCount,
    this.profileCompletion,
    required this.onEditProfile,
  });

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.primary;
    final badges = [?userClass, ?userCourse];
    final done = profileCompletion;

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      radius: AppRadii.lg,
      child: Column(
        children: [
          Row(
            children: [
              ClipOval(
                child: SizedBox.square(
                  dimension: 46,
                  child: NetworkPhoto(
                    url: photoUrl,
                    placeholder: ColoredBox(
                      color: accent,
                      child: Center(
                        child: Text(
                          userName.isEmpty ? 'S' : userName[0].toUpperCase(),
                          style: context.title.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.subtitle.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (userEmail != null)
                      Text(
                        userEmail!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.caption,
                      ),
                    if (badges.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.xs),
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.xs,
                        children: [for (final b in badges) AppBadge(label: b)],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (enrolledCount != null || testsCount != null) ...[
            const SizedBox(height: AppSpace.md),
            const Divider(),
            const SizedBox(height: AppSpace.sm),
            Row(
              children: [
                if (enrolledCount != null)
                  _Figure(
                    value: enrolledCount!,
                    label: enrolledCount == 1 ? 'Course' : 'Courses',
                  ),
                if (testsCount != null)
                  _Figure(
                    value: testsCount!,
                    label: testsCount == 1 ? 'Test taken' : 'Tests taken',
                  ),
              ],
            ),
          ],
          if (done != null && done < 1) ...[
            const SizedBox(height: AppSpace.md),
            Material(
              color: context.palette.primarySoft,
              borderRadius: AppRadii.mdAll,
              child: InkWell(
                onTap: onEditProfile,
                borderRadius: AppRadii.mdAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: 7,
                  ),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          value: done,
                          strokeWidth: 3,
                          strokeCap: StrokeCap.round,
                          backgroundColor: context.palette.border,
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Text(
                          'Profile ${(done * 100).round()}% complete',
                          style: context.label.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        'Complete',
                        style: context.label.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  final int value;
  final String label;

  const _Figure({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: context.subtitle.copyWith(fontWeight: FontWeight.w700).tabular,
          ),
          Text(label, style: context.caption),
        ],
      ),
    );
  }
}
