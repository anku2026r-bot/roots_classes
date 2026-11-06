import 'dart:async';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../models/home_banner_model.dart';
import '../../widgets/app_card.dart';
import '../../widgets/stat_tile.dart';

/// The slide headline, one step up the type scale per screen size. The slides
/// sit inside a FittedBox, so this is the size before it is scaled to fit.
TextStyle _heroHeadline(BuildContext context) => context.isDesktop
    ? context.display
    : (context.isTablet ? context.headline : context.title);

/// A hero pill or inline figure: reading size on a phone, a step up on a
/// desktop.
TextStyle _heroPill(BuildContext context) =>
    context.isDesktop ? context.subtitle : context.body;

/// The side margin a hero slide and the stats bar share.
double _heroGutter(BuildContext context) => context.isDesktop
    ? AppSpace.xxl
    : (context.isTablet ? AppSpace.xl : AppSpace.lg);

/// One headline figure for the bar under the carousel: a value and what it
/// counts, exactly as the server states them.
///
/// Nothing here has a default. A figure the server did not send is simply not
/// in the list, and the bar does not draw a slot for it.
class HeroStat {
  /// The figure itself, already formatted, e.g. "1,240".
  final String value;

  /// What the figure counts, e.g. "STUDENTS ENROLLED".
  final String label;

  /// Icon tint only - see [StatTile]. Styling, not data.
  final Color? tone;

  const HeroStat({
    required this.value,
    required this.label,
    this.tone,
  });

  @override
  bool operator ==(Object other) =>
      other is HeroStat &&
      other.value == value &&
      other.label == label &&
      other.tone == tone;

  @override
  int get hashCode => Object.hash(value, label, tone);
}

class HeroBannerSection extends StatefulWidget {
  final List<HomeBannerModel> banners;

  /// The figures for the bar under the carousel. Empty means the bar is not
  /// drawn at all.
  ///
  /// This bar used to be four fixed claims - "10,000+ STUDENTS ENROLLED",
  /// "98% SELECTION RATE", "50+ EXPERT FACULTY", "10+ YEARS OF EXCELLENCE" -
  /// written into the widget. No one sourced any of them, so they are gone.
  ///
  /// TODO(backend): no route serves institutional figures yet. When one does,
  /// the home controller fetches it and passes the figures in here.
  final List<HeroStat> stats;

  final VoidCallback? onPrimaryCta;
  final VoidCallback? onSecondaryCta;

  const HeroBannerSection({
    super.key,
    required this.banners,
    this.stats = const [],
    this.onPrimaryCta,
    this.onSecondaryCta,
  });

  @override
  State<HeroBannerSection> createState() => _HeroBannerSectionState();
}

class _HeroBannerSectionState extends State<HeroBannerSection> {
  late final PageController _pageController;
  int _currentIndex = 0;
  Timer? _autoTimer;

