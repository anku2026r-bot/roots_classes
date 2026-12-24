import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/classes_controller.dart';
import '../../controllers/home_controller.dart';
import '../../controllers/test_series_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../core/utils/contact.dart';
import '../../models/class_model.dart';
import '../../models/home_banner_model.dart';
import '../../models/team_member_model.dart';
import '../../models/test_series_model.dart';
import '../counseling/academic_counseling_screen.dart';
import '../doubts/ask_doubt_screen.dart';
import '../materials/study_materials_screen.dart';
import '../team/faculty_detail_screen.dart';
import '../videos/free_videos_screen.dart';
import '../widgets/app_card.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/course_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/network_photo.dart';
import '../widgets/section_header.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/test_card.dart';

/// The home page: what the student is studying, then what they can start.
///
/// Every section takes its data from the server and disappears when there is
/// none, so nothing here is ever an empty box.
class HomeView extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeView({super.key, required this.onNavigateTab});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() => Future.wait([
        context.read<HomeController>().fetchHomeData(),
        context.read<ClassesController>().fetchClasses(),
        context.read<TestSeriesController>().fetchTestSeries(),
      ]);

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.only(top: AppSpace.md, bottom: AppSpace.xxl),
        children: [
          const _Banners(),
          _QuickActions(onNavigateTab: widget.onNavigateTab),
          _PopularBatches(onSeeAll: () => widget.onNavigateTab(1)),
          _ContinueLearning(onSeeAll: () => widget.onNavigateTab(3)),
          _Tests(onSeeAll: () => widget.onNavigateTab(2)),
          const _Teachers(),
          const _HelpCard(),
        ],
      ),
    );
  }
}

const _gutter = EdgeInsets.symmetric(horizontal: AppSpace.lg);

/// A banner's width for its height.
const _bannerShape = 3.5;

/// The space above every section, kept in one place.
const _sectionGap = SizedBox(height: AppSpace.lg);

/// The institute's own banners. Each picture already carries its words, right
/// up to its edges, so it is shown whole, with nothing on top.
class _Banners extends StatefulWidget {
  const _Banners();

  @override
  State<_Banners> createState() => _BannersState();
}

