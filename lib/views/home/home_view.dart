import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_tokens.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/home_controller.dart';
import '../../models/class_model.dart';
import '../../models/educational_video_model.dart';
import '../../models/home_banner_model.dart';
import '../../models/team_member_model.dart';
import 'widgets/counseling_dialog.dart';
import 'widgets/hero_banner_section.dart';
import 'widgets/meet_the_team_section.dart';
import 'widgets/toppers_testimonials_section.dart';
import 'widgets/watch_to_learn_section.dart';
import 'widgets/why_choose_us_section.dart';
import 'widgets/your_programs_section.dart';
import '../widgets/empty_state.dart';
import '../doubts/ask_doubt_screen.dart';
import '../enrollment/course_enrollment_screen.dart';
import '../../core/utils/app_navigator.dart';

/// The home page.
///
/// The page is a `CustomScrollView`: every section is a sliver, so the card
/// grids build their cards only as they come near the screen instead of
/// building all of them on the first frame.
///
/// Nothing here watches the whole controller. Each section is its own small
/// widget that selects only the values it shows, so tapping a category chip
/// rebuilds that one section and leaves the carousel alone.
class HomeView extends StatefulWidget {
  final VoidCallback? onOpenDrawer;
  final Function(int tabIndex)? onNavigateTab;

