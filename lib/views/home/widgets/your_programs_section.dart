import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/category_style.dart';
import '../../../models/class_model.dart';
import '../../classes/class_detail_screen.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bouncing_pressable.dart';
import '../../widgets/section_header.dart';
import '../../widgets/skeleton_loader.dart';

/// One height for a program card, the skeleton that stands in for it and the
/// grid cell that holds it, with headroom for a larger system font.
const double _programCardHeight = 146;

/// The programs section.
///
/// This builds a **sliver**, not a box: it belongs in the home page's
/// `CustomScrollView`, where the program cards build only as they come near
/// the screen.
class YourProgramsSection extends StatelessWidget {
  final List<ClassModel> programs;
  final bool isLoading;
  final String? errorMessage;
  final String selectedCategory;
  final Function(String category) onCategoryChanged;
  final VoidCallback onRetry;
  final Function(ClassModel program)? onEnrollPressed;
  final VoidCallback? onViewAllPressed;

  const YourProgramsSection({
    super.key,
    required this.programs,
    required this.isLoading,
    this.errorMessage,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onRetry,
    this.onEnrollPressed,
    this.onViewAllPressed,
  });

  static const List<String> categories = [
    'All',
    'Foundation (8-10)',
    'Medical (NEET)',
    'Engineering (JEE)',
    'Board Booster',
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
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Popular Batches',
                  actionLabel: onViewAllPressed != null ? 'See all' : null,
                  onAction: onViewAllPressed,
                ),

                const SizedBox(height: AppSpace.sm),

