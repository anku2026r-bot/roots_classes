import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/test_series_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/test_series_model.dart';
import '../widgets/app_card.dart';
import '../widgets/empty_state.dart';
import 'test_instructions_screen.dart';

/// A test series.
///
/// Nearly every series holds a single paper. That one opens straight on its own
/// start page; a list of one, with a second page behind it, was only an extra
/// tap. A series with several papers lists them.
class TestDetailScreen extends StatelessWidget {
  final String testSeriesId;

  const TestDetailScreen({super.key, required this.testSeriesId});

  TestSeriesModel? _findSeries(TestSeriesController controller) {
    for (final t in controller.testSeriesList) {
      if (t.id == testSeriesId) return t;
    }
    // Null, not "whichever series happens to be first": that showed another
    // series' tests under the heading of the one the student tapped.
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Only the one series this screen shows, not the whole controller. It stays
    // mounted under the exam, so a watch would rebuild it on every answer tap.
    final series = context.select<TestSeriesController, TestSeriesModel?>(
      _findSeries,
    );

    if (series == null) return const _MissingSeries();

    if (series.tests.length == 1) {
      return TestInstructionsScreen(test: series.tests.first, series: series);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Test series')),
      body: RefreshIndicator(
        onRefresh: context.read<TestSeriesController>().fetchTestSeries,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            TestHeading(series: series, title: series.title),
            const SizedBox(height: AppSpace.xl),
            Text(
              'Tests (${series.tests.length})',
              style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.md),
            if (series.tests.isEmpty)
              Text(
                'No tests have been added to this series yet.',
                style: context.bodyMuted,
              ),
            for (final (i, test) in series.tests.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpace.md),
              _PaperRow(
                number: i + 1,
                test: test,
                onTap: () => AppNavigator.push(
                  context,
                  TestInstructionsScreen(test: test, series: series),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PaperRow extends StatelessWidget {
  final int number;
  final TestItemModel test;
  final VoidCallback onTap;

  const _PaperRow({
    required this.number,
    required this.test,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Only the figures the server sent: a 0 means we were not told.
    final facts = [
      if (test.totalQuestions > 0) '${test.totalQuestions} questions',
      if (test.durationMinutes > 0) '${test.durationMinutes} min',
      if (test.totalMarks > 0) '${test.totalMarks} marks',
    ].join('  •  ');

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      radius: AppRadii.lg,
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: context.palette.primarySoft,
            child: Text(
              '$number',
              style: context.label
                  .copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.colors.primary,
                  )
                  .tabular,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  test.title.trim().isEmpty ? 'Test $number' : test.title,
                  style: context.label.copyWith(fontWeight: FontWeight.w700),
                ),
                if (facts.isNotEmpty)
                  Text(facts, style: context.caption.tabular),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: context.palette.textSecondary,
          ),
        ],
      ),
    );
  }
}

/// Still loading, failed to load, or gone - told apart rather than left as a
/// spinner that never finishes.
class _MissingSeries extends StatelessWidget {
  const _MissingSeries();

  @override
  Widget build(BuildContext context) {
    final controller = context.read<TestSeriesController>();
    return Scaffold(
      appBar: AppBar(title: const Text('Test')),
      body: Selector<TestSeriesController, (bool, String?)>(
        selector: (_, c) => (c.isLoading, c.errorMessage),
        builder: (context, state, _) {
          final (isLoading, errorMessage) = state;
          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return EmptyState(
            icon: errorMessage != null
                ? Icons.error_outline_rounded
                : Icons.assignment_outlined,
            title: errorMessage ?? 'This test is no longer available',
            isError: errorMessage != null,
            actionLabel: 'Try again',
            onAction: controller.fetchTestSeries,
          );
        },
      ),
    );
  }
}

/// Category, name and description, at the top of a test's page.
class TestHeading extends StatelessWidget {
  final TestSeriesModel? series;
  final String title;

  const TestHeading({super.key, this.series, required this.title});

  @override
  Widget build(BuildContext context) {
    final category = series?.category.trim() ?? '';
    final description = series?.description.trim() ?? '';
    final isFree = series?.isFree ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.xs,
          children: [
            if (category.isNotEmpty) AppBadge(label: category),
            if (isFree)
              const AppBadge(label: 'Free', color: AppColors.success),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Text(
          title.trim().isEmpty ? 'Test' : title,
          style: context.headline.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (description.isNotEmpty) ...[
          const SizedBox(height: AppSpace.sm),
          Text(
            description,
            style: context.bodyMuted.copyWith(fontSize: 13.5),
          ),
        ],
      ],
    );
  }
}
