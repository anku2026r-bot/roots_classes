import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../widgets/app_card.dart';
import '../../widgets/section_header.dart';

/// Student success stories.
///
/// This builds a **sliver**, not a box: it belongs in the home page's
/// `CustomScrollView`, where the cards build only as they come near the
/// screen.
class ToppersTestimonialsSection extends StatelessWidget {
  const ToppersTestimonialsSection({super.key});

  /// Fixed copy, so the list is built once at compile time rather than on
  /// every rebuild of the page.
  static const List<_TopperData> _toppers = [
    _TopperData(
      name: 'Rohan Gupta',
      rank: 'AIR 15',
      exam: 'JEE Advanced',
      quote:
          'Roots Classes transformed my preparation. The test series simulated actual exam conditions, and Akash Sir\'s physics derivations were absolute game changers.',
      year: '2025',
      badgeColor: AppColors.primary,
    ),
    _TopperData(
      name: 'Priya Sharma',
      rank: 'AIR 112',
      exam: 'NEET UG',
      quote:
          'The NCERT line-by-line breakdown and personalized doubt support made all the difference. I scored 685/720 thanks to continuous mentorship!',
      year: '2025',
      badgeColor: Color(0xFF10B981),
    ),
    _TopperData(
      name: 'Sneha Gupta',
      rank: 'AIR 256',
      exam: 'IIT JEE',
      quote:
          'The faculty dedication at Roots Classes is unmatched. 1-on-1 mentorship sessions and weekly chapter tests eliminated every single weak spot.',
      year: '2025',
      badgeColor: Color(0xFF8B5CF6),
    ),
    _TopperData(
      name: 'Vikram Singh',
      rank: '99.8%',
      exam: 'CBSE 12th Board',
      quote:
          'Roots Classes 100-Day Percentage Booster course made board exams feel effortless. Their step-wise answer presentation strategy helped me score 99.8%!',
      year: '2025',
      badgeColor: Color(0xFFF59E0B),
    ),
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
          const SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  eyebrow: 'SUCCESS STORIES',
                  title: 'Real Results from Real Students',
                  subtitle:
                      'Hear how Roots Classes helped our students crack top IITs, AIIMS, and score 99%+ in CBSE board exams.',
                  accent: Color(0xFFF59E0B),
                ),
                SizedBox(height: AppSpace.lg),
              ],
            ),
          ),

          // Cards list
          if (isDesktop || isTablet)
            SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isDesktop ? 4 : 2,
                crossAxisSpacing: AppSpace.md,
                mainAxisSpacing: AppSpace.md,
                // Headroom for a larger system font; the quote inside clips
                // at four lines rather than overflowing.
                mainAxisExtent: 288,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _TopperCard(data: _toppers[index]),
                childCount: _toppers.length,
              ),
            )
          else
            const SliverToBoxAdapter(
              child: SizedBox(
                height: 274,
                // A horizontal ListView.separated is already lazy: only the
                // cards within a swipe of the screen are built.
                child: _TopperRail(),
              ),
            ),
        ],
      ),
    );
  }
}

/// The phone layout: swipeable cards.
class _TopperRail extends StatelessWidget {
  const _TopperRail();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: ToppersTestimonialsSection._toppers.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpace.md),
      itemBuilder: (context, index) {
        return SizedBox(
          width: 290,
          child: _TopperCard(data: ToppersTestimonialsSection._toppers[index]),
        );
      },
    );
  }
}

class _TopperData {
  final String name;
  final String rank;
  final String exam;
  final String quote;
  final String year;
  final Color badgeColor;

  const _TopperData({
    required this.name,
    required this.rank,
    required this.exam,
    required this.quote,
    required this.year,
    required this.badgeColor,
  });
}

class _TopperCard extends StatelessWidget {
  final _TopperData data;

  const _TopperCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: AppRadii.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Avatar, Name, Rank Badge
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: data.badgeColor.withValues(alpha: 0.15),
                child: Text(
                  data.name[0],
                  style: context.subtitle.copyWith(color: data.badgeColor),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.subtitle,
                    ),
                    Text(
                      data.exam,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.caption,
                    ),
                  ],
                ),
              ),
              AppBadge(
                label: data.rank,
                color: data.badgeColor,
                solid: true,
              ),
            ],
          ),

          const SizedBox(height: AppSpace.md),

          // Rating Stars
          Row(
            children: List.generate(
              5,
              (index) => const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 15),
            ),
          ),

          const SizedBox(height: AppSpace.sm),

          // Quote
          Expanded(
            child: Text(
              '“${data.quote}”',
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: context.bodyMuted.copyWith(fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }
}