  const HomeView({
    super.key,
    this.onOpenDrawer,
    this.onNavigateTab,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final ScrollController _scrollController = ScrollController();

  // Zero-height markers the hero buttons scroll to. They sit in
  // `SliverToBoxAdapter`s, which are always laid out, so the target exists
  // even while the section below it is still unbuilt.
  final GlobalKey _programsKey = GlobalKey();
  final GlobalKey _videosKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeController>().fetchHomeData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToKey(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _openEnrollScreen(BuildContext context, ClassModel classItem) {
    AppNavigator.push(context, CourseEnrollmentScreen(classItem: classItem));
  }

  @override
  Widget build(BuildContext context) {
    // Three narrow values, and only these, decide whether there is a page to
    // draw at all. A fetch that failed and a server with nothing to send are
    // different situations and look different.
    final (isLoading, errorMessage, hasContent) =
        context.select<HomeController, (bool, String?, bool)>(
      (c) => (
        c.isLoading,
        c.errorMessage,
        c.banners.isNotEmpty ||
            c.programs.isNotEmpty ||
            c.teamMembers.isNotEmpty ||
            c.videos.isNotEmpty,
      ),
    );

    return RefreshIndicator(
      color: context.colors.primary,
      onRefresh: () async {
        await Future.wait([
          context.read<HomeController>().refreshHomeData(),
          Future.delayed(const Duration(milliseconds: 350)),
        ]);
      },
      child: SafeArea(
        top: false,
        bottom: false,
        child: (!isLoading && !hasContent)
            ? _buildBlankPageState(context, errorMessage)
            : _buildPage(context),
      ),
    );
  }

  /// What the page shows when no section has anything in it.
  ///
  /// [EmptyState] scrolls itself, so here it becomes the `RefreshIndicator`'s
  /// scrollable and a student can still pull down to try again.
  Widget _buildBlankPageState(BuildContext context, String? errorMessage) {
    void reload() {
      context.read<HomeController>().fetchHomeData(forceShowLoading: true);
    }

    if (errorMessage != null) {
      return EmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'We could not load the home page',
        message: errorMessage,
        actionLabel: 'Try again',
        onAction: reload,
        isError: true,
      );
    }

    return EmptyState(
      icon: Icons.inbox_outlined,
      title: 'Nothing to show yet',
      message:
          'There are no batches, faculty or videos here right now. Pull down to check again.',
      actionLabel: 'Refresh',
      onAction: reload,
    );
  }

  Widget _buildPage(BuildContext context) {
    return CustomScrollView(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      // Roughly one screen of cards is kept built just off the edges, so
      // a normal scroll never shows an empty gap.
      cacheExtent: 600,
      slivers: [
        // 1. Native Greeting + Scholarship Pill + Quick Actions
        SliverToBoxAdapter(
          child: _HomeHeaderAndQuickActions(
            onNavigateTab: widget.onNavigateTab,
          ),
        ),

        // 2. Compact Promo Banner Carousel
        _HeroSliver(
          onPrimaryCta: () => _scrollToKey(_programsKey),
          onSecondaryCta: () => _scrollToKey(_videosKey),
        ),

        // 3. Popular Batches & Programs
        SliverToBoxAdapter(child: SizedBox(key: _programsKey, height: 0)),
        _ProgramsSliver(
          onEnrollPressed: (p) => _openEnrollScreen(context, p),
          onViewAllPressed: () {
            if (widget.onNavigateTab != null) {
              widget.onNavigateTab!(1); // Go to Classes tab
            }
          },
        ),

        // 4. Free Masterclasses
        SliverToBoxAdapter(child: SizedBox(key: _videosKey, height: 0)),
        const _VideosSliver(),

        // 5. Top Mentors
        const _TeamSliver(),

        // 6. Why Roots (2x2 mini-tiles)
        const WhyChooseUsSection(),

        // 6. Toppers & Student Success Stories.
        //
        // TODO(backend): no route serves student results yet, so the list
        // is empty and the section does not render. The four named
        // students with All India Ranks and exam scores that used to be
        // written into it were invented.
        const ToppersTestimonialsSection(toppers: []),

        // Clean native bottom padding
        const SliverToBoxAdapter(child: SizedBox(height: AppSpace.xl)),
      ],
    );
  }
}

/// The carousel and the statistics bar.
///
/// Watches the banner list and nothing else: a category chip tap used to
/// rebuild this and make the carousel stutter mid-slide.
class _HeroSliver extends StatelessWidget {
  final VoidCallback onPrimaryCta;
  final VoidCallback onSecondaryCta;

  const _HeroSliver({
    required this.onPrimaryCta,
    required this.onSecondaryCta,
  });

  @override
  Widget build(BuildContext context) {
    final banners = context.select<HomeController, List<HomeBannerModel>>(
      (c) => c.banners,
    );

    return SliverToBoxAdapter(
      child: HeroBannerSection(
        banners: banners,
        // TODO(backend): no route serves institutional figures, so no stats
        // are passed and the bar under the carousel is not drawn. The four it
        // used to show - "10,000+ students enrolled", "98% selection rate",
        // "50+ expert faculty", "10+ years of excellence" - were invented.
        stats: const [],
        onPrimaryCta: onPrimaryCta,
        onSecondaryCta: onSecondaryCta,
      ),
    );
  }
}

/// Native mobile greeting + 100% scholarship pill + 4 quick-action shortcuts.
class _HomeHeaderAndQuickActions extends StatelessWidget {
  final Function(int tabIndex)? onNavigateTab;

  const _HomeHeaderAndQuickActions({this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final fullName = context.select<AuthController, String?>(
      (a) => a.currentUser?.name,
    );
    final firstName = (fullName != null && fullName.trim().isNotEmpty)
        ? fullName.trim().split(RegExp(r'\s+')).first
        : 'Student';

    final isDark = context.isDark;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        AppSpace.sm,
        AppSpace.md,
        AppSpace.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting + Scholarship Pill
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hi, $firstName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.title.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Ready to ace your goals today?',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.caption.copyWith(
                        color: context.palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              InkWell(
                onTap: () => CounselingDialog.show(context),
                borderRadius: AppRadii.pillAll,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [
                              const Color(0xFFEF4444).withValues(alpha: 0.22),
                              const Color(0xFFF59E0B).withValues(alpha: 0.16),
                            ]
                          : [
                              const Color(0xFFFEF2F2),
                              const Color(0xFFFFFBEB),
                            ],
                    ),
                    borderRadius: AppRadii.pillAll,
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFFEF4444).withValues(alpha: 0.4)
                          : const Color(0xFFFECACA),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        size: 14,
                        color: Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Scholarship',
                        style: context.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isDark
                              ? const Color(0xFFFCA5A5)
                              : const Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpace.md),

          // 4 Quick-Action Shortcut Tiles
          Row(
            children: [
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.school_rounded,
                  label: 'Batches',
                  color: const Color(0xFF2563EB),
                  onTap: () => onNavigateTab?.call(1),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.assignment_rounded,
                  label: 'Tests',
                  color: const Color(0xFFF59E0B),
                  onTap: () => onNavigateTab?.call(2),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.menu_book_rounded,
                  label: 'Learning',
                  color: const Color(0xFF10B981),
                  onTap: () => onNavigateTab?.call(3),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: _QuickActionTile(
                  icon: Icons.support_agent_rounded,
                  label: 'Doubts',
                  color: const Color(0xFFEF4444),
                  onTap: () => AppNavigator.push(
                    context,
                    const AskDoubtScreen(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.mdAll,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: AppRadii.mdAll,
          border: Border.all(color: context.palette.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The programs grid.
class _ProgramsSliver extends StatelessWidget {
  final Function(ClassModel program) onEnrollPressed;
  final VoidCallback onViewAllPressed;

  const _ProgramsSliver({
    required this.onEnrollPressed,
    required this.onViewAllPressed,
  });

  @override
  Widget build(BuildContext context) {
    // `filteredPrograms` builds a new list on every call, and a new list is
    // never `==` the old one, so selecting on it would rebuild every time.
    // Select the values it is derived from instead, then read the filtered
    // list itself - the controller stays the only place that filters.
    final (_, selectedCategory, isLoading, errorMessage) =
        context.select<HomeController, (List<ClassModel>, String, bool, String?)>(
      (c) => (c.programs, c.selectedProgramCategory, c.isLoading, c.errorMessage),
    );
    final controller = context.read<HomeController>();

    return YourProgramsSection(
      programs: controller.filteredPrograms,
      isLoading: isLoading,
      errorMessage: errorMessage,
      selectedCategory: selectedCategory,
      onCategoryChanged: controller.setProgramCategory,
      onRetry: controller.fetchHomeData,
      onEnrollPressed: onEnrollPressed,
      onViewAllPressed: onViewAllPressed,
    );
  }
}

/// The faculty cards.
class _TeamSliver extends StatelessWidget {
  const _TeamSliver();

  @override
  Widget build(BuildContext context) {
    final (teamMembers, isLoading) =
        context.select<HomeController, (List<TeamMemberModel>, bool)>(
      (c) => (c.teamMembers, c.isLoading),
    );

    return MeetTheTeamSection(
      teamMembers: teamMembers,
      isLoading: isLoading,
    );
  }
}

/// The free-videos grid.
class _VideosSliver extends StatelessWidget {
  const _VideosSliver();

  @override
  Widget build(BuildContext context) {
    // Same reasoning as the programs section: select the inputs, read the
    // filtered list.
    final (_, selectedCategory, isLoading) =
        context.select<HomeController, (List<EducationalVideoModel>, String, bool)>(
      (c) => (c.videos, c.selectedVideoCategory, c.isLoading),
    );
    final controller = context.read<HomeController>();

    return WatchToLearnSection(
      videos: controller.filteredVideos,
      isLoading: isLoading,
      selectedCategory: selectedCategory,
      onCategoryChanged: controller.setVideoCategory,
    );
  }
}