  /// The stats bar, held as one widget instance.
  ///
  /// The carousel calls `setState` every 6 seconds. Flutter skips rebuilding a
  /// child whose widget instance has not changed, so keeping this instance
  /// until the figures themselves change costs the bar nothing on a slide -
  /// what the old `const _StatsBar()` achieved before it took data.
  Widget? _statsBar;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _statsBar = _buildStatsBar();
    _startAutoPlay();
  }

  @override
  void didUpdateWidget(HeroBannerSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(oldWidget.stats, widget.stats)) {
      _statsBar = _buildStatsBar();
    }
    // Autoplay is started in initState, when the banner list is still empty -
    // and _startAutoPlay gives up on a list of one or none. So the carousel
    // never auto-advanced once the real banners arrived. Restart it whenever
    // the number of banners changes.
    if (oldWidget.banners.length != widget.banners.length) {
      _currentIndex = 0;
      _startAutoPlay();
    }
  }

  /// Null when there is nothing to show, so the caller leaves the bar out
  /// rather than drawing an empty card.
  Widget? _buildStatsBar() {
    if (widget.stats.isEmpty) return null;
    return _StatsBar(stats: widget.stats);
  }

  void _startAutoPlay() {
    _autoTimer?.cancel();
    if (widget.banners.length <= 1) return;
    _autoTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (!mounted) return;
      final nextIndex = (_currentIndex + 1) % widget.banners.length;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = context.isDesktop;
    final isTablet = context.isTablet;

    // Nothing from the server means nothing on screen. The home page shows
    // its own empty state in that case.
    if (widget.banners.isEmpty && _statsBar == null) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        // Main Hero Banner Carousel
        if (widget.banners.isNotEmpty) Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(
            horizontal: _heroGutter(context),
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadii.xlAll,
            boxShadow: AppShadows.raised(context.isDark),
          ),
          child: ClipRRect(
            borderRadius: AppRadii.xlAll,
            child: Stack(
              children: [
                // Carousel View
                SizedBox(
                  // Trimmed from 380. The slide content is centred inside a
                  // FittedBox and comes out around 250pt tall, so the old
                  // height left a large empty band above the page dots.
                  height: isDesktop ? 340 : (isTablet ? 320 : 318),
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: widget.banners.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final item = widget.banners[index];
                      if (item.bannerType == 'roots_flagship') {
                        return _SlideRootsFlagship(
                          banner: item,
                          isDesktop: isDesktop,
                          isTablet: isTablet,
                          onPrimaryCta: widget.onPrimaryCta,
                        );
                      } else if (item.bannerType == 'smart_and_strong') {
                        return _SlideSmartAndStrong(
                          banner: item,
                          isDesktop: isDesktop,
                          isTablet: isTablet,
                          onPrimaryCta: widget.onPrimaryCta,
                        );
                      } else {
                        // Default: Slide 1 - 100 Dino me Board ki Taiyari
                        return _Slide100DaysBooster(
                          banner: item,
                          isDesktop: isDesktop,
                          isTablet: isTablet,
                          onPrimaryCta: widget.onPrimaryCta,
                        );
                      }
                    },
                  ),
                ),

                // Indicators and Desktop Arrows
                Positioned(
                  bottom: AppSpace.md,
                  left: AppSpace.lg,
                  right: AppSpace.lg,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Dots
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          widget.banners.length,
                          (i) => AnimatedContainer(
                            duration: AppMotion.normal,
                            margin: const EdgeInsets.only(right: AppSpace.xs),
                            width: _currentIndex == i ? 26 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentIndex == i
                                  ? const Color(0xFF38BDF8)
                                  : Colors.white.withValues(alpha: 0.35),
                              borderRadius: AppRadii.pillAll,
                            ),
                          ),
                        ),
                      ),

                      // Desktop Prev/Next Arrows
                      if (isDesktop && widget.banners.length > 1)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ArrowBtn(
                              icon: Icons.chevron_left_rounded,
                              onPressed: () {
                                _pageController.previousPage(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );
                              },
                            ),
                            const SizedBox(width: AppSpace.sm),
                            _ArrowBtn(
                              icon: Icons.chevron_right_rounded,
                              onPressed: () {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 400),
                                  curve: Curves.easeInOut,
                                );
                              },
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // 3. Statistics bar. Only here when the server sent figures; the same
        // widget instance across carousel slides, so a slide does not rebuild
        // it.
        ?_statsBar,
      ],
    );
  }
}

/// The headline figures under the carousel, however many came back.
class _StatsBar extends StatelessWidget {
  final List<HeroStat> stats;

  const _StatsBar({required this.stats});

  @override
  Widget build(BuildContext context) {
    final cells = <Widget>[];
    for (var i = 0; i < stats.length; i++) {
      if (i > 0) cells.add(const _StatDivider());
      final stat = stats[i];
      cells.add(
        Expanded(
          child: StatTile(
            value: stat.value,
            label: stat.label,
            tone: stat.tone,
          ),
        ),
      );
    }

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: _heroGutter(context),
        vertical: AppSpace.md,
      ),
      child: AppCard(
        radius: AppRadii.xl,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.lg,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: cells,
        ),
      ),
    );
  }
}

/// Slide 1: 100 दिनों में करें Board की तैयारी (Percentage Booster Course)
class _Slide100DaysBooster extends StatelessWidget {
  final HomeBannerModel banner;
  final bool isDesktop;
  final bool isTablet;
  final VoidCallback? onPrimaryCta;

