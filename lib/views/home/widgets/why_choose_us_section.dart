import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/app_navigator.dart';
import '../../about/about_us_screen.dart';
import '../../classes/classes_screen.dart';
import '../../test_series/test_series_screen.dart';
import '../../doubts/ask_doubt_screen.dart';
import '../../widgets/app_card.dart';
import '../../widgets/section_header.dart';

/// The four core pillars.
///
/// This builds a **sliver**, not a box: it belongs in the home page's
/// `CustomScrollView`, where the card grid builds its tiles only as they come
/// near the screen.
class WhyChooseUsSection extends StatelessWidget {
  const WhyChooseUsSection({super.key});

  /// Fixed copy, so the list is built once at compile time rather than on
  /// every rebuild of the page.
  static const List<_FeatureData> _features = [
    _FeatureData(
      number: '01',
      title: 'Expert Faculty',
      subtitle: 'Learn from IIT, AIIMS alumni & top pedagogues with 10+ years of proven academic success.',
      icon: Icons.school_rounded,
      color: Color(0xFF2563EB),
    ),
    _FeatureData(
      number: '02',
      title: 'Live & Recorded Classes',
      subtitle: 'Interactive live sessions with doubt clearance plus lifetime recorded lecture archives anytime.',
      icon: Icons.videocam_rounded,
      color: Color(0xFF10B981),
    ),
    _FeatureData(
      number: '03',
      title: 'Regular Test Series',
      subtitle: 'Weekly chapter-wise tests, full-length all-India mock exams & AI-backed performance analytics.',
      icon: Icons.quiz_rounded,
      color: Color(0xFFF59E0B),
    ),
    _FeatureData(
      number: '04',
      title: 'Personal Doubt Sessions',
      subtitle: '1-on-1 personalized mentorship, dedicated WhatsApp group support, and daily doubt clearance counters.',
      icon: Icons.support_agent_rounded,
      color: Color(0xFFEF4444),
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
                  eyebrow: 'WHY ROOTS CLASSES',
                  title: 'Everything You Need to Crack Your Exam',
                  subtitle:
                      'We combine top-tier pedagogy, continuous assessment, and personal guidance to ensure guaranteed rank improvement.',
                ),
                SizedBox(height: AppSpace.lg),
              ],
            ),
          ),

          // 4-Column or 2-Column Responsive Grid
          SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 4 : (isTablet ? 2 : 1),
              crossAxisSpacing: AppSpace.md,
              mainAxisSpacing: AppSpace.md,
              // Headroom for a larger system font: the title and the
              // description below both clip rather than overflow the tile.
              mainAxisExtent: isDesktop ? 224 : (isTablet ? 216 : 212),
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _FeatureCard(item: _features[index]),
              childCount: _features.length,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureData {
  final String number;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _FeatureData({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class _FeatureCard extends StatelessWidget {
  final _FeatureData item;

  const _FeatureCard({required this.item});

  void _onCardTap(BuildContext context) {
    switch (item.number) {
      case '01':
        AppNavigator.push(context, const AboutUsScreen());
        break;
      case '02':
        AppNavigator.push(context, const ClassesScreen());
        break;
      case '03':
        AppNavigator.push(context, const TestSeriesScreen());
        break;
      case '04':
        AppNavigator.push(context, const AskDoubtScreen());
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => _onCardTap(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpace.sm),
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.12),
                  borderRadius: AppRadii.smAll,
                ),
                child: Icon(item.icon, color: item.color, size: 22),
              ),
              Text(
                item.number,
                style: context.subtitle.copyWith(
                  fontWeight: FontWeight.w900,
                  color: item.color.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.subtitle,
                ),
              ),
              Icon(Icons.arrow_forward_rounded, size: 16, color: item.color),
            ],
          ),
          const SizedBox(height: AppSpace.xs),
          Flexible(
            child: Text(
              item.subtitle,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.bodyMuted,
            ),
          ),
        ],
      ),
    );
  }
}
