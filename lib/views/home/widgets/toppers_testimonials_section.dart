import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../widgets/app_card.dart';
import '../../widgets/section_header.dart';

/// One student success story, as the server would describe it.
///
/// Every field is text the backend supplies. Nothing here has a default that
/// reads like a real figure: a story the server did not describe simply has
/// empty strings, and the card below hides those lines.
///
/// This lived as a hardcoded list of four named students with All India Ranks,
/// exam scores and first-person quotes, all dated 2025. None of it came from
/// anywhere - they were advertising claims about real exam results, invented.
/// They are gone.
///
/// TODO(backend): there is no route that serves toppers yet. When one exists,
/// this type belongs in lib/models/ with a `fromJson`, and the home controller
/// fetches it like the other sections. Until then the home page passes an
/// empty list and the section does not render.
class TopperModel {
  /// The student's name. Empty means the server did not name them.
  final String name;

  /// The result as the server states it, e.g. a rank or a percentage.
  final String rank;

  /// The exam the result belongs to.
  final String exam;

  /// The student's own words.
  final String quote;

  const TopperModel({
    this.name = '',
    this.rank = '',
    this.exam = '',
    this.quote = '',
  });

  /// There is something worth putting on a card: at least a name or a quote.
  bool get hasContent => name.trim().isNotEmpty || quote.trim().isNotEmpty;
}

/// Student success stories.
///
/// This builds a **sliver**, not a box: it belongs in the home page's
/// `CustomScrollView`, where the cards build only as they come near the
/// screen.
///
/// With no stories the whole section is left out - header included. An empty
/// "success stories" panel says nothing a student needs, and the home page
/// shows its own empty state when there is no content at all.
class ToppersTestimonialsSection extends StatelessWidget {
  /// The stories to show. Empty renders nothing.
  final List<TopperModel> toppers;

  const ToppersTestimonialsSection({
    super.key,
    this.toppers = const [],
  });

  /// Card accents, cycled by position. This is styling, not data - it says
  /// nothing about the student.
  static const List<Color> _accents = [
    AppColors.primary,
    Color(0xFF10B981),
    Color(0xFF8B5CF6),
    Color(0xFFF59E0B),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;
    final isTablet = context.isTablet;

    // A story with neither a name nor a quote is not a story.
    final stories = toppers.where((t) => t.hasContent).toList();

    if (stories.isEmpty) {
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
                (context, index) => _TopperCard(
                  data: stories[index],
                  accent: _accents[index % _accents.length],
                ),
                childCount: stories.length,
              ),
            )
          else
            SliverToBoxAdapter(
              child: SizedBox(
                height: 274,
                // A horizontal ListView.separated is already lazy: only the
                // cards within a swipe of the screen are built.
                child: _TopperRail(stories: stories),
              ),
            ),
        ],
      ),
    );
  }
}

/// The phone layout: swipeable cards.
class _TopperRail extends StatelessWidget {
  final List<TopperModel> stories;

  const _TopperRail({required this.stories});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: stories.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpace.md),
      itemBuilder: (context, index) {
        return SizedBox(
          width: 290,
          child: _TopperCard(
            data: stories[index],
            accent: ToppersTestimonialsSection
                ._accents[index % ToppersTestimonialsSection._accents.length],
          ),
        );
      },
    );
  }
}

class _TopperCard extends StatelessWidget {
  final TopperModel data;
  final Color accent;

  const _TopperCard({required this.data, required this.accent});

  @override
  Widget build(BuildContext context) {
    final hasName = data.name.trim().isNotEmpty;
    final hasExam = data.exam.trim().isNotEmpty;
    final hasRank = data.rank.trim().isNotEmpty;
    final hasQuote = data.quote.trim().isNotEmpty;

    return AppCard(
      radius: AppRadii.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Avatar, Name, Rank Badge. Each part only appears when the
          // server actually said it - no initial for a student with no name,
          // no empty badge where a rank would be.
          Row(
            children: [
              if (hasName) ...[
                CircleAvatar(
                  radius: 20,
                  backgroundColor: accent.withValues(alpha: 0.15),
                  child: Text(
                    data.name.trim()[0],
                    style: context.subtitle.copyWith(color: accent),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
              ],
              if (hasName || hasExam)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasName)
                        Text(
                          data.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.subtitle,
                        ),
                      if (hasExam)
                        Text(
                          data.exam,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.caption,
                        ),
                    ],
                  ),
                )
              else
                const Spacer(),
              if (hasRank)
                AppBadge(
                  label: data.rank,
                  color: accent,
                  solid: true,
                ),
            ],
          ),

          if (hasQuote) ...[
            const SizedBox(height: AppSpace.md),

            // Quote. The five gold stars that used to sit here were a rating
            // nobody gave: there is no rating in this data.
            Expanded(
              child: Text(
                '“${data.quote}”',
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: context.bodyMuted.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
