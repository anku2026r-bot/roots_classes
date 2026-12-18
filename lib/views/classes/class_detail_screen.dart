import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/category_style.dart';
import '../../controllers/classes_controller.dart';
import '../../models/class_model.dart';
import '../../models/educational_video_model.dart';
import '../home/widgets/counseling_dialog.dart';
import '../home/widgets/video_player_modal.dart';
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
                  AppSpace.md,
                  AppSpace.sm,
                  AppSpace.md,
                  AppSpace.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Meta Row: Validity & Rating (no duplicate category pill)
                    Row(
                      children: [
                        Icon(
                          Icons.event_available_rounded,
                          size: 13,
                          color: context.palette.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          classItem.validity,
                          style: context.caption.copyWith(
                            color: context.palette.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (discountPercent > 0) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDCFCE7),
                              borderRadius: AppRadii.smAll,
                            ),
                            child: Text(
                              '$discountPercent% OFF',
                              style: context.caption.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF166534),
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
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
                          _buildRatingBadge(classItem),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Course Title
                    Text(
                      classItem.title,
                      style: context.subtitle.copyWith(fontWeight: FontWeight.w600),
                    ),

                    // Course Subtitle / Objective
                    if (classItem.subtitle.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        classItem.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.caption.copyWith(
                          color: context.palette.textSecondary,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpace.sm),

                    // Sleek 1-line RSAT Scholarship Strip
                    InkWell(
                      onTap: () => CounselingDialog.show(context),
                      borderRadius: AppRadii.smAll,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                          borderRadius: AppRadii.smAll,
                          border: Border.all(
                            color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.stars_rounded,
                                size: 14, color: Color(0xFFD97706)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Up to 100% Scholarship via RSAT',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.caption.copyWith(
                                  fontWeight: FontWeight.w600,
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
                    const SizedBox(height: AppSpace.sm),

                    // 3. COMPACT BATCH HIGHLIGHTS CHIPS
                    ..._buildHighlightsBlock(classItem),

                    // 4. TAB CONTROLS (Overview, Lectures, Notes)
                    Container(
                      height: 34,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: context.palette.inputFill,
                        borderRadius: AppRadii.mdAll,
                        border: Border.all(color: context.palette.border),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        dividerColor: Colors.transparent,
                        dividerHeight: 0,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: const Color(0xFF0284C7),
                          borderRadius: AppRadii.smAll,
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: context.palette.textSecondary,
                        labelPadding: EdgeInsets.zero,
                        labelStyle: context.caption.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                        unselectedLabelStyle: context.caption.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                        tabs: [
                          const Tab(text: 'Overview'),
                          Tab(text: 'Lectures (${classItem.lectures.length})'),
                          Tab(text: 'Notes (${classItem.materials.length})'),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.sm),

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
          horizontal: AppSpace.md,
          vertical: 8,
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
                    horizontal: AppSpace.lg,
                    vertical: 9,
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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.md, AppSpace.xs, AppSpace.md, 0),
        child: ClipRRect(
          borderRadius: AppRadii.mdAll,
          child: Container(
            height: 126,
            width: double.infinity,
            decoration: BoxDecoration(gradient: style.linearGradient),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (item.bannerUrl != null && item.bannerUrl!.isNotEmpty)
                  Image.network(
                    item.bannerUrl!,
                    fit: BoxFit.cover,
                    cacheWidth: 860,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return ColoredBox(color: style.solid.withValues(alpha: 0.5));
                    },
                    errorBuilder: (context, error, stackTrace) => _buildThumbnailArtwork(item),
                  )
                else
                  _buildThumbnailArtwork(item),

                // Subtle dark overlay
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.45),
                        Colors.black.withValues(alpha: 0.25),
                        Colors.black.withValues(alpha: 0.6),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),

                // Top-Left Category Pill
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: AppRadii.smAll,
                    ),
                    child: Text(
                      item.category.toUpperCase(),
                      style: context.caption.copyWith(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),

                // Top-Right Batch Tag
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.9),
                      borderRadius: AppRadii.smAll,
                    ),
                    child: Text(
                      'BATCH 2026',
                      style: context.caption.copyWith(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // Sleek Glass Play Preview Pill
                Center(
                  child: BouncingPressable(
                    onTap: () {
                      final previewLecture = item.lectures.cast<LectureModel?>().firstWhere(
                        (l) => l != null && (l.videoUrl?.trim().isNotEmpty ?? false),
                        orElse: () => null,
                      );
                      if (previewLecture == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No preview video available for this batch yet.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      final allVideos = item.lectures
                          .where((l) => l.videoUrl?.trim().isNotEmpty ?? false)
                          .map((l) => _toVideoModel(item, l))
                          .toList();
                      VideoPlayerModal.show(
                        context,
                        video: _toVideoModel(item, previewLecture),
                        relatedVideos: allVideos,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: AppRadii.pillAll,
                        border: Border.all(color: Colors.white54, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.play_arrow_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Watch Preview',
                            style: context.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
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
    final chips = <Widget>[
      if (item.liveClassesCount > 0)
        AppMetaChip(
          icon: Icons.videocam_rounded,
          label: '${item.liveClassesCount}+ Live',
          color: const Color(0xFF0284C7),
        ),
      if (item.recordedLecturesCount > 0)
        AppMetaChip(
          icon: Icons.play_circle_fill_rounded,
          label: '${item.recordedLecturesCount}+ Videos',
          color: const Color(0xFF8B5CF6),
        ),
      if (item.studyMaterialsCount > 0)
        AppMetaChip(
          icon: Icons.menu_book_rounded,
          label: '${item.studyMaterialsCount}+ Notes',
          color: const Color(0xFF10B981),
        ),
      if (item.testSeriesCount > 0)
        AppMetaChip(
          icon: Icons.assignment_rounded,
          label: '${item.testSeriesCount}+ Tests',
          color: const Color(0xFFF59E0B),
        ),
    ];
    if (chips.isEmpty) return const [];

    return [
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: chips,
      ),
      const SizedBox(height: AppSpace.sm),
    ];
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
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFF0284C7).withValues(alpha: 0.15),
                  child: Text(
                    item.educator.name[0],
                    style: context.label.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0284C7),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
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
                              style: context.label
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.verified_rounded, size: 14, color: Color(0xFF0284C7)),
                        ],
                      ),
                      if (item.educator.subject.trim().isNotEmpty)
                        Text(
                          item.educator.subject,
                          style: context.caption.copyWith(
                            color: const Color(0xFF0284C7),
                          ),
                        ),
                      if (_educatorCredentials(item).isNotEmpty)
                        Text(
                          _educatorCredentials(item),
                          style: context.caption.copyWith(fontSize: 10.5),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),
        ],

        // About the Course Description - only when there is a description.
        if (item.description.trim().isNotEmpty) ...[
          Text(
            'About This Course',
            style: context.label.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          AppCard(
            padding: const EdgeInsets.all(10),
            radius: AppRadii.md,
            child: SizedBox(
              width: double.infinity,
              child: Text(
                item.description,
                style: context.caption.copyWith(
                  color: context.palette.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
        ],

        // Roots Classes Advantages (grouped inside one compact card)
        Text(
          'Why Roots Classes?',
          style: context.label.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        AppCard(
          padding: const EdgeInsets.all(10),
          radius: AppRadii.md,
          child: Column(
            children: [
              _buildAdvantageRow(
                icon: Icons.psychology_rounded,
                title: 'Daily Practice Problems (DPP)',
                description: 'Topic-wise graded questions with video solutions.',
              ),
              const Divider(height: 12),
              _buildAdvantageRow(
                icon: Icons.contact_support_rounded,
                title: '1-on-1 Doubt Counters',
                description: 'Live mentor support for concepts & numericals.',
              ),
              const Divider(height: 12),
              _buildAdvantageRow(
                icon: Icons.analytics_rounded,
                title: 'All-India Test Series',
                description: 'Benchmark preparation on exact NTA patterns.',
              ),
            ],
          ),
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

  Widget _buildAdvantageRow({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: const Color(0xFF0284C7).withValues(alpha: 0.12),
            borderRadius: AppRadii.smAll,
          ),
          child: Icon(icon, size: 14, color: const Color(0xFF0284C7)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.caption.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.caption.copyWith(
                  fontSize: 10.5,
                  color: context.palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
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
                  final allVideos = item.lectures
                      .where((l) => l.videoUrl?.trim().isNotEmpty ?? false)
                      .map((l) => _toVideoModel(item, l))
                      .toList();
                  VideoPlayerModal.show(
                    context,
                    video: _toVideoModel(item, lec),
                    relatedVideos: allVideos,
                  );
                }
              },
            ),
          ),
        );
      }).toList(),
    );
  }

  EducationalVideoModel _toVideoModel(ClassModel item, LectureModel lec) {
    return EducationalVideoModel(
      id: lec.id,
      title: lec.title.trim().isEmpty ? item.title : lec.title,
      description: item.subtitle.isNotEmpty ? item.subtitle : item.description,
      category: item.category,
      subject: item.category,
      instructorName: item.educator.isKnown ? item.educator.name : 'Roots Classes',
      duration: lec.durationMinutes > 0 ? '${lec.durationMinutes} min' : 'Recorded',
      durationSeconds: lec.durationMinutes * 60,
      thumbnailUrl: item.bannerUrl,
      videoUrl: lec.videoUrl,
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