class _BannersState extends State<_Banners> {
  final _pages = PageController();
  Timer? _timer;
  int _index = 0;
  int _count = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _autoplay(int count) {
    if (count == _count) return;
    _count = count;
    _timer?.cancel();
    if (count < 2) return;
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!_pages.hasClients || !TickerMode.valuesOf(context).enabled) return;
      _pages.animateToPage(
        (_index + 1) % count,
        duration: AppMotion.slow,
        curve: AppMotion.enter,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final banners = context.select<HomeController, List<HomeBannerModel>>(
      (c) => c.banners,
    );
    _autoplay(banners.length);
    if (banners.isEmpty) {
      final isLoading = context.select<HomeController, bool>(
        (c) => c.isLoading,
      );
      if (!isLoading) return const SizedBox.shrink();
      return Padding(
        padding: _gutter,
        child: const AspectRatio(
          aspectRatio: _bannerShape,
          child: Shimmer(child: SkeletonBox(radius: AppRadii.md)),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: (context.screenWidth - AppSpace.lg * 2) / _bannerShape,
          child: PageView.builder(
            controller: _pages,
            itemCount: banners.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (context, i) => Padding(
              padding: _gutter,
              child: Semantics(
                button: true,
                label: '${banners[i].title}. ${banners[i].subtitle}',
                child: GestureDetector(
                  onTap: () => AppNavigator.push(
                    context,
                    AcademicCounselingScreen(topic: banners[i].title),
                  ),
                  child: ClipRRect(
                    borderRadius: AppRadii.mdAll,
                    child: NetworkPhoto(
                      url: banners[i].imageUrl,
                      // The artwork is 4.1:1. Filling a slightly taller
                      // shape beats cutting off its words.
                      fit: BoxFit.fill,
                      placeholder:
                          ColoredBox(color: context.palette.inputFill),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (banners.length > 1) ...[
          const SizedBox(height: AppSpace.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < banners.length; i++)
                AnimatedContainer(
                  duration: AppMotion.normal,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? context.colors.primary
                        : context.palette.border,
                    borderRadius: AppRadii.pillAll,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const _QuickActions({required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        Icons.play_circle_rounded,
        'Videos',
        const Color(0xFFE11D48),
        () => AppNavigator.push(context, const FreeVideosScreen()),
      ),
      (
        Icons.description_rounded,
        'Notes',
        const Color(0xFF059669),
        () => AppNavigator.push(context, const StudyMaterialsScreen()),
      ),
      (
        Icons.assignment_rounded,
        'Tests',
        const Color(0xFFD97706),
        () => onNavigateTab(2),
      ),
      (
        Icons.forum_rounded,
        'Doubts',
        const Color(0xFF7C3AED),
        () => AppNavigator.push(context, const AskDoubtScreen()),
      ),
    ];

    return Padding(
      padding: _gutter.copyWith(top: AppSpace.md),
      child: Row(
        children: [
          for (final (i, (icon, label, color, onTap)) in actions.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpace.sm),
            Expanded(
              child: _QuickCard(
                icon: icon,
                label: label,
                color: color,
                onTap: onTap,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A small card washed in its own colour, with a solid icon on it.
class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    Color wash(double dark, double light) => Color.alphaBlend(
          color.withValues(alpha: isDark ? dark : light),
          context.palette.card,
        );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: wash(0.45, 0.22)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [wash(0.34, 0.16), wash(0.08, 0.04)],
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.lgAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    borderRadius: AppRadii.mdAll,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color.lerp(color, Colors.white, 0.22)!, color],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 17, color: Colors.white),
                ),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.label.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ContinueLearning extends StatelessWidget {
  final VoidCallback onSeeAll;

  const _ContinueLearning({required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final courses = context.select<ClassesController, List<ClassModel>>(
      (c) => c.enrolledClasses,
    );
    if (courses.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: _gutter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionGap,
          SectionHeader(
            title: 'Continue learning',
            actionLabel: courses.length > 2 ? 'See all' : null,
            onAction: onSeeAll,
          ),
          for (final course in courses.take(2)) ...[
            const SizedBox(height: AppSpace.sm),
            CourseRow(course: course),
          ],
        ],
      ),
    );
  }
}

/// Popular Batches on Home, with its own category filter so tapping a chip
/// here never disturbs the Classes tab.
class _PopularBatches extends StatefulWidget {
  final VoidCallback onSeeAll;

  const _PopularBatches({required this.onSeeAll});

  @override
  State<_PopularBatches> createState() => _PopularBatchesState();
}

class _PopularBatchesState extends State<_PopularBatches> {
  String _selectedCategory = ClassesController.allCategories;

  @override
  Widget build(BuildContext context) {
    final (all, categories, isLoading, error) = context.select<
        ClassesController, (List<ClassModel>, List<String>, bool, String?)>(
      (c) => (c.classes, c.categories, c.isLoading, c.errorMessage),
    );

    final activeCategory = categories.contains(_selectedCategory)
        ? _selectedCategory
        : ClassesController.allCategories;
    final batches = activeCategory == ClassesController.allCategories
        ? all
        : all.where((c) => c.category == activeCategory).toList();

    final Widget body;
    if (all.isEmpty && isLoading) {
      body = const _CardStrip(children: [
        CourseCardSkeleton(),
        CourseCardSkeleton(),
      ]);
    } else if (all.isEmpty && error != null) {
      body = Padding(
        padding: _gutter,
        child: AppCard(
          child: SizedBox(
            height: 180,
            child: EmptyState(
              icon: Icons.cloud_off_rounded,
              title: error,
              isError: true,
              actionLabel: 'Try again',
              onAction: context.read<ClassesController>().fetchClasses,
            ),
          ),
        ),
      );
    } else if (all.isEmpty) {
      return const SizedBox.shrink();
    } else if (batches.isEmpty) {
      body = Padding(
        padding: _gutter,
        child: AppCard(
          child: EmptyState(
            icon: Icons.school_outlined,
            title: 'No batches in $activeCategory',
            actionLabel: 'Show all',
            onAction: () => setState(
              () => _selectedCategory = ClassesController.allCategories,
            ),
          ),
        ),
      );
    } else {
      body = _CardStrip(
        children: [for (final c in batches.take(8)) CourseCard(course: c)],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionGap,
        Padding(
          padding: _gutter,
          child: SectionHeader(
            title: 'Popular Batches',
            actionLabel: 'See all',
            onAction: widget.onSeeAll,
          ),
        ),
        if (categories.length > 2) ...[
          const SizedBox(height: AppSpace.sm),
          CategoryFilterBar(
            padding: _gutter,
            categories: categories,
            selectedCategory: activeCategory,
            onSelected: (cat) => setState(() => _selectedCategory = cat),
          ),
        ],
        const SizedBox(height: AppSpace.sm),
        body,
      ],
    );
  }
}

/// Cards side by side, the next one peeking in so it is clear there are more.
class _CardStrip extends StatelessWidget {
  final List<Widget> children;

  const _CardStrip({required this.children});

  @override
  Widget build(BuildContext context) {
    final width = (context.screenWidth * 0.54).clamp(192.0, 224.0);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Room for the card shadows.
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.xs,
        AppSpace.lg,
        AppSpace.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(width: AppSpace.sm),
            SizedBox(width: width, child: child),
          ],
        ],
      ),
    );
  }
}

class _Tests extends StatelessWidget {
  final VoidCallback onSeeAll;

  const _Tests({required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    // Two lists, each replaced whole by the controller, so a running exam's
    // notifies do not rebuild this.
    context.select<TestSeriesController, List<Object>>((c) => c.userAttempts);
    final all = context.select<TestSeriesController, List<TestSeriesModel>>(
      (c) => c.testSeriesList,
    );
    final controller = context.read<TestSeriesController>();
    final tests = all
        .where((t) => controller.attemptFor(t.id) == null)
        .take(3)
        .toList();
    final isLoading = context.select<TestSeriesController, bool>(
      (c) => c.isLoading && !c.hasLoaded,
    );
    if (tests.isEmpty && !isLoading) return const SizedBox.shrink();

    return Padding(
      padding: _gutter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionGap,
          SectionHeader(
            title: 'Practice tests',
            actionLabel: 'See all',
            onAction: onSeeAll,
          ),
          if (tests.isEmpty)
            for (var i = 0; i < 2; i++) ...const [
              SizedBox(height: AppSpace.sm),
              SkeletonRow(),
            ],
          for (final test in tests) ...[
            const SizedBox(height: AppSpace.sm),
            TestCard(test: test),
          ],
        ],
      ),
    );
  }
}

class _Teachers extends StatelessWidget {
  const _Teachers();

  @override
  Widget build(BuildContext context) {
    final teachers = context.select<HomeController, List<TeamMemberModel>>(
      (c) => c.teamMembers,
    );
    final named = teachers.where((t) => t.name.trim().isNotEmpty).toList();
    if (named.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionGap,
        const Padding(
          padding: _gutter,
          child: SectionHeader(title: 'Your teachers'),
        ),
        const SizedBox(height: AppSpace.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: _gutter,
          child: Row(
            children: [
              for (final (i, teacher) in named.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpace.md),
                SizedBox(
                  width: 118,
                  child: _TeacherCard(teacher: teacher),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TeacherCard extends StatelessWidget {
  final TeamMemberModel teacher;

  const _TeacherCard({required this.teacher});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      radius: AppRadii.lg,
      onTap: () => AppNavigator.push(
        context,
        FacultyDetailScreen(member: teacher),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadii.lg - 1),
            ),
            child: AspectRatio(
              aspectRatio: 1.15,
              child: ColoredBox(
                // The photos are cut out on white.
                color: Colors.white,
                child: NetworkPhoto(
                  url: teacher.avatarUrl,
                  alignment: Alignment.topCenter,
                  placeholder: ColoredBox(
                    color: context.palette.primarySoft,
                    child: Icon(
                      Icons.person_rounded,
                      size: 32,
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  teacher.name.trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.label.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  teacher.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: _gutter.copyWith(top: AppSpace.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: context.palette.primarySoft,
          borderRadius: AppRadii.lgAll,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Not sure where to start?',
              style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              'Talk to the Roots Classes team about courses, admission and '
              'the scholarship test.',
              style: context.caption.copyWith(height: 1.4),
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                    ),
                    onPressed: () => Contact.call(context),
                    icon: const Icon(Icons.call_rounded, size: 16),
                    label: const Text('Call'),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      backgroundColor: context.palette.surface,
                      foregroundColor: AppColors.success,
                    ),
                    onPressed: () => Contact.whatsApp(context),
                    icon: const Icon(Icons.chat_rounded, size: 16),
                    label: const Text('WhatsApp'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
