import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/classes_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../models/class_model.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/course_card.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_loader.dart';

/// The Classes tab: every course, with search and categories.
class ClassesScreen extends StatelessWidget {
  const ClassesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<ClassesController>();
    final (courses, categories, category, isLoading, error, query) =
        context.select<ClassesController,
            (List<ClassModel>, List<String>, String, bool, String?, String)>(
      (c) => (
        c.visibleClasses,
        c.categories,
        c.selectedCategory,
        c.isLoading,
        c.errorMessage,
        c.searchQuery,
      ),
    );

    final Widget body;
    if (courses.isNotEmpty) {
      body = SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.xs,
          AppSpace.lg,
          AppSpace.xl,
        ),
        sliver: SliverList.separated(
          itemCount: courses.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
          itemBuilder: (_, i) => CourseRow(course: courses[i], showAction: true),
        ),
      );
    } else if (isLoading) {
      body = SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
        sliver: SliverList.separated(
          itemCount: 6,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
          itemBuilder: (_, _) => const SkeletonRow(leading: Size(136, 77)),
        ),
      );
    } else {
      final isFiltered =
          query.isNotEmpty || category != ClassesController.allCategories;
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: error != null
            ? EmptyState(
                icon: Icons.cloud_off_rounded,
                title: error,
                isError: true,
                actionLabel: 'Try again',
                onAction: controller.fetchClasses,
              )
            : EmptyState(
                icon: Icons.school_outlined,
                title: isFiltered ? 'No matching courses' : 'No courses yet',
                message: isFiltered
                    ? 'Try another word or category.'
                    : 'New courses will appear here.',
              ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.fetchClasses,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: CustomSearchBar(
                hintText: 'Search courses',
                onChanged: controller.setSearchQuery,
              ),
            ),
          ),
          if (categories.length > 2)
            SliverPadding(
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              sliver: SliverToBoxAdapter(
                child: CategoryFilterBar(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                  categories: categories,
                  selectedCategory: category,
                  onSelected: controller.setCategory,
                ),
              ),
            ),
          body,
        ],
      ),
    );
  }
}
