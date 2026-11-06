import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/category_style.dart';
import '../../controllers/classes_controller.dart';
import '../../models/class_model.dart';
import '../home/widgets/counseling_dialog.dart';
import '../widgets/app_card.dart';
import '../widgets/bouncing_pressable.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';

class ClassDetailScreen extends StatefulWidget {
  final String classId;

  const ClassDetailScreen({super.key, required this.classId});

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  ClassModel? _findClass(ClassesController controller) {
    for (final c in controller.classes) {
      if (c.id == widget.classId) return c;
    }
    // Null, not "whichever course happens to be first". Falling back to the
    // first course showed a different batch's title, price, educator and fees
    // under the heading of the one the student tapped.
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Methods only. The page shows one class, so it subscribes to that one
    // object: a refresh that returns the same data, or a loading flag going up
    // and down, no longer rebuilds 1,000 lines of detail view.
    final controller = context.read<ClassesController>();
    final classItem = context.select<ClassesController, ClassModel?>(_findClass);

    if (classItem == null) {
      // Three different situations, told apart rather than all shown as a
      // spinner that never stops: still loading, the load failed, or the
      // course is genuinely not in the catalogue any more. The Selector is
      // only built on this path, so the narrow select above is untouched.
      return Scaffold(
        appBar: AppBar(title: const Text('Course Details')),
        body: Selector<ClassesController, (bool, String?)>(
          selector: (_, c) => (c.isLoading, c.errorMessage),
          builder: (context, state, _) {
            final (isLoading, errorMessage) = state;

            if (isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (errorMessage != null) {
              return EmptyState(
                icon: Icons.cloud_off_rounded,
                title: errorMessage,
                isError: true,
                actionLabel: 'Retry Connection',
                onAction: () => controller.fetchClasses(),
              );
            }
            return EmptyState(
              icon: Icons.school_outlined,
              title: 'This course is no longer available',
              message: 'It may have been removed from the catalogue.',
              actionLabel: 'Reload Courses',
              onAction: () => controller.fetchClasses(),
            );
          },
        ),
      );
    }

    final discountPercent =
        (classItem.originalPrice > classItem.price && classItem.originalPrice > 0)
            ? (((classItem.originalPrice - classItem.price) /
                        classItem.originalPrice) *
                    100)
                .round()
            : 0;

    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        elevation: 0,
        title: Text(classItem.category, style: context.subtitle),
        actions: [
          IconButton(
            tooltip: 'Share Course',
            icon: const Icon(Icons.share_rounded, size: 20),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Course link for "${classItem.title}" copied!'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.primary,
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Refresh Course',
            icon: const Icon(Icons.refresh_rounded, size: 21),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Refreshing course details...'),
                  duration: Duration(milliseconds: 600),
                ),
              );
              await Future.wait([
                controller.fetchClasses(),
                Future.delayed(const Duration(milliseconds: 350)),
              ]);
            },
          ),
          IconButton(
            tooltip: 'Scholarship Counseling',
            icon: const Icon(Icons.stars_rounded, color: Color(0xFFF59E0B)),
            onPressed: () => CounselingDialog.show(context),
          ),
          const SizedBox(width: AppSpace.xs),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await Future.wait([
            controller.fetchClasses(),
            Future.delayed(const Duration(milliseconds: 350)),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP PROMINENT COURSE THUMBNAIL (thamnes)
              _buildCourseThumbnail(context, classItem),

              // 2. COURSE DETAILS SECTION (niche saari details)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.pageGutter,
                  AppSpace.lg,
                  AppSpace.pageGutter,
                  AppSpace.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badges Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusBadge(
                          label: classItem.category,
                          type: BadgeType.category,
                        ),
                        if (classItem.isEnrolled)
                          const StatusBadge(
                            label: 'Enrolled',
                            type: BadgeType.enrolled,
                          )
                        else if (classItem.isFree)
                          const StatusBadge(
                            label: 'Free Access',
                            type: BadgeType.free,
                          )
                        else
                          // Rating and enrolment count only when the server
                          // sent them - 0 means "not provided".
                          _buildRatingBadge(classItem),
                      ],
                    ),
                    const SizedBox(height: AppSpace.md),

