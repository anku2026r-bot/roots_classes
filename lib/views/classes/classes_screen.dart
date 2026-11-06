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

    return Scaffold(
      body: RefreshIndicator(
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
                    AppSpace.pageGutter,
                    AppSpace.lg,
                    AppSpace.pageGutter,
                    AppSpace.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Search Bar
                      CustomSearchBar(
                        hintText: 'Search classes, batches, or educators...',
                        onChanged: (q) => controller.setSearchQuery(q),
                      ),
                      const SizedBox(height: AppSpace.md),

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
                    (_, _) => const SkeletonCard(height: _skeletonHeight),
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
    );
  }

  Widget _buildClassCard(BuildContext context, ClassModel item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ClassDetailScreen(classId: item.id)),
          );
        },
        child: ClipRRect(
          borderRadius: AppRadii.lgAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCardThumbnailBanner(item),
              Padding(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Badges Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StatusBadge(
                          label: item.category,
                          type: BadgeType.category,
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
                          // A rating of 0 and a student count of 0 mean the
                          // server did not send them. A brand-new course shows
                          // no stars at all rather than "0.0 (0+)".
                          _buildRatingRow(context, item),
                      ],
                    ),
                    const SizedBox(height: AppSpace.md),

                    // Title
                    Text(item.title, style: context.subtitle),
                    const SizedBox(height: AppSpace.xs),

                    // Subtitle
                    Text(
                      item.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.bodyMuted,
                    ),
                    const SizedBox(height: AppSpace.md),

                    // Educator Info. The whole block goes when the server did
                    // not name an educator - no placeholder avatar, no blank
                    // name line.
                    if (item.educator.isKnown) ...[
                      _buildEducatorRow(context, item.educator),
                      const SizedBox(height: AppSpace.md),
                    ],

                    // Deliverables Pills (Live classes, recorded, materials).
                    // Each pill appears only when its count came back from the
                    // server; a count of 0 means "not provided", so the pill is
                    // dropped rather than claiming "0 Live Classes".
                    ..._buildFeaturePillsBlock(context, item),

                    const Divider(height: AppSpace.xl),

                    // Price & Action Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Price Tag
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(item.validity, style: context.caption),
                              Row(
                                children: [
                                  Text(
                                    item.isFree
                                        ? 'FREE'
                                        : '₹${item.price.toInt()}',
                                    style: context.subtitle
                                        .copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: item.isFree
                                              ? AppColors.success
                                              : AppColors.primary,
                                        )
                                        .tabular,
                                  ),
                                  if (!item.isFree &&
                                      item.originalPrice > item.price) ...[
                                    const SizedBox(width: AppSpace.sm),
                                    Text(
                                      '₹${item.originalPrice.toInt()}',
                                      style: context.caption
                                          .copyWith(
                                            decoration:
                                                TextDecoration.lineThrough,
                                          )
                                          .tabular,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),

                        // Button
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              onPressed: () {
                                if (item.isEnrolled) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => ClassDetailScreen(
                                            classId: item.id)),
                                  );
                                } else {
                                  _showEnrollDialog(context, item);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: item.isEnrolled
                                    ? AppColors.accent
                                    : AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpace.xl,
                                  vertical: AppSpace.md,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: AppRadii.mdAll,
                                ),
                              ),
                              child: Text(
                                item.isEnrolled
                                    ? 'Access Batch'
                                    : (item.isFree
                                        ? 'Enroll Free'
                                        : 'Buy Batch'),
                              ),
                            ),
                          ),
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
          radius: 16,
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: Text(
            educator.name[0],
            style: context.label.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                educator.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.label,
              ),
              if (meta.isNotEmpty)
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.caption,
                ),
            ],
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
        _buildFeaturePill(context, Icons.videocam_rounded,
            '${item.liveClassesCount} Live Classes'),
      if (item.recordedLecturesCount > 0)
        _buildFeaturePill(context, Icons.play_circle_outline_rounded,
            '${item.recordedLecturesCount} Lectures'),
      if (item.studyMaterialsCount > 0)
        _buildFeaturePill(context, Icons.description_outlined,
            '${item.studyMaterialsCount} Notes'),
      if (item.testSeriesCount > 0)
        _buildFeaturePill(
            context, Icons.quiz_outlined, '${item.testSeriesCount} Tests'),
    ];
    if (pills.isEmpty) return const [];

    return [
      Wrap(
        spacing: AppSpace.sm,
        runSpacing: AppSpace.xs,
        children: pills,
      ),
    ];
  }

  Widget _buildFeaturePill(BuildContext context, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: context.palette.inputFill,
        borderRadius: AppRadii.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primary),
          const SizedBox(width: AppSpace.xs),
          Text(text, style: context.caption),
        ],
      ),
    );
  }

  Widget _buildCardThumbnailBanner(ClassModel item) {
    final style = CategoryStyle.of(item.category);
    return Container(
      height: 115,
      width: double.infinity,
      decoration: BoxDecoration(gradient: style.linearGradient),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (item.bannerUrl != null && item.bannerUrl!.isNotEmpty)
            Image.network(
              item.bannerUrl!,
              fit: BoxFit.cover,
              // Roughly 2x the card width on a phone, so a large banner is
              // not decoded at full size into memory.
              cacheWidth: 760,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return const SizedBox.shrink();
              },
              errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
            ),
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(
              style.icon,
              size: 110,
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
          Positioned(
            top: AppSpace.sm,
            left: AppSpace.md,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.sm,
                vertical: AppSpace.xs,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: AppRadii.smAll,
              ),
              child: Text(
                item.category.toUpperCase(),
                style: context.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
          // The live-class overlay only when the server gave a count.
          if (item.liveClassesCount > 0)
            Positioned(
              right: AppSpace.md,
              bottom: AppSpace.sm,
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
                  children: [
                    const Icon(Icons.videocam_rounded, size: 12, color: Colors.white70),
                    const SizedBox(width: AppSpace.xs),
                    Text(
                      '${item.liveClassesCount}+ Live',
                      style: context.caption
                          .copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          )
                          .tabular,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
