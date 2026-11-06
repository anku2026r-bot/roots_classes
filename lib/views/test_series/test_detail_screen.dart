import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../controllers/test_series_controller.dart';
import '../../models/test_series_model.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_badge.dart';
import 'test_instructions_screen.dart';
import '../../core/utils/app_navigator.dart';

class TestDetailScreen extends StatelessWidget {
  final String testSeriesId;

  const TestDetailScreen({super.key, required this.testSeriesId});

  TestSeriesModel? _findSeries(TestSeriesController controller) {
    for (final t in controller.testSeriesList) {
      if (t.id == testSeriesId) return t;
    }
    // Null, not "whichever series happens to be first". Falling back to the
    // first one showed another series' tests, price and marks under the
    // heading of the one the student tapped.
    return null;
  }

  void _confirmStartTest(BuildContext context, TestItemModel test) {
    AppNavigator.push(context, TestInstructionsScreen(test: test));
  }

  /// "75 Questions • 180 mins • 300 Marks", built only from the figures the
  /// server sent. Empty when it sent none of the three.
  String _testMeta(TestItemModel test) {
    return [
      if (test.totalQuestions > 0) '${test.totalQuestions} Questions',
      if (test.durationMinutes > 0) '${test.durationMinutes} mins',
      if (test.totalMarks > 0) '${test.totalMarks} Marks',
    ].join(' • ');
  }


  @override
  Widget build(BuildContext context) {
    final controller = context.read<TestSeriesController>();
    // Only the one series this screen shows, not the whole controller.
    //
    // This screen stays mounted underneath the instructions and exam screens,
    // so a watch here rebuilt all 230 lines of it on every answer tap in a
    // running paper. TestSeriesModel has no custom ==, so the comparison is by
    // identity: a refetch builds new model objects and does rebuild, while a
    // notify from the exam leaves the same object and does not.
    final series = context.select<TestSeriesController, TestSeriesModel?>(
      _findSeries,
    );

    if (series == null) {
      // Still loading, failed to load, or genuinely gone - told apart rather
      // than left as a spinner that never finishes. The Selector is only built
      // on this path, so the narrow select above is unaffected.
      return Scaffold(
        appBar: AppBar(title: Text('Test Series', style: context.subtitle)),
        body: Selector<TestSeriesController, (bool, String?)>(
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
                onAction: () => controller.fetchTestSeries(),
              );
            }
            return EmptyState(
              icon: Icons.assignment_outlined,
              title: 'This test series is no longer available',
              message: 'It may have been removed from the catalogue.',
              actionLabel: 'Reload Series',
              onAction: () => controller.fetchTestSeries(),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          // A generic heading when the server sent no name, rather than a
          // blank app bar.
          series.title.trim().isEmpty ? 'Test Series' : series.title,
          style: context.subtitle,
        ),
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Refresh Test Series',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Refreshing tests...'),
                  duration: Duration(milliseconds: 600),
                ),
              );
              await Future.wait([
                controller.fetchTestSeries(),
                Future.delayed(const Duration(milliseconds: 350)),
              ]);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await Future.wait([
            controller.fetchTestSeries(),
            Future.delayed(const Duration(milliseconds: 350)),
          ]);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpace.pageGutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Series Banner Card
              Container(
                padding: const EdgeInsets.all(AppSpace.xl),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: AppRadii.xlAll,
                  boxShadow: AppShadows.raised(context.isDark),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    StatusBadge(label: series.category, type: BadgeType.category),
                    // Name and description only when the server sent them.
                    if (series.title.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpace.sm),
                      Text(
                        series.title,
                        style: context.subtitle.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                    if (series.description.trim().isNotEmpty) ...[
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        series.description,
                        style: context.label.copyWith(
                          fontWeight: FontWeight.w400,
                          color: Colors.white.withValues(alpha: 0.85),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),

              // Tests in Bundle Title
              Text(
                'Tests Included in Series (${series.tests.length})',
                style: context.subtitle,
              ),
              const SizedBox(height: AppSpace.md),

              // List of Tests
              if (series.tests.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpace.xl),
                    child: Text(
                      'No tests scheduled yet in this bundle.',
                      textAlign: TextAlign.center,
                      style: context.bodyMuted,
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: series.tests.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
                  itemBuilder: (context, index) {
                    final test = series.tests[index];
                    final canTake = test.isFree || series.canAccess;

                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                child: Text(
                                  '${index + 1}',
                                  style: context.body
                                      .copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      )
                                      .tabular,
                                ),
                              ),
                              const SizedBox(width: AppSpace.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // No blank title line when the paper was
                                    // sent without a name.
                                    if (test.title.trim().isNotEmpty)
                                      Text(
                                        test.title,
                                        style: context.body.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    // Questions, minutes and marks, only the
                                    // ones the server actually gave. A 0 means
                                    // we were not told, so that part is left
                                    // out instead of reading "0 Marks".
                                    if (_testMeta(test).isNotEmpty) ...[
                                      if (test.title.trim().isNotEmpty)
                                        const SizedBox(height: AppSpace.xxs),
                                      Text(
                                        _testMeta(test),
                                        style: context.caption.tabular,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: AppSpace.xl),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              if (test.isFree)
                                const StatusBadge(label: 'Free Test', type: BadgeType.free)
                              else
                                const StatusBadge(label: 'Premium', type: BadgeType.locked),
                              const SizedBox(width: AppSpace.sm),
                              Flexible(
                                child: ElevatedButton.icon(
                                  onPressed: canTake
                                      ? () => _confirmStartTest(context, test)
                                      : () {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(
                                              content: Text('Please unlock the test series first.'),
                                            ),
                                          );
                                        },
                                  icon: Icon(
                                    canTake ? Icons.play_arrow_rounded : Icons.lock_outline_rounded,
                                    size: 16,
                                  ),
                                  label: Text(canTake ? 'Start Test' : 'Locked'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: canTake
                                        ? AppColors.primary
                                        : context.palette.textSecondary,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: AppRadii.smAll,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