                // Category Chips Bar
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories.map((cat) {
                      final isSelected = selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpace.sm),
                        child: FilterChip(
                          label: Text(cat),
                          selected: isSelected,
                          showCheckmark: false,
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                          labelStyle: isSelected
                              ? context.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                )
                              : context.caption.copyWith(fontWeight: FontWeight.w500),
                          selectedColor: context.colors.primary,
                          checkmarkColor: Colors.white,
                          side: BorderSide(
                            color: isSelected
                                ? context.colors.primary
                                : context.palette.border,
                          ),
                          onSelected: (_) => onCategoryChanged(cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: AppSpace.sm),
              ],
            ),
          ),

          // Content body: Loading, Error, Empty, or Programs Grid
          if (isLoading)
            _buildLoadingSkeleton(isDesktop: isDesktop, isTablet: isTablet)
          else if (errorMessage != null)
            SliverToBoxAdapter(child: _buildErrorState(context))
          else if (programs.isEmpty)
            SliverToBoxAdapter(child: _buildEmptyState(context))
          else
            _buildProgramsGrid(isDesktop: isDesktop, isTablet: isTablet),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton({required bool isDesktop, required bool isTablet}) {
    final count = isDesktop ? 3 : (isTablet ? 2 : 1);
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: count,
        crossAxisSpacing: AppSpace.lg,
        mainAxisSpacing: AppSpace.lg,
        mainAxisExtent: _programCardHeight,
      ),
      delegate: SliverChildBuilderDelegate(
        (_, _) => const SkeletonCard(height: _programCardHeight),
        childCount: count,
      ),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    // Kept as its own panel rather than an AppCard or EmptyState: the red
    // tint and red border are the error signal, and EmptyState scrolls, which
    // it cannot do inside the home page's own scroll view.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xxl),
      decoration: BoxDecoration(
        color: AppColors.errorLight.withValues(alpha: 0.3),
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, color: AppColors.error, size: 48),
          const SizedBox(height: AppSpace.md),
          Text(
            errorMessage ?? 'Unable to fetch available programs.',
            textAlign: TextAlign.center,
            style: context.label,
          ),
          const SizedBox(height: AppSpace.lg),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh_rounded, size: 16, color: Colors.white),
            label: const Text('Try Again'),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.xxl),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Icon(
              Icons.school_outlined,
              size: 52,
              color: context.palette.textSecondary,
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              'No programs found in "$selectedCategory"',
              textAlign: TextAlign.center,
              style: context.subtitle,
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              'Try selecting "All" or browse other course categories.',
              textAlign: TextAlign.center,
              style: context.bodyMuted,
            ),
            const SizedBox(height: AppSpace.md),
            OutlinedButton(
              onPressed: () => onCategoryChanged('All'),
              child: const Text('Show All Programs'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgramsGrid({
    required bool isDesktop,
    required bool isTablet,
  }) {
    if (!isDesktop && !isTablet) {
      return SliverToBoxAdapter(
        child: SizedBox(
          height: _programCardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: programs.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
            itemBuilder: (context, index) {
              return SizedBox(
                width: 205,
                child: _ProgramCard(
                  program: programs[index],
                  onEnrollPressed: onEnrollPressed,
                ),
              );
            },
          ),
        ),
      );
    }

    final crossAxisCount = isDesktop ? 3 : 2;

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: AppSpace.md,
        mainAxisSpacing: AppSpace.md,
        mainAxisExtent: _programCardHeight,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final program = programs[index];
          return _ProgramCard(
            program: program,
            onEnrollPressed: onEnrollPressed,
          );
        },
        childCount: programs.length,
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  final ClassModel program;
  final Function(ClassModel)? onEnrollPressed;

  const _ProgramCard({
    required this.program,
    this.onEnrollPressed,
  });

  @override
  Widget build(BuildContext context) {
    // One definition of how an exam stream looks, shared with the Classes
    // screen, so the same course cannot look different on two screens.
    final categoryStyle = CategoryStyle.of(program.category);

    // A course the server has not rated carries no rating, and a course with
    // no named educator carries no educator line. A "0.0 ★" pill or a bare
    // "•" next to a price reads like a real figure, so neither is drawn.
    // `totalStudents` and the live-class / lecture / material / test counts
    // are not printed on this card at all, so a 0 cannot leak onto it. The
    // class detail screen is where those appear.
    final hasRating = program.rating > 0;
    final hasEducator = program.educator.isKnown;
    final hasEducatorExperience = program.educator.experience.trim().isNotEmpty;

    return BouncingPressable(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ClassDetailScreen(classId: program.id),
          ),
        );
      },
      lowerBound: 0.97,
      child: AppCard(
        radius: AppRadii.xl,
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: AppRadii.xlAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Program Image / Visual Header Banner
              Container(
                height: 38,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: categoryStyle.linearGradient,
                ),
                child: Stack(
                  children: [
                    if (program.bannerUrl != null && program.bannerUrl!.isNotEmpty)
                      Positioned.fill(
                        child: Image.network(
                          program.bannerUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
                        ),
                      ),
                    // Subtle decorative circle
                    Positioned(
                      right: -12,
                      bottom: -12,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                    ),

                    // Category tag & Enrolled/Rating badge
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.35),
                                  borderRadius: AppRadii.smAll,
                                ),
                                child: Text(
                                  program.category.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.caption.copyWith(
                                    fontSize: 9.5,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                            ),
                            if (program.isEnrolled)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.success,
                                  borderRadius: AppRadii.smAll,
                                ),
                                child: Text(
                                  'ENROLLED',
                                  style: context.caption.copyWith(
                                    fontSize: 9,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            else if (hasRating)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1.5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: AppRadii.smAll,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star_rounded, color: Colors.amber, size: 12),
                                    const SizedBox(width: 2),
                                    Text(
                                      program.rating.toString(),
                                      style: context.caption.copyWith(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              Icon(
                                categoryStyle.icon,
                                color: Colors.white.withValues(alpha: 0.8),
                                size: 18,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Card Body
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.sm,
                    AppSpace.sm,
                    AppSpace.sm,
                    AppSpace.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            program.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.label.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (hasEducator) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 8,
                                  backgroundColor: context.palette.primarySoft,
                                  child: Text(
                                    program.educator.name.trim()[0],
                                    style: context.caption.copyWith(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 9,
                                      color: context.colors.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    hasEducatorExperience
                                        ? '${program.educator.name} • ${program.educator.experience}'
                                        : program.educator.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.caption.copyWith(
                                      fontSize: 10.5,
                                      color: context.palette.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),

                      // Price & Enroll Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  program.price == 0
                                      ? 'FREE'
                                      : '₹${program.price.toInt()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.label.copyWith(
                                    color: program.price == 0
                                        ? AppColors.success
                                        : context.colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (program.originalPrice > program.price) ...[
                                  const SizedBox(width: 4),
                                  Text(
                                    '₹${program.originalPrice.toInt()}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.caption.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (!program.isEnrolled && onEnrollPressed != null)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 0,
                                ),
                                minimumSize: const Size(0, 26),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                textStyle: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onPressed: () => onEnrollPressed!(program),
                              child: const Text('Enroll'),
                            ),
                        ],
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
}