                    // Course Title
                    Text(classItem.title, style: context.title),

                    // Course Subtitle / Objective
                    if (classItem.subtitle.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(classItem.subtitle, style: context.bodyMuted),
                    ],
                    const SizedBox(height: AppSpace.md),

                    // Pricing & Discount Box
                    AppCard(
                      padding: const EdgeInsets.all(AppSpace.md),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                classItem.isFree
                                    ? 'FREE'
                                    : '₹${classItem.price.toInt()}',
                                style: context.headline
                                    .copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: classItem.isFree
                                          ? AppColors.success
                                          : const Color(0xFF0284C7),
                                    )
                                    .tabular,
                              ),
                              if (!classItem.isFree &&
                                  classItem.originalPrice >
                                      classItem.price) ...[
                                const SizedBox(width: AppSpace.sm),
                                Text(
                                  '₹${classItem.originalPrice.toInt()}',
                                  style: context.bodyMuted
                                      .copyWith(
                                        decoration: TextDecoration.lineThrough,
                                        fontWeight: FontWeight.w500,
                                      )
                                      .tabular,
                                ),
                                const SizedBox(width: AppSpace.sm),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpace.sm,
                                    vertical: AppSpace.xxs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDCFCE7),
                                    borderRadius: AppRadii.smAll,
                                  ),
                                  child: Text(
                                    '$discountPercent% OFF',
                                    style: context.caption
                                        .copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF166534),
                                        )
                                        .tabular,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: AppSpace.sm),
                          Row(
                            children: [
                              const Icon(Icons.event_available_rounded,
                                  size: 15, color: Color(0xFF64748B)),
                              const SizedBox(width: AppSpace.xs),
                              Text(
                                classItem.validity,
                                style: context.caption
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.sm),
                          // RSAT scholarship banner strip
                          InkWell(
                            onTap: () => CounselingDialog.show(context),
                            borderRadius: AppRadii.smAll,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.sm,
                                vertical: AppSpace.sm,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF59E0B)
                                    .withValues(alpha: 0.12),
                                borderRadius: AppRadii.smAll,
                                border: Border.all(
                                  color: const Color(0xFFF59E0B)
                                      .withValues(alpha: 0.3),
                                  width: 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.stars_rounded,
                                      size: 16, color: Color(0xFFD97706)),
                                  const SizedBox(width: AppSpace.xs),
                                  Expanded(
                                    child: Text(
                                      'Up to 100% Scholarship Available via RSAT Exam',
                                      style: context.caption.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFFD97706),
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward_ios_rounded,
                                      size: 11, color: Color(0xFFD97706)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),

                    // 3. KEY BATCH HIGHLIGHTS / MATRIX
                    ..._buildHighlightsBlock(classItem),

                    // 4. TAB CONTROLS (Overview, Lectures, Notes)
                    Container(
                      decoration: BoxDecoration(
                        color: context.palette.card,
                        borderRadius: AppRadii.mdAll,
                        border: Border.all(color: context.palette.border),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        dividerColor: Colors.transparent,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: const Color(0xFF0284C7),
                          borderRadius: AppRadii.smAll,
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: context.palette.textSecondary,
                        labelStyle:
                            context.label.copyWith(fontWeight: FontWeight.w700),
                        unselectedLabelStyle:
                            context.label.copyWith(fontWeight: FontWeight.w600),
                        tabs: [
                          const Tab(text: 'Overview & Faculty'),
                          Tab(text: 'Lectures (${classItem.lectures.length})'),
                          Tab(text: 'Notes (${classItem.materials.length})'),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),

                    // 5. TAB VIEW CONTENT DIRECTLY UNDERNEATH
                    // Swapping tabs repaints only this block.
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _tabController,
                        builder: (context, _) {
                          switch (_tabController.index) {
                            case 0:
                              return _buildOverviewContent(classItem);
                            case 1:
                              return _buildLecturesContent(classItem);
                            case 2:
                              return _buildMaterialsContent(classItem);
                            default:
                              return _buildOverviewContent(classItem);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.md,
        ),
        decoration: BoxDecoration(
          color: context.palette.surface,
          border: Border(top: BorderSide(color: context.palette.border)),
          boxShadow: AppShadows.overlay(context.isDark),
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    classItem.isFree ? 'Free Admission' : 'Total Course Fee',
                    style: context.caption,
                  ),
                  Text(
                    classItem.isFree ? 'FREE' : '₹${classItem.price.toInt()}',
                    style: context.title
                        .copyWith(
                          fontWeight: FontWeight.w900,
                          color: classItem.isFree
                              ? AppColors.success
                              : const Color(0xFF0284C7),
                        )
                        .tabular,
                  ),
                ],
              ),
              BouncingPressable(
                onTap: () async {
                  if (classItem.isEnrolled) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('You are already enrolled! Enjoy learning.'),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Color(0xFF0284C7),
                      ),
                    );
                  } else {
                    final success = await controller.enrollClass(classItem.id);
                    if (context.mounted && success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Successfully enrolled in ${classItem.title}!'),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.xl,
                    vertical: AppSpace.md,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: classItem.isEnrolled
                          ? [const Color(0xFF10B981), const Color(0xFF059669)]
                          : [const Color(0xFF0284C7), const Color(0xFF1E3A8A)],
                    ),
                    borderRadius: AppRadii.mdAll,
                    boxShadow: AppShadows.glow(const Color(0xFF0284C7)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        classItem.isEnrolled ? Icons.check_circle_rounded : Icons.bolt_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: AppSpace.xs),
                      Text(
                        classItem.isEnrolled
                            ? 'Already Enrolled'
                            : (classItem.isFree ? 'Enroll for Free' : 'Enroll in Batch'),
                        style: context.label.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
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
    );
  }

  // TOP PROMINENT COURSE THUMBNAIL
  Widget _buildCourseThumbnail(BuildContext context, ClassModel item) {
    final style = CategoryStyle.of(item.category);

    // A full-bleed network image with a play button that bounces on press:
    // keep its raster out of the scrolling page's layer.
    return RepaintBoundary(
      child: Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(gradient: style.linearGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Network Image or Academic Art
          if (item.bannerUrl != null && item.bannerUrl!.isNotEmpty)
            Image.network(
              item.bannerUrl!,
              fit: BoxFit.cover,
              // Roughly 2x a phone's width - a full-bleed banner otherwise
              // decodes at its original size.
              cacheWidth: 860,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return ColoredBox(color: style.solid.withValues(alpha: 0.5));
              },
              errorBuilder: (context, error, stackTrace) => _buildThumbnailArtwork(item),
            )
          else
            _buildThumbnailArtwork(item),

          // Cinematic Dark Gradient overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.65),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.85),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // Top-Left Category Badge Pill
          Positioned(
            top: AppSpace.md,
            left: AppSpace.md,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.sm,
                vertical: AppSpace.xs,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: AppRadii.smAll,
                border: Border.all(color: Colors.white30, width: 0.8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(style.icon, size: 12, color: const Color(0xFFFBBF24)),
                  const SizedBox(width: AppSpace.xs),
                  Text(
                    item.category.toUpperCase(),
                    style: context.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Top-Right Batch Tag
          Positioned(
            top: AppSpace.md,
            right: AppSpace.md,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.sm,
                vertical: AppSpace.xs,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.9),
                borderRadius: AppRadii.smAll,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: AppSpace.xs),
                  Text(
                    'BATCH 2026',
                    style: context.caption
                        .copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        )
                        .tabular,
                  ),
                ],
              ),
            ),
          ),

          // Central Play Preview Button
          Center(
            child: BouncingPressable(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Playing batch preview for "${item.title}"'),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: const Color(0xFF0284C7),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(AppSpace.md),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: AppShadows.glow(Colors.black),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  size: 38,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // Bottom Bar Overlay
          Positioned(
            bottom: AppSpace.md,
            left: AppSpace.md,
            right: AppSpace.md,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // The "By <educator>" chip only when the server named one.
                if (item.educator.isKnown) ...[
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.sm,
                        vertical: AppSpace.xs,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: AppRadii.smAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.school_rounded, size: 12, color: Color(0xFFFBBF24)),
                          const SizedBox(width: AppSpace.xs),
                          Flexible(
                            child: Text(
                              'By ${item.educator.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.caption.copyWith(
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                ] else
                  // Keeps the "Preview Available" chip on the right.
                  const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.sm,
                    vertical: AppSpace.xs,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: AppRadii.smAll,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.verified_rounded, size: 13, color: Color(0xFF34D399)),
                      const SizedBox(width: AppSpace.xs),
                      Text(
                        'Preview Available',
                        style: context.caption.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildThumbnailArtwork(ClassModel item) {
    return Stack(
      children: [
        Positioned(
          right: -30,
          bottom: -30,
          child: Icon(
            CategoryStyle.of(item.category).icon,
            size: 190,
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        Positioned(
          left: -20,
          top: -20,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.05),
            ),
          ),
        ),
      ],
    );
  }

  /// The star badge next to the category. Returns an empty box when the server
  /// sent neither a rating nor a student count, so a new course carries no
  /// "0.0 (0+ Enrolled)" claim.
  Widget _buildRatingBadge(ClassModel item) {
    final bool hasRating = item.rating > 0;
    final bool hasStudents = item.totalStudents > 0;
    if (!hasRating && !hasStudents) return const SizedBox.shrink();

    final label = [
      if (hasRating) item.rating.toString(),
      if (hasStudents) '(${item.totalStudents}+ Enrolled)',
    ].join(' ');

    return AppBadge(
      label: label,
      icon: hasRating ? Icons.star_rounded : Icons.people_alt_rounded,
      color: const Color(0xFFD97706),
    );
  }

  /// "What You Will Get in this Batch".
  ///
  /// Each tile needs its own count from the server. A count of 0 means we were
  /// not told, so that tile is left out, and the heading goes too when none of
  /// the four came back - rather than a grid of "0+ Live, 0+ Videos".
  List<Widget> _buildHighlightsBlock(ClassModel item) {
    final cards = <Widget>[
      if (item.liveClassesCount > 0)
        _buildHighlightCard(
          icon: Icons.videocam_rounded,
          color: const Color(0xFF0284C7),
          title: '${item.liveClassesCount}+ Live',
          subtitle: 'Interactive Classes',
        ),
      if (item.recordedLecturesCount > 0)
        _buildHighlightCard(
          icon: Icons.play_circle_fill_rounded,
          color: const Color(0xFF8B5CF6),
          title: '${item.recordedLecturesCount}+ Videos',
          subtitle: 'Recorded Backup',
        ),
      if (item.studyMaterialsCount > 0)
        _buildHighlightCard(
          icon: Icons.menu_book_rounded,
          color: const Color(0xFF10B981),
          title: '${item.studyMaterialsCount}+ Notes',
          subtitle: 'DPP & Formula Books',
        ),
      if (item.testSeriesCount > 0)
        _buildHighlightCard(
          icon: Icons.assignment_rounded,
          color: const Color(0xFFF59E0B),
          title: '${item.testSeriesCount}+ Tests',
          subtitle: 'AIR Rank Analysis',
        ),
    ];
    if (cards.isEmpty) return const [];

    // Lay whatever survived out two to a row, keeping the original grid.
    final rows = <Widget>[];
    for (var i = 0; i < cards.length; i += 2) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpace.sm));
      final hasRight = i + 1 < cards.length;
      rows.add(
        Row(
          children: [
            Expanded(child: cards[i]),
            const SizedBox(width: AppSpace.sm),
            if (hasRight) Expanded(child: cards[i + 1]) else const Spacer(),
          ],
        ),
      );
    }

    return [
      Text('What You Will Get in this Batch', style: context.subtitle),
      const SizedBox(height: AppSpace.sm),
      ...rows,
      const SizedBox(height: AppSpace.xl),
    ];
  }

  Widget _buildHighlightCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      radius: AppRadii.md,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpace.sm),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: AppRadii.smAll,
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      context.label.copyWith(fontWeight: FontWeight.w800).tabular,
                ),
                Text(
                  subtitle,
                  maxLines: 2,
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

  // 1. OVERVIEW & FACULTY TAB CONTENT
  Widget _buildOverviewContent(ClassModel item) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Educator Profile Card. The whole card goes when the server did not
        // name an educator: no placeholder initial, no verified tick next to a
        // blank line, no invented qualification.
        if (item.educator.isKnown) ...[
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFF0284C7).withValues(alpha: 0.15),
                  child: Text(
                    item.educator.name[0],
                    style: context.title.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF0284C7),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              item.educator.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.body
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: AppSpace.xs),
                          const Icon(Icons.verified_rounded, size: 16, color: Color(0xFF0284C7)),
                        ],
                      ),
                      if (item.educator.subject.trim().isNotEmpty) ...[
                        const SizedBox(height: AppSpace.xxs),
                        Text(
                          item.educator.subject,
                          style: context.label
                              .copyWith(color: const Color(0xFF0284C7)),
                        ),
                      ],
                      // Qualification and experience, whichever of the two the
                      // server actually sent.
                      if (_educatorCredentials(item).isNotEmpty) ...[
                        const SizedBox(height: AppSpace.xxs),
                        Text(
                          _educatorCredentials(item),
                          style: context.caption,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
        ],

        // About the Course Description - only when there is a description.
        if (item.description.trim().isNotEmpty) ...[
          Text('About This Course', style: context.subtitle),
          const SizedBox(height: AppSpace.sm),
          AppCard(
            padding: const EdgeInsets.all(AppSpace.md),
            radius: AppRadii.md,
            child: SizedBox(
              width: double.infinity,
              child: Text(
                item.description,
                style: context.bodyMuted.copyWith(height: 1.6),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
        ],

        // Roots Classes Advantages
        Text('Why Roots Classes?', style: context.subtitle),
        const SizedBox(height: AppSpace.sm),
        _buildAdvantageTile(
          icon: Icons.psychology_rounded,
          title: 'Daily Practice Problems (DPP)',
          description: 'Topic-wise graded questions with detailed step-by-step video solutions.',
        ),
        _buildAdvantageTile(
          icon: Icons.contact_support_rounded,
          title: '1-on-1 Dedicated Doubt Counters',
          description: 'Live mentor support to resolve concepts and numericals instantly.',
        ),
        _buildAdvantageTile(
          icon: Icons.analytics_rounded,
          title: 'All-India Test Series & Benchmarking',
          description: 'Compare your preparation with aspirants nationwide on exact NTA patterns.',
        ),
      ],
    );
  }

  /// "Ph.D. IIT Delhi • 12 Years Experience", built only from the parts the
  /// server sent. Empty when it sent neither.
  String _educatorCredentials(ClassModel item) {
    final qualification = item.educator.qualification.trim();
    final experience = item.educator.experience.trim();
    return [
      if (qualification.isNotEmpty) qualification,
      if (experience.isNotEmpty) '$experience Experience',
    ].join(' • ');
  }

  Widget _buildAdvantageTile({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpace.md),
        radius: AppRadii.md,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpace.xs),
              decoration: BoxDecoration(
                color: const Color(0xFF0284C7).withValues(alpha: 0.12),
                borderRadius: AppRadii.smAll,
              ),
              child: Icon(icon, size: 16, color: const Color(0xFF0284C7)),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.label.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  Text(description, style: context.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. LECTURES TAB CONTENT
  Widget _buildLecturesContent(ClassModel item) {
    if (item.lectures.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpace.xl),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(Icons.videocam_outlined,
                size: 40, color: context.palette.textSecondary),
            const SizedBox(height: AppSpace.sm),
            Text(
              'Live lectures schedule starting soon.',
              textAlign: TextAlign.center,
              style: context.bodyMuted,
            ),
          ],
        ),
      );
    }

    return Column(
      children: item.lectures.map((lec) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: AppCard(
            padding: EdgeInsets.zero,
            radius: AppRadii.md,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.xs,
              ),
              leading: CircleAvatar(
                backgroundColor: lec.isLive
                    ? const Color(0xFFFEE2E2)
                    : const Color(0xFF0284C7).withValues(alpha: 0.12),
                child: Icon(
                  lec.isLive ? Icons.videocam_rounded : Icons.play_arrow_rounded,
                  color: lec.isLive ? const Color(0xFFEF4444) : const Color(0xFF0284C7),
                ),
              ),
              // No title line at all when the server did not name the lecture.
              title: lec.title.trim().isEmpty
                  ? null
                  : Text(
                      lec.title,
                      style: context.label.copyWith(fontWeight: FontWeight.w700),
                    ),
              subtitle: Text(
                _lectureSubtitle(lec),
                style: context.caption.copyWith(
                  color: lec.isLive
                      ? const Color(0xFFEF4444)
                      : context.palette.textSecondary,
                ),
              ),
              trailing: Icon(
                item.isEnrolled ? Icons.play_circle_fill_rounded : Icons.lock_outline_rounded,
                size: 22,
                color: item.isEnrolled
                    ? const Color(0xFF0284C7)
                    : context.palette.textSecondary,
              ),
              onTap: () {
                if (!item.isEnrolled) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enroll in this batch to watch this lecture.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        lec.title.trim().isEmpty
                            ? 'Playing lecture'
                            : 'Playing lecture: ${lec.title}',
                      ),
                      backgroundColor: const Color(0xFF0284C7),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
            ),
          ),
        );
      }).toList(),
    );
  }

  /// The line under a lecture's name.
  ///
  /// A duration of 0 means the server did not give one, so it says "Recorded
  /// session" rather than "0 mins recorded session"; and a live lecture with
  /// no schedule says just "LIVE NOW" rather than "LIVE NOW • ".
  String _lectureSubtitle(LectureModel lec) {
    if (lec.isLive) {
      final at = lec.scheduledAt?.trim() ?? '';
      return at.isEmpty ? 'LIVE NOW' : 'LIVE NOW • $at';
    }
    return lec.durationMinutes > 0
        ? '${lec.durationMinutes} mins recorded session'
        : 'Recorded session';
  }

  // 3. STUDY NOTES & MATERIALS TAB CONTENT
  Widget _buildMaterialsContent(ClassModel item) {
    if (item.materials.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpace.xl),
        alignment: Alignment.center,
        child: Column(
          children: [
            Icon(Icons.picture_as_pdf_outlined,
                size: 40, color: context.palette.textSecondary),
            const SizedBox(height: AppSpace.sm),
            Text(
              'No study notes uploaded for this batch yet.',
              textAlign: TextAlign.center,
              style: context.bodyMuted,
            ),
          ],
        ),
      );
    }

    return Column(
      children: item.materials.map((mat) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: AppCard(
            padding: EdgeInsets.zero,
            radius: AppRadii.md,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.xs,
              ),
              leading: CircleAvatar(
                backgroundColor: const Color(0xFF059669).withValues(alpha: 0.12),
                child: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFF059669)),
              ),
              // No title line when the server did not name the file.
              title: mat.title.trim().isEmpty
                  ? null
                  : Text(
                      mat.title,
                      style: context.label.copyWith(fontWeight: FontWeight.w700),
                    ),
              // The size is dropped when it is unknown, so this reads "PDF"
              // rather than "PDF • " or an invented 2.4 MB.
              subtitle: Text(
                [
                  mat.fileType,
                  if (mat.fileSize.trim().isNotEmpty) mat.fileSize,
                ].join(' • '),
                style: context.caption,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.download_rounded, color: Color(0xFF0284C7)),
                onPressed: () {
                  if (!item.isEnrolled) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Enroll in this batch to download study materials.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          mat.title.trim().isEmpty
                              ? 'Downloading study material...'
                              : 'Downloading "${mat.title}"...',
                        ),
                        backgroundColor: const Color(0xFF0284C7),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