  const _Slide100DaysBooster({
    required this.banner,
    required this.isDesktop,
    required this.isTablet,
    this.onPrimaryCta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF071126), // Deep midnight navy
            Color(0xFF0F265C), // Royal navy blue
            Color(0xFF1B3B8B), // Saturated blue
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Background ambient lights & sparkle stars
          Positioned(
            right: 80,
            top: 20,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF59E0B).withValues(alpha: 0.12),
              ),
            ),
          ),

          // Discount Ribbon top right
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.sm,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
                ),
                borderRadius: AppRadii.pillAll,
                boxShadow: AppShadows.glow(const Color(0xFFF59E0B)),
              ),
              child: Text(
                'DISCOUNT UP TO 40% OFF',
                style: context.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),

          // Slide Content
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _heroGutter(context),
              vertical: AppSpace.xl,
            ),
            child: Row(
              children: [
                // Left content
                Expanded(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isDesktop ? 600 : (isTablet ? 450 : 340)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // RC Emblem Header
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                          Container(
                            padding: const EdgeInsets.all(AppSpace.sm),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF1E3A8A),
                            ),
                            child: const Text(
                              'RC',
                              style: TextStyle(
                                color: Color(0xFFF59E0B),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Row(
                            children: List.generate(
                              5,
                              (index) => const Icon(Icons.star_rounded,
                                  color: Color(0xFFF59E0B), size: 14),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpace.md),

                      // Main Hindi Headline: "100 दिनों में करें Board की तैयारी"
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '100 दिनों में करें ',
                              style: _heroHeadline(context).copyWith(
                                color: const Color(0xFFFACC15), // Yellow
                              ),
                            ),
                            TextSpan(
                              text: 'Board ',
                              style: _heroHeadline(context).copyWith(
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                            TextSpan(
                              text: 'की तैयारी',
                              style: _heroHeadline(context).copyWith(
                                color: const Color(0xFFFACC15),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: AppSpace.md),

                      // Percentage Booster Course Pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.md,
                          vertical: AppSpace.sm,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: AppRadii.mdAll,
                          border: Border.all(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.6),
                          ),
                        ),
                        child: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: 'Percentage ',
                                style: _heroPill(context).copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              TextSpan(
                                text: 'Booster ',
                                style: _heroPill(context).copyWith(
                                  color: const Color(0xFFFB923C),
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              TextSpan(
                                text: 'Course',
                                style: _heroPill(context).copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpace.md),

                      // Class: 10th & 12th + ADMISSION OPEN row
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.md,
                              vertical: AppSpace.xs,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F172A),
                              borderRadius: AppRadii.smAll,
                              border: Border.all(color: const Color(0xFFFACC15)),
                            ),
                            child: Text(
                              'Class: 10th & 12th',
                              style: context.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.md,
                              vertical: AppSpace.xs,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDC2626), // Red
                              borderRadius: AppRadii.smAll,
                            ),
                            child: Text(
                              'ADMISSION OPEN',
                              style: context.caption.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: AppSpace.md),

                      // Contact Number 98775-15330 & CTA
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpace.md,
                        runSpacing: AppSpace.sm,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(AppSpace.xs),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF22C55E),
                                ),
                                child: const Icon(Icons.phone_rounded,
                                    color: Colors.white, size: 14),
                              ),
                              const SizedBox(width: AppSpace.sm),
                              Text(
                                '98775-15330',
                                style: _heroPill(context)
                                    .copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5,
                                    )
                                    .tabular,
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF1E3A8A),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.lg,
                                vertical: AppSpace.md,
                              ),
                              minimumSize: const Size(0, 40),
                            ),
                            icon: const Icon(Icons.touch_app_rounded, size: 16),
                            label: const Text('Enroll Now'),
                            onPressed: onPrimaryCta,
                          ),
                        ],
                      ),
                    ],
                      ),
                    ),
                  ),
                ),

                // Right side visual avatar / badge
                if (isDesktop || isTablet)
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 170,
                            height: 170,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFF59E0B).withValues(alpha: 0.2),
                              border: Border.all(
                                color: const Color(0xFFF59E0B).withValues(alpha: 0.6),
                                width: 2,
                              ),
                            ),
                          ),
                          Container(
                            width: 140,
                            height: 140,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                              ),
                            ),
                            child: const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.person_pin_rounded,
                                      size: 54, color: Colors.white),
                                  SizedBox(height: 4),
                                  Text(
                                    'Faculty Guided',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide 2: Master the Roots, Rule the Results. (Roots Classes Flagship)
class _SlideRootsFlagship extends StatelessWidget {
  final HomeBannerModel banner;
  final bool isDesktop;
  final bool isTablet;
  final VoidCallback? onPrimaryCta;

  const _SlideRootsFlagship({
    required this.banner,
    required this.isDesktop,
    required this.isTablet,
    this.onPrimaryCta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE2E8F0), // Clean slate light
            Color(0xFFF8FAFC), // White
            Color(0xFFEFF6FF), // Soft blue tint
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _heroGutter(context),
          vertical: AppSpace.lg,
        ),
        child: Row(
          children: [
            // Left Streams (Class 9-12, Foundation, NEET, JEE)
            if (isDesktop || isTablet)
              const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StreamBadge(icon: Icons.school_rounded, label: 'Class 9-12'),
                  SizedBox(height: AppSpace.sm),
                  _StreamBadge(icon: Icons.menu_book_rounded, label: 'Foundation'),
                  SizedBox(height: AppSpace.sm),
                  _StreamBadge(icon: Icons.local_hospital_rounded, label: 'NEET'),
                  SizedBox(height: AppSpace.sm),
                  _StreamBadge(icon: Icons.architecture_rounded, label: 'JEE'),
                ],
              ),

            if (isDesktop || isTablet) const SizedBox(width: AppSpace.xl),

            // Center: RC Roots Classes Logo + Motto
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isDesktop ? 600 : (isTablet ? 450 : 340)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  // RC Emblem
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.md,
                          vertical: AppSpace.xs,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E3A8A),
                          borderRadius: AppRadii.smAll,
                        ),
                        child: const Text(
                          'RC',
                          style: TextStyle(
                            color: Color(0xFFF59E0B),
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Text(
                        'Roots Classes',
                        style: _heroHeadline(context).copyWith(
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpace.md),

                  // Tagline Pill: "Master the Roots, Rule the Results."
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.lg,
                      vertical: AppSpace.sm,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A8A),
                      borderRadius: AppRadii.pillAll,
                    ),
                    child: Text(
                      '“Master the Roots, Rule the Results.”',
                      textAlign: TextAlign.center,
                      style: (context.isDesktop ? context.body : context.caption)
                          .copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpace.md),

                  // Subject Pill: 🎯 Physics | Chemistry | Maths
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.md,
                      vertical: AppSpace.sm,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: AppRadii.lgAll,
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                      // Always on a light slide, so the light-mode shadow is
                      // the right one here.
                      boxShadow: AppShadows.card(false),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('🎯', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: AppSpace.sm),
                        Text(
                          'Physics  |  Chemistry  |  Maths',
                          style: (context.isDesktop
                                  ? context.label
                                  : context.caption)
                              .copyWith(
                            color: const Color(0xFF1E3A8A),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpace.md),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.xl,
                        vertical: AppSpace.md,
                      ),
                      minimumSize: const Size(0, 40),
                    ),
                    onPressed: onPrimaryCta,
                    child: const Text('Explore Courses'),
                  ),
                ],
              ),
            ),
          ),
        ),

            if (isDesktop || isTablet) const SizedBox(width: AppSpace.xl),

            // Right Subjects
            if (isDesktop || isTablet)
              const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _SubjectBadge(icon: Icons.science_rounded, label: 'Physics'),
                  SizedBox(height: AppSpace.sm),
                  _SubjectBadge(icon: Icons.biotech_rounded, label: 'Chemistry'),
                  SizedBox(height: AppSpace.sm),
                  _SubjectBadge(icon: Icons.calculate_rounded, label: 'Maths'),
                  SizedBox(height: AppSpace.sm),
                  _SubjectBadge(icon: Icons.eco_rounded, label: 'Biology'),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Slide 3: Board की तैयारी अब होगी Smart और Strong!
