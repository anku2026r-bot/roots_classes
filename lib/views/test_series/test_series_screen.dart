import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/test_series_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../models/test_series_model.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/test_card.dart';

/// The Tests tab: every test, with search and categories. Results are on the
/// test's own card and under My Learning.
class TestSeriesScreen extends StatelessWidget {
  const TestSeriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Selected, not watched: this tab stays mounted under a running exam.
    final controller = context.read<TestSeriesController>();
    final (tests, categories, category, isLoading, error, query) =
        context.select<TestSeriesController,
            (List<TestSeriesModel>, List<String>, String, bool, String?, String)>(
      (c) => (
        c.visibleTests,
        c.categories,
        c.selectedCategory,
        c.isLoading,
        c.errorMessage,
        c.searchQuery,
      ),
    );

    final Widget body;
    if (tests.isNotEmpty || isLoading) {
      final isSkeleton = tests.isEmpty;
      body = SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          AppSpace.xl,
        ),
        sliver: SliverList.separated(
          itemCount: isSkeleton ? 5 : tests.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
          itemBuilder: (_, i) => isSkeleton
              ? const SkeletonRow()
              : TestCard(test: tests[i]),
        ),
      );
    } else {
      final isFiltered =
          query.isNotEmpty || category != TestSeriesController.allCategories;
      body = SliverFillRemaining(
        hasScrollBody: false,
        child: error != null
            ? EmptyState(
                icon: Icons.cloud_off_rounded,
                title: error,
                isError: true,
                actionLabel: 'Try again',
                onAction: controller.fetchTestSeries,
              )
            : EmptyState(
                icon: Icons.assignment_outlined,
                title: isFiltered ? 'No matching tests' : 'No tests yet',
                message: isFiltered
                    ? 'Try another word or category.'
                    : 'New tests will appear here.',
              ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.fetchTestSeries,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: CustomSearchBar(
                hintText: 'Search tests',
                onChanged: controller.setSearchQuery,
              ),
            ),
          ),
          if (categories.length > 2)
            SliverPadding(
              padding: const EdgeInsets.only(bottom: AppSpace.lg),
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
