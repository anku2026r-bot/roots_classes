import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../models/educational_video_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bouncing_pressable.dart';
import '../../widgets/section_header.dart';
import 'video_player_modal.dart';

/// The free-videos section.
///
/// This builds a **sliver**, not a box: it belongs in the home page's
/// `CustomScrollView`, where the video cards build only as they come near the
/// screen.
class WatchToLearnSection extends StatelessWidget {
  final List<EducationalVideoModel> videos;
  final bool isLoading;
  final String selectedCategory;
  final Function(String category) onCategoryChanged;

  const WatchToLearnSection({
    super.key,
    required this.videos,
    this.isLoading = false,
    required this.selectedCategory,
    required this.onCategoryChanged,
  });

  static const List<String> categories = [
    'All',
    'Physics',
    'Biology',
    'Chemistry',
    'Mathematics',
    'Aptitude',
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;
    final isTablet = context.isTablet;

    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop
            ? AppSpace.xxl
            : (isTablet ? AppSpace.xl : AppSpace.lg),
        vertical: AppSpace.xl,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'WATCH TO LEARN',
                  title: 'Free Masterclasses & Conceptual Breakdowns',
                  subtitle:
                      'Strengthen foundational principles with high-yield video lectures taught by senior educators.',
                  accent: AppColors.error,
                ),

                const SizedBox(height: AppSpace.lg),

                // Category filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((cat) {
                      final isSelected = selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpace.sm),
                        child: FilterChip(
                          label: Text(cat),
                          selected: isSelected,
                          labelStyle: isSelected
                              ? context.label.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                )
                              : context.label.copyWith(fontWeight: FontWeight.w500),
                          selectedColor: AppColors.error,
                          checkmarkColor: Colors.white,
                          side: BorderSide(
                            color: isSelected ? AppColors.error : context.palette.border,
                          ),
                          onSelected: (_) => onCategoryChanged(cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: AppSpace.lg),
              ],
            ),
          ),

          // Videos Grid
          if (videos.isEmpty)
            SliverToBoxAdapter(
              child: AppCard(
                padding: const EdgeInsets.all(AppSpace.xxl),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      Icon(
                        Icons.video_library_outlined,
                        size: 48,
                        color: context.palette.textSecondary,
                      ),
                      const SizedBox(height: AppSpace.md),
                      // Two different situations, two different messages: a
                      // filter with nothing in it, or no free videos at all.
                      Text(
                        selectedCategory == 'All'
                            ? 'No free videos yet'
                            : 'No videos available for "$selectedCategory"',
                        textAlign: TextAlign.center,
                        style: context.subtitle,
                      ),
                      if (selectedCategory == 'All') ...[
                        const SizedBox(height: AppSpace.sm),
                        Text(
                          'New masterclasses appear here as soon as they are published.',
                          textAlign: TextAlign.center,
                          style: context.bodyMuted,
                        ),
                      ] else ...[
                        const SizedBox(height: AppSpace.md),
                        OutlinedButton(
                          onPressed: () => onCategoryChanged('All'),
                          child: const Text('Show All Videos'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            )
          else
            SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isDesktop ? 3 : (isTablet ? 2 : 1),
                crossAxisSpacing: AppSpace.lg,
                mainAxisSpacing: AppSpace.lg,
                // 150pt thumbnail plus room for a two-line title and the
                // byline underneath at a larger system font size.
                mainAxisExtent: 302,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final video = videos[index];
                  return _VideoCard(
                    video: video,
                    onTap: () {
                      VideoPlayerModal.show(
                        context,
                        video: video,
                        relatedVideos: videos,
                      );
                    },
                  );
                },
                childCount: videos.length,
              ),
            ),
        ],
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final EducationalVideoModel video;
  final VoidCallback onTap;

  const _VideoCard({
    required this.video,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // A video the server described only partly shows only what it said: no
    // "0 views", no empty duration pill, no initial standing in for a
    // faculty name.
    final hasSubject = video.subject.trim().isNotEmpty;
    final hasDuration = video.duration.trim().isNotEmpty;
    final hasTitle = video.title.trim().isNotEmpty;
    final hasInstructor = video.instructorName.trim().isNotEmpty;
    final hasViews = video.views > 0;

    return BouncingPressable(
      onTap: onTap,
      lowerBound: 0.95,
      child: AppCard(
        radius: AppRadii.xl,
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: AppRadii.xlAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Video Thumbnail container (Fixed height ensures 0 layout overflow on any screen)
              SizedBox(
                height: 150,
                width: double.infinity,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _getSubjectGradient(video.subject),
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Subject badge top left
                      if (hasSubject)
                        Positioned(
                          top: AppSpace.md,
                          left: AppSpace.md,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.sm,
                              vertical: AppSpace.xs,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              borderRadius: AppRadii.smAll,
                            ),
                            child: Text(
                              video.subject.toUpperCase(),
                              style: context.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),

                      // Duration pill bottom right
                      if (hasDuration)
                        Positioned(
                          bottom: AppSpace.md,
                          right: AppSpace.md,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.sm,
                              vertical: AppSpace.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.75),
                              borderRadius: AppRadii.smAll,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.access_time_filled_rounded,
                                    size: 12, color: Colors.white),
                                const SizedBox(width: AppSpace.xs),
                                Text(
                                  video.duration,
                                  style: context.caption.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Center Play Button Icon
                      Center(
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                            // The thumbnail behind is dark in both themes, so
                            // the light-mode shadow is the right one here.
                            boxShadow: AppShadows.card(false),
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            color: AppColors.error,
                            size: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Card details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasTitle)
                        Flexible(
                          child: Text(
                            video.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.subtitle,
                          ),
                        ),
                      if (hasInstructor || hasViews) ...[
                        if (hasTitle) const SizedBox(height: AppSpace.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (hasInstructor)
                              Expanded(
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 11,
                                      backgroundColor: AppColors.primary,
                                      child: Text(
                                        video.instructorName.trim()[0],
                                        style: context.caption.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpace.sm),
                                    Expanded(
                                      child: Text(
                                        video.instructorName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.caption,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              const Spacer(),
                            const SizedBox(width: AppSpace.sm),
                            if (hasViews)
                              Text(
                                '${video.views} views',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.caption,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _getSubjectGradient(String subject) {
    if (subject.toLowerCase().contains('physics')) {
      return [const Color(0xFF1E3A8A), const Color(0xFF3B82F6)];
    } else if (subject.toLowerCase().contains('biology')) {
      return [const Color(0xFF065F46), const Color(0xFF10B981)];
    } else if (subject.toLowerCase().contains('chemistry')) {
      return [const Color(0xFF831843), const Color(0xFFEC4899)];
    } else if (subject.toLowerCase().contains('math')) {
      return [const Color(0xFF4C1D95), const Color(0xFF8B5CF6)];
    }
    return [const Color(0xFF0F172A), const Color(0xFF334155)];
  }
}
