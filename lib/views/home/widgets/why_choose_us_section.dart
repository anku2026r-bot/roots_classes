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
      subtitle: 'IIT & AIIMS alumni mentors with 10+ yrs experience.',
      icon: Icons.school_rounded,
      color: Color(0xFF2563EB),
    ),
    _FeatureData(
      number: '02',
      title: 'Live & Recorded',
      subtitle: 'Interactive live classes & lifetime lecture archives.',
      icon: Icons.videocam_rounded,
      color: Color(0xFF10B981),
    ),
    _FeatureData(
      number: '03',
      title: 'Regular Tests',
      subtitle: 'Weekly chapter tests & All-India mock analytics.',
      icon: Icons.quiz_rounded,
      color: Color(0xFFF59E0B),
    ),
    _FeatureData(
      number: '04',
      title: 'Doubt Support',
      subtitle: '1-on-1 mentorship & daily doubt clearance.',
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
            : (isTablet ? AppSpace.xl : AppSpace.md),
        vertical: AppSpace.md,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          const SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Why Roots',
                ),
                SizedBox(height: AppSpace.sm),
              ],
            ),
          ),

          // 4-Column on Desktop, 2x2 Grid on Tablet & Mobile
          SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 4 : 2,
              crossAxisSpacing: AppSpace.sm,
              mainAxisSpacing: AppSpace.sm,
              mainAxisExtent: isDesktop ? 140 : (isTablet ? 120 : 84),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xs,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.12),
              borderRadius: AppRadii.smAll,
            ),
            child: Icon(item.icon, color: item.color, size: 18),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.label.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.caption.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
