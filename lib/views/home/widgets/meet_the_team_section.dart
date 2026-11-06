import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../models/team_member_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bouncing_pressable.dart';
import '../../widgets/section_header.dart';
import '../../../core/utils/app_navigator.dart';
import '../../team/faculty_detail_screen.dart';

/// The faculty section.
///
/// This builds a **sliver**, not a box: it belongs in the home page's
/// `CustomScrollView`, where the cards build only as they come near the
/// screen.
class MeetTheTeamSection extends StatelessWidget {
  final List<TeamMemberModel> teamMembers;
  final bool isLoading;

  const MeetTheTeamSection({
    super.key,
    required this.teamMembers,
    this.isLoading = false,
  });

  void _showTeamMemberDetails(BuildContext context, TeamMemberModel member) {
    AppNavigator.push(context, FacultyDetailScreen(member: member));
  }


  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;
    final isTablet = context.isTablet;

    // A faculty member the server did not name cannot be shown as a person,
    // and an initial-only card ("T") was the invented stand-in. Those rows
    // are dropped rather than rendered.
    final members =
        teamMembers.where((m) => m.name.trim().isNotEmpty).toList();

    if (members.isEmpty && !isLoading) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop
            ? AppSpace.xxl
            : (isTablet ? AppSpace.xl : AppSpace.lg),
        vertical: AppSpace.xl,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          const SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  eyebrow: 'MEET THE TEAM',
                  title: 'Star Faculty & Master Mentors',
                  subtitle:
                      'Learn from IITians, medical specialists, and celebrated pedagogues with 10+ years of proven success.',
                  accent: AppColors.accent,
                ),
                SizedBox(height: AppSpace.lg),
              ],
            ),
          ),

          // Layout: On Desktop/Tablet, responsive Grid; on Mobile, smooth horizontal cards with swipe
          if (isDesktop || isTablet)
            SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isDesktop ? 3 : 2,
                crossAxisSpacing: AppSpace.lg,
                mainAxisSpacing: AppSpace.lg,
                // Headroom for a larger system font; every line inside the
                // card clips rather than overflowing the tile.
                mainAxisExtent: 324,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final member = members[index];
                  return _TeamMemberCard(
                    member: member,
                    onTap: () => _showTeamMemberDetails(context, member),
                  );
                },
                childCount: members.length,
              ),
            )
          else
            SliverToBoxAdapter(
              child: SizedBox(
                height: 334,
                // A horizontal ListView.separated is already lazy: only the
                // cards within a swipe of the screen are built.
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: members.length,
                  separatorBuilder: (_, _) => const SizedBox(width: AppSpace.md),
                  itemBuilder: (context, index) {
                    final member = members[index];
                    return SizedBox(
                      width: 265,
                      child: _TeamMemberCard(
                        member: member,
                        onTap: () => _showTeamMemberDetails(context, member),
                      ),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TeamMemberCard extends StatelessWidget {
  final TeamMemberModel member;
  final VoidCallback onTap;

  const _TeamMemberCard({
    required this.member,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Every line is a claim about a real teacher. A field the server left
    // empty is left off the card - no dash, no "0", no stand-in.
    final hasSubject = member.subject.trim().isNotEmpty;
    final hasExperience = member.experience.trim().isNotEmpty;
    final hasDesignation = member.designation.trim().isNotEmpty;
    final hasBio = member.bio.trim().isNotEmpty;
    final hasQualification = member.qualification.trim().isNotEmpty;
    // `rating` and `studentsMentored` are not printed on this card at all, so
    // a 0 cannot leak onto it. The faculty detail screen is where they show.

    return BouncingPressable(
      onTap: onTap,
      lowerBound: 0.94,
      child: AppCard(
        radius: AppRadii.xl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar and Subject badge row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpace.xs),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent, width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      member.name.trim()[0],
                      style: context.title.copyWith(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hand-rolled rather than AppBadge: the subject comes
                      // from the API, so it has to clip to one line.
                      if (hasSubject)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: AppSpace.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.12),
                            borderRadius: AppRadii.smAll,
                          ),
                          child: Text(
                            member.subject.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.caption.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      if (hasSubject && hasExperience)
                        const SizedBox(height: AppSpace.xs),
                      if (hasExperience)
                        Row(
                          children: [
                            const Icon(Icons.verified_rounded, color: AppColors.info, size: 14),
                            const SizedBox(width: AppSpace.xs),
                            Expanded(
                              child: Text(
                                member.experience,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.caption,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpace.md),

            // Member Name
            Text(
              member.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.subtitle,
            ),

            if (hasDesignation) ...[
              const SizedBox(height: AppSpace.xs),

              // Designation
              Text(
                member.designation,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.label.copyWith(color: context.colors.primary),
              ),
            ],

            const SizedBox(height: AppSpace.sm),

            // Bio snippet. The Expanded stays either way, so a member with no
            // bio keeps the card's shape instead of pulling the footer up.
            Expanded(
              child: hasBio
                  ? Text(
                      member.bio,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.bodyMuted,
                    )
                  : const SizedBox.shrink(),
            ),

            const SizedBox(height: AppSpace.sm),

            // View Profile action link
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (hasQualification)
                  Expanded(
                    child: Text(
                      member.qualification,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.caption,
                    ),
                  )
                else
                  const Spacer(),
                const SizedBox(width: AppSpace.sm),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View Bio',
                      style: context.caption.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.colors.primary,
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 11,
                      color: context.colors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
