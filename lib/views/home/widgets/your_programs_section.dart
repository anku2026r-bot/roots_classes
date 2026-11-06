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
const double _programCardHeight = 468;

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
            : (isTablet ? AppSpace.xl : AppSpace.lg),
        vertical: AppSpace.xl,
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  eyebrow: 'YOUR PROGRAMS',
                  title: 'Comprehensive Batches & Programs',
                  subtitle:
                      'Curated curriculum designed by India’s top coaching mentors.',
                  actionLabel: onViewAllPressed != null ? 'View All' : null,
                  onAction: onViewAllPressed,
                ),

                const SizedBox(height: AppSpace.lg),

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
                          labelStyle: isSelected
                              ? context.label.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                )
                              : context.label.copyWith(fontWeight: FontWeight.w500),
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

                const SizedBox(height: AppSpace.lg),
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
    final crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 1);

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: AppSpace.lg,
        mainAxisSpacing: AppSpace.lg,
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
                height: 130,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: categoryStyle.linearGradient,
                ),
                child: Stack(
                  children: [
                    // Decorative shapes
                    Positioned(
                      right: -20,
                      bottom: -20,
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                        ),
                      ),
                    ),

                    // Category tag & Enrolled badge
                    Positioned(
                      top: AppSpace.md,
                      left: AppSpace.md,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.md,
                          vertical: AppSpace.xs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: AppRadii.smAll,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: Text(
                          program.category.toUpperCase(),
                          style: context.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),

                    if (program.isEnrolled)
                      Positioned(
                        top: AppSpace.md,
                        right: AppSpace.md,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.md,
                            vertical: AppSpace.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            borderRadius: AppRadii.smAll,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 12),
                              const SizedBox(width: AppSpace.xs),
                              Text(
                                'ENROLLED',
                                style: context.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Center icon/graphic
                    Center(
                      child: Icon(
                        categoryStyle.icon,
                        color: Colors.white.withValues(alpha: 0.85),
                        size: 44,
                      ),
                    ),

                    // Rating pill
                    if (hasRating)
                      Positioned(
                        bottom: AppSpace.md,
                        right: AppSpace.md,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: AppSpace.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: AppRadii.smAll,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                              const SizedBox(width: AppSpace.xxs),
                              Text(
                                program.rating.toString(),
                                style: context.caption
                                    .copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black87,
                                    )
                                    .tabular,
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
                  padding: const EdgeInsets.all(AppSpace.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Everything above the rule shares the space that is
                      // left, so a larger system font clips the text rather
                      // than pushing the price row out of the card.
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Program Title
                            Flexible(
                              child: Text(
                                program.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.subtitle,
                              ),
                            ),

                            const SizedBox(height: AppSpace.sm),

                            // Program Short Description
                            Flexible(
                              child: Text(
                                program.subtitle.isNotEmpty
                                    ? program.subtitle
                                    : program.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.bodyMuted,
                              ),
                            ),

                            // Educator info row. Left out entirely when the
                            // server named no educator - this card used to
                            // show an "E" avatar and a lone bullet instead.
                            if (hasEducator) ...[
                              const SizedBox(height: AppSpace.md),
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 13,
                                    backgroundColor: context.palette.primarySoft,
                                    child: Text(
                                      program.educator.name.trim()[0],
                                      style: context.caption.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: context.colors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpace.sm),
                                  Expanded(
                                    child: Text(
                                      hasEducatorExperience
                                          ? '${program.educator.name} • ${program.educator.experience}'
                                          : program.educator.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.caption,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      const Divider(height: AppSpace.lg),

                      // Price & Buttons Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Price
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '₹${program.price.toInt()}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.title
                                      .copyWith(color: context.colors.primary)
                                      .tabular,
                                ),
                                if (program.originalPrice > program.price)
                                  Text(
                                    '₹${program.originalPrice.toInt()}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.caption
                                        .copyWith(
                                          decoration: TextDecoration.lineThrough,
                                        )
                                        .tabular,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),

                          // Action Buttons: "View Details" & "Enroll"
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // View Details Button
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpace.md,
                                        vertical: AppSpace.sm,
                                      ),
                                      minimumSize: const Size(0, 40),
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              ClassDetailScreen(classId: program.id),
                                        ),
                                      );
                                    },
                                    child: const Text('View Details'),
                                  ),

                                  if (!program.isEnrolled && onEnrollPressed != null) ...[
                                    const SizedBox(width: AppSpace.sm),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpace.md,
                                          vertical: AppSpace.sm,
                                        ),
                                        minimumSize: const Size(0, 40),
                                      ),
                                      onPressed: () => onEnrollPressed!(program),
                                      child: const Text('Enroll'),
                                    ),
                                  ],
                                ],
                              ),
                            ),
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
