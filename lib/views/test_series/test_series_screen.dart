import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_constants.dart';
import '../../core/theme/app_tokens.dart';
import '../../controllers/test_series_controller.dart';
import '../../models/test_attempt_model.dart';
import '../../models/test_series_model.dart';
import '../widgets/app_card.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/status_badge.dart';
import 'test_detail_screen.dart';
import 'test_result_screen.dart';
import '../enrollment/course_enrollment_screen.dart';
import '../../core/utils/app_navigator.dart';

class TestSeriesScreen extends StatefulWidget {
  const TestSeriesScreen({super.key});

  @override
  State<TestSeriesScreen> createState() => _TestSeriesScreenState();
}

class _TestSeriesScreenState extends State<TestSeriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TestSeriesController>().fetchTestSeries();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showUnlockDialog(BuildContext context, TestSeriesModel item) {
    AppNavigator.push(context, CourseEnrollmentScreen(testSeriesItem: item));
  }


  @override
  Widget build(BuildContext context) {
    // Read, not watch. This screen stays mounted underneath the exam screen, so
    // a watch here meant the whole header, tab bar and both tab bodies were
    // rebuilt on every notify from a running paper. The header needs three
    // small values; each tab body selects its own below.
    final controller = context.read<TestSeriesController>();
    final selectedCategory = context.select<TestSeriesController, String>(
      (c) => c.selectedCategory,
    );
    final seriesCount = context.select<TestSeriesController, int>(
      (c) => c.testSeriesList.length,
    );
    final attemptsCount = context.select<TestSeriesController, int>(
      (c) => c.userAttempts.length,
    );

    final canPop = Navigator.canPop(context);

    return Scaffold(
      appBar: canPop
          ? AppBar(
              title: const Text('Test Series'),
            )
          : null,
      body: SafeArea(
        top: !canPop,
        bottom: false,
        child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await Future.wait([
            controller.fetchTestSeries(),
            Future.delayed(const Duration(milliseconds: 350)),
          ]);
        },
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.md,
                    AppSpace.md,
                    AppSpace.md,
                    AppSpace.xs,
                  ),
                  child: Column(
                    children: [
                      CustomSearchBar(
                        hintText: 'Search mock tests and exam series...',
                        onChanged: (q) => controller.setSearchQuery(q),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      CategoryFilterBar(
                        categories: ApiConstants.categories,
                        selectedCategory: selectedCategory,
                        onSelected: (cat) => controller.setCategory(cat),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.md,
                    AppSpace.xs,
                    AppSpace.md,
                    AppSpace.xs,
                  ),
                  child: Container(
                    height: 36,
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
                      indicator: BoxDecoration(
                        color: context.colors.primary,
                        borderRadius: AppRadii.smAll,
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: Colors.white,
                      unselectedLabelColor: context.palette.textSecondary,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                      labelStyle: context.caption.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: context.caption.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: [
                        Tab(text: 'Available ($seriesCount)'),
                        Tab(text: 'Attempted ($attemptsCount)'),
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            controller: _tabController,
            children: [
              // Series Catalog
              _buildCatalogTab(),
              // Attempts History
              _buildAttemptsTab(),
            ],
          ),
        ),
      ),
      ),
    );
  }

  /// The catalog list.
  ///
  /// Selects the three things this tab draws from, as a record. A record is
  /// compared field by field with `==`, so the list inside it is compared by
  /// identity - which is both free and the right test here: the controller only
  /// ever replaces `testSeriesList` wholesale, it never mutates it in place, so
  /// a new list object means genuinely new content.
  Widget _buildCatalogTab() {
    return Selector<TestSeriesController,
        ({List<TestSeriesModel> items, bool isLoading, String? error})>(
      selector: (_, c) => (
        items: c.testSeriesList,
        isLoading: c.isLoading,
        error: c.errorMessage,
      ),
      builder: (context, data, _) {
        if (data.isLoading && data.items.isEmpty) {
          return ListView.builder(
            // Pull-to-refresh must still work while the skeletons are up.
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpace.pageGutter),
            itemCount: 4,
            // Every skeleton is exactly 200 tall plus its 16 bottom margin, so
            // the list can lay itself out without measuring each one.
            itemExtent: 216,
            itemBuilder: (_, _) => const SkeletonCard(height: 200),
          );
        }

        if (data.error != null && data.items.isEmpty) {
          return EmptyState(
            icon: Icons.error_outline_rounded,
            title: data.error!,
            isError: true,
            actionLabel: 'Retry',
            onAction: () =>
                context.read<TestSeriesController>().fetchTestSeries(),
          );
        }

        if (data.items.isEmpty) {
          return const EmptyState(
            icon: Icons.assignment_outlined,
            title: 'No test series found.',
          );
        }

        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          // Keep about one card's worth of list built either side of the
          // viewport, so a flick does not build cards mid-scroll.
          cacheExtent: 600,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.pageGutter,
            AppSpace.lg,
            AppSpace.pageGutter,
            AppSpace.xl,
          ),
          itemCount: data.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.lg),
          itemBuilder: (context, index) {
            final item = data.items[index];
            return _buildTestSeriesCard(context, item);
          },
        );
      },
    );
  }

  Widget _buildTestSeriesCard(BuildContext context, TestSeriesModel item) {
    final canAccess = item.canAccess;

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TestDetailScreen(testSeriesId: item.id)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              StatusBadge(label: item.category, type: BadgeType.category),
              if (item.isPurchased)
                const StatusBadge(label: 'Purchased', type: BadgeType.purchased)
              else if (item.isFree)
                const StatusBadge(label: 'Free Access', type: BadgeType.free)
              else
                StatusBadge(label: 'Locked', type: BadgeType.locked),
            ],
          ),
          const SizedBox(height: AppSpace.sm),

          // Title - only when the server named the series.
          if (item.title.trim().isNotEmpty) ...[
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.label.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
          ],

          // Description - only when there is one.
          if (item.description.trim().isNotEmpty) ...[
            Text(
              item.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.caption.copyWith(
                color: context.palette.textSecondary,
              ),
            ),
          ],

          // Exam metrics pills.
          ..._buildMetricPillsBlock(item),

          const Divider(height: AppSpace.md),

          // Price and CTA
          AppCardFooter(
            isFree: item.isFree,
            price: item.price,
            subtitle: 'Full Access Package',
            actionLabel: canAccess ? 'View Tests' : 'Unlock Series',
            actionColor: canAccess ? AppColors.primary : AppColors.accent,
            onAction: () {
              if (canAccess) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TestDetailScreen(testSeriesId: item.id),
                  ),
                );
              } else {
                _showUnlockDialog(context, item);
              }
            },
          ),
        ],
      ),
    );
  }

  /// The metric pills, plus the gap above them. Each pill needs its own figure
  /// from the server; 0 means it was not sent. Nothing at all when none were.
  List<Widget> _buildMetricPillsBlock(TestSeriesModel item) {
    final pills = <Widget>[
      if (item.numberOfTests > 0)
        AppMetaChip(
          icon: Icons.assignment_outlined,
          label: '${item.numberOfTests} Tests',
          color: AppColors.primary,
        ),
      if (item.totalQuestions > 0)
        AppMetaChip(
          icon: Icons.help_outline_rounded,
          label: '${item.totalQuestions} Qs',
          color: AppColors.primary,
        ),
      if (item.durationMinutes > 0)
        AppMetaChip(
          icon: Icons.timer_outlined,
          label: '${item.durationMinutes}m',
          color: AppColors.primary,
        ),
      if (item.totalMarks > 0)
        AppMetaChip(
          icon: Icons.star_outline_rounded,
          label: '${item.totalMarks} Marks',
          color: AppColors.primary,
        ),
      if (item.negativeMarking > 0)
        AppMetaChip(
          icon: Icons.remove_circle_outline_rounded,
          label: '-${item.negativeMarking} Neg',
          color: AppColors.primary,
        ),
    ];
    if (pills.isEmpty) return const [];

    return [
      const SizedBox(height: AppSpace.sm),
      Wrap(
        spacing: 6,
        runSpacing: AppSpace.xs,
        children: pills,
      ),
    ];
  }

  /// The attempt history list.
  ///
  /// Selector compares a bare list element by element, which is fine for a
  /// handful of attempts and errs on the safe side: a refetch that hands back
  /// new objects rebuilds, and a notify from a running exam does not.
  Widget _buildAttemptsTab() {
    return Selector<TestSeriesController, List<TestResultModel>>(
      selector: (_, c) => c.userAttempts,
      builder: (context, attempts, _) {
        if (attempts.isEmpty) {
          // An empty history can mean the fetch failed, so tell the two apart
          // here instead of always saying "no tests attempted yet". This inner
          // Selector is only built on the empty path, so the narrow selector
          // above still applies whenever there are attempts to draw.
          return Selector<TestSeriesController, (bool, String?)>(
            selector: (_, c) => (c.isLoading, c.errorMessage),
            builder: (context, state, _) {
              final (isLoading, errorMessage) = state;

              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (errorMessage != null) {
                return EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: errorMessage,
                  isError: true,
                  actionLabel: 'Retry',
                  onAction: () =>
                      context.read<TestSeriesController>().fetchTestSeries(),
                );
              }
              return const EmptyState(
                icon: Icons.history_edu_outlined,
                title: 'No tests attempted yet.',
                message:
                    'Start any test in the catalog to see your score and the solutions.',
              );
            },
          );
        }

        return ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          cacheExtent: 600,
          padding: const EdgeInsets.all(AppSpace.pageGutter),
          itemCount: attempts.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
          itemBuilder: (context, index) {
            final attempt = attempts[index];
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          attempt.testTitle,
                          style: context.body
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.sm,
                          vertical: AppSpace.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: AppRadii.smAll,
                        ),
                        child: Text(
                          'Score: ${attempt.totalScore.toInt()} / ${attempt.maxMarks}',
                          style: context.caption
                              .copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.success,
                              )
                              .tabular,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Accuracy: ${attempt.accuracyPercentage}%',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.label
                              .copyWith(color: context.palette.textSecondary)
                              .tabular,
                        ),
                      ),
                      // The All-India Rank only when the server actually
                      // ranked this attempt. A rank of 0 used to read
                      // "AIR Rank: #0 (Top 100.0%)".
                      if (attempt.rank > 0) ...[
                        const SizedBox(width: AppSpace.sm),
                        Flexible(
                          child: Text(
                            'AIR Rank: #${attempt.rank} (Top ${(100 - attempt.percentile).toStringAsFixed(1)}%)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: context.label
                                .copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                )
                                .tabular,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpace.md),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TestResultScreen(result: attempt),
                          ),
                        );
                      },
                      child: const Text('View Detailed Solutions & Analytics'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
