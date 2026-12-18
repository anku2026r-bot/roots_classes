import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_constants.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/category_style.dart';
import '../../controllers/classes_controller.dart';
import '../../models/class_model.dart';
import '../widgets/app_card.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/status_badge.dart';
import 'class_detail_screen.dart';
import '../enrollment/course_enrollment_screen.dart';
import '../../core/utils/app_navigator.dart';

class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  /// The loading placeholder's own height, and that height plus the 16pt
  /// bottom margin SkeletonCard carries - the row pitch of the skeleton list.
  static const double _skeletonHeight = 210;
  static const double _skeletonExtent = _skeletonHeight + AppSpace.lg;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClassesController>().fetchClasses();
    });
  }

  void _showEnrollDialog(BuildContext context, ClassModel classItem) {
    AppNavigator.push(context, CourseEnrollmentScreen(classItem: classItem));
  }


  @override
  Widget build(BuildContext context) {
    // Methods only - no subscription. The four values the screen actually
    // displays are selected below, so a notify that changes none of them (an
    // enrolment call toggling isLoading twice, say) no longer rebuilds the page.
    final controller = context.read<ClassesController>();

    final (isLoading, errorMessage, classes, selectedCategory) = context
        .select<ClassesController, (bool, String?, List<ClassModel>, String)>(
      (c) => (c.isLoading, c.errorMessage, c.classes, c.selectedCategory),
    );

    final canPop = Navigator.canPop(context);

    return Scaffold(
      appBar: canPop
          ? AppBar(
              title: const Text('Classes & Batches'),
            )
          : null,
      body: SafeArea(
        top: !canPop,
        bottom: false,
        child: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            controller.fetchClasses(),
            Future.delayed(const Duration(milliseconds: 350)),
          ]);
        },
        color: AppColors.primary,
        child: CustomScrollView(
          // Build the next card or so before it scrolls into view. The default
          // 250px is less than one card, so a fast flick hit blank space.
          cacheExtent: 600,
          slivers: [
            // Header Bar & Search Filter
            SliverToBoxAdapter(
              // The search field and the chips depend on the selected category
              // and nothing else, so Selector hands back the same subtree
              // untouched when only the results change.
              child: Selector<ClassesController, String>(
                selector: (_, c) => c.selectedCategory,
                builder: (context, category, _) => Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.md,
                    AppSpace.md,
                    AppSpace.md,
                    AppSpace.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search Bar
                      CustomSearchBar(
                        hintText: 'Search classes, batches, or educators...',
                        onChanged: (q) => controller.setSearchQuery(q),
                      ),
                      const SizedBox(height: AppSpace.sm),

                      // Category Chips Bar
                      CategoryFilterBar(
                        categories: ApiConstants.categories,
                        selectedCategory: category,
                        onSelected: (cat) => controller.setCategory(cat),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Content Body
            if (isLoading && classes.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.pageGutter,
                ),
                // Every skeleton is exactly 210 tall plus its 16 bottom
                // margin, so the sliver can skip measuring them.
                sliver: SliverFixedExtentList(
                  itemExtent: _skeletonExtent,
                  delegate: SliverChildBuilderDelegate(
                    (_, _) => const SkeletonCard(
                      height: _skeletonHeight,
                      margin: EdgeInsets.only(bottom: AppSpace.lg),
                    ),
                    childCount: 4,
                  ),
                ),
              )
            else if (errorMessage != null && classes.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: errorMessage,
                  isError: true,
                  actionLabel: 'Retry Connection',
                  onAction: () => controller.fetchClasses(),
                ),
              )
            else if (classes.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.school_outlined,
                  title:
                      'No classes found for "$selectedCategory"',
                  message:
                      'Try clearing your search query or choosing another category.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.pageGutter,
                  AppSpace.xs,
                  AppSpace.pageGutter,
                  AppSpace.xl,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = classes[index];
                      return _buildClassCard(context, item);
                    },
                    childCount: classes.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildClassCard(BuildContext context, ClassModel item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ClassDetailScreen(classId: item.id)),
          );
        },
        child: ClipRRect(
          borderRadius: AppRadii.mdAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardThumbnailBanner(context, item),
              Padding(
                padding: const EdgeInsets.all(AppSpace.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.label.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),

                    // Subtitle
                    Text(
                      item.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.caption.copyWith(
                        fontSize: 11,
                        color: context.palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Educator Info (1-line compact)
                    if (item.educator.isKnown) ...[
                      _buildEducatorRow(context, item.educator),
                      const SizedBox(height: 6),
                    ],

                    // Deliverables Pills
                    ..._buildFeaturePillsBlock(context, item),

                    const Divider(height: AppSpace.md),

                    // Price & Action Button
                    AppCardFooter(
                      isFree: item.isFree,
                      price: item.price,
                      originalPrice: item.originalPrice,
                      subtitle: item.validity,
                      actionLabel: item.isEnrolled
                          ? 'Access Batch'
                          : (item.isFree ? 'Enroll Free' : 'Buy Batch'),
                      actionColor: item.isEnrolled
                          ? AppColors.accent
                          : AppColors.primary,
                      onAction: () {
                        if (item.isEnrolled) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClassDetailScreen(classId: item.id),
                            ),
                          );
                        } else {
                          _showEnrollDialog(context, item);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The star rating and the student count, each shown only if the server
  /// actually sent it. Returns an empty box when neither is known, so the
  /// badge row above simply has nothing on its right.
  Widget _buildRatingRow(BuildContext context, ClassModel item) {
    final bool hasRating = item.rating > 0;
    final bool hasStudents = item.totalStudents > 0;
    if (!hasRating && !hasStudents) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasRating) ...[
          Icon(Icons.star_rounded, size: 16, color: Colors.amber.shade600),
          const SizedBox(width: AppSpace.xs),
          Text(
            item.rating.toString(),
            style:
                context.caption.copyWith(fontWeight: FontWeight.w600).tabular,
          ),
        ],
        if (hasRating && hasStudents) const SizedBox(width: AppSpace.xs),
        if (hasStudents)
          Text(
            hasRating ? '(${item.totalStudents}+)' : '${item.totalStudents}+ students',
            style: context.caption.copyWith(fontWeight: FontWeight.w600).tabular,
          ),
      ],
    );
  }

  /// The educator strip. Only called when `educator.isKnown`, so the name is
  /// real; the subject and experience line is built from whichever of the two
  /// the server sent.
  Widget _buildEducatorRow(BuildContext context, EducatorModel educator) {
    final meta = [
      if (educator.subject.trim().isNotEmpty) educator.subject,
      if (educator.experience.trim().isNotEmpty) educator.experience,
    ].join(' • ');

    return Row(
      children: [
        CircleAvatar(
          radius: 10,
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: Text(
            educator.name[0],
            style: context.caption.copyWith(
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            meta.isNotEmpty ? '${educator.name} • $meta' : educator.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.caption.copyWith(
              fontSize: 11,
              color: context.palette.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  /// The content pills plus the gap under them, or nothing at all when the
  /// server sent no counts.
  List<Widget> _buildFeaturePillsBlock(BuildContext context, ClassModel item) {
    final pills = <Widget>[
      if (item.liveClassesCount > 0)
        AppMetaChip(
          icon: Icons.videocam_rounded,
          label: '${item.liveClassesCount} Live',
          color: AppColors.primary,
        ),
      if (item.recordedLecturesCount > 0)
        AppMetaChip(
          icon: Icons.play_circle_outline_rounded,
          label: '${item.recordedLecturesCount} Lectures',
          color: AppColors.primary,
        ),
      if (item.studyMaterialsCount > 0)
        AppMetaChip(
          icon: Icons.description_outlined,
          label: '${item.studyMaterialsCount} Notes',
          color: AppColors.primary,
        ),
      if (item.testSeriesCount > 0)
        AppMetaChip(
          icon: Icons.quiz_outlined,
          label: '${item.testSeriesCount} Tests',
          color: AppColors.primary,
        ),
    ];
    if (pills.isEmpty) return const [];

    return [
      Wrap(
        spacing: 6,
        runSpacing: AppSpace.xs,
        children: pills,
      ),
    ];
  }

  Widget _buildCardThumbnailBanner(BuildContext context, ClassModel item) {
    final style = CategoryStyle.of(item.category);
    return Container(
      height: 42,
      width: double.infinity,
      decoration: BoxDecoration(gradient: style.linearGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (item.bannerUrl != null && item.bannerUrl!.isNotEmpty)
            Image.network(
              item.bannerUrl!,
              fit: BoxFit.cover,
              cacheWidth: 760,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const SizedBox.shrink();
              },
              errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
            ),
          Positioned(
            right: -12,
            bottom: -12,
            child: Icon(
              style.icon,
              size: 56,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    borderRadius: AppRadii.smAll,
                  ),
                  child: Text(
                    item.category.toUpperCase(),
                    style: context.caption.copyWith(
                      fontSize: 9.5,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                if (item.isEnrolled)
                  const StatusBadge(
                    label: 'Enrolled',
                    type: BadgeType.enrolled,
                  )
                else if (item.isFree)
                  const StatusBadge(
                    label: 'Free Access',
                    type: BadgeType.free,
                  )
                else
                  _buildRatingRow(context, item),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