class _SlideSmartAndStrong extends StatelessWidget {
  final HomeBannerModel banner;
  final bool isDesktop;
  final bool isTablet;
  final VoidCallback? onPrimaryCta;

  const _SlideSmartAndStrong({
    required this.banner,
    required this.isDesktop,
    required this.isTablet,
    this.onPrimaryCta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF0F172A),
            Color(0xFF1E293B),
            Color(0xFF0F172A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Yellow ambient glow
          Positioned(
            left: 20,
            bottom: 20,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFACC15).withValues(alpha: 0.08),
              ),
            ),
          ),

          // For Serious Students Only! Badge
          Positioned(
            top: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.xs,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: AppRadii.smAll,
                border: Border.all(color: const Color(0xFFF59E0B), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.school_rounded, color: Color(0xFF0F172A), size: 14),
                  const SizedBox(width: AppSpace.sm),
                  Text(
                    'For Serious Students Only!',
                    style: context.caption.copyWith(
                      color: const Color(0xFF0F172A),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: _heroGutter(context),
              vertical: AppSpace.xl,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isDesktop ? 600 : (isTablet ? 450 : 340)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                // Headline: Board की तैयारी अब होगी Smart और Strong!
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: 'Board ',
                        style: _heroHeadline(context).copyWith(
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFACC15),
                        ),
                      ),
                      TextSpan(
                        text: 'की तैयारी\nअब होगी ',
                        style: _heroHeadline(context).copyWith(
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'Smart ',
                        style: _heroHeadline(context).copyWith(
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFACC15),
                        ),
                      ),
                      TextSpan(
                        text: 'और ',
                        style: _heroHeadline(context).copyWith(
                          color: Colors.white,
                        ),
                      ),
                      TextSpan(
                        text: 'Strong!',
                        style: _heroHeadline(context).copyWith(
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFFFACC15),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpace.md),

                // Percentage Booster Course
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.sm,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: AppRadii.smAll,
                    border: Border.all(color: Colors.white24),
                  ),
                  child: RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Percentage ',
                          style: context.label.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text: 'Booster ',
                          style: context.label.copyWith(
                            color: const Color(0xFFFB923C),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        TextSpan(
                          text: 'Course',
                          style: context.label.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpace.lg),

                // 4 Pillars Row from website: NCERT Line By Line, Concept Clearing, Practice & PYQs, Score Higher
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: const [
                      _PillarBadge(icon: Icons.menu_book_rounded, label: 'NCERT\nLine By Line'),
                      SizedBox(width: AppSpace.sm),
                      _PillarBadge(icon: Icons.track_changes_rounded, label: 'Concept\nClearing'),
                      SizedBox(width: AppSpace.sm),
                      _PillarBadge(icon: Icons.edit_note_rounded, label: 'Practice\n& PYQs'),
                      SizedBox(width: AppSpace.sm),
                      _PillarBadge(icon: Icons.trending_up_rounded, label: 'Score\nHigher'),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpace.md),

                // Helpline & CTA
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.md,
                  runSpacing: AppSpace.sm,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFACC15),
                        foregroundColor: const Color(0xFF0F172A),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.lg,
                          vertical: AppSpace.md,
                        ),
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: onPrimaryCta,
                      child: const Text('Start Learning Free'),
                    ),
                    Text(
                      'Helpline: 98775-15330',
                      style: context.label.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  ),
);
  }
}

class _PillarBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PillarBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: AppRadii.smAll,
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFFFACC15), size: 16),
          const SizedBox(width: AppSpace.sm),
          Text(
            label,
            style: context.caption.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreamBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StreamBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadii.pillAll,
        // Always on a light slide, so the light-mode shadow is the right one.
        boxShadow: AppShadows.card(false),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF1E3A8A)),
          const SizedBox(width: AppSpace.sm),
          Text(
            label,
            style: context.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SubjectBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppRadii.pillAll,
        // Always on a light slide, so the light-mode shadow is the right one.
        boxShadow: AppShadows.card(false),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Container(
            padding: const EdgeInsets.all(AppSpace.xxs),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF97316),
            ),
            child: Icon(icon, size: 10, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      width: 1,
      color: context.palette.border,
    );
  }
}

class _ArrowBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _ArrowBtn({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 18),
        onPressed: onPressed,
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
