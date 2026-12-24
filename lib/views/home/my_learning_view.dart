import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/classes_controller.dart';
import '../../controllers/test_series_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../models/class_model.dart';
import '../../models/test_attempt_model.dart';
import '../widgets/course_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/skeleton_loader.dart';
import '../widgets/test_card.dart';

/// The Learning tab: the student's courses and their test results.
class MyLearningView extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const MyLearningView({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final (courses, coursesLoading) =
        context.select<ClassesController, (List<ClassModel>, bool)>(
      (c) => (c.enrolledClasses, c.isLoading && !c.hasLoaded),
    );
    final (results, resultsLoading) =
        context.select<TestSeriesController, (List<TestResultModel>, bool)>(
      (c) => (c.userAttempts, c.isLoading && !c.hasLoaded),
    );

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: 'Courses (${courses.length})'),
              Tab(text: 'Test results (${results.length})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _List(
                  isLoading: coursesLoading,
                  onRefresh: context.read<ClassesController>().fetchClasses,
                  empty: EmptyState(
                    icon: Icons.school_outlined,
                    title: 'No courses yet',
                    message: 'Enroll in a course and it will be waiting here.',
                    actionLabel: 'Browse courses',
                    actionIcon: Icons.arrow_forward_rounded,
                    onAction: () => onNavigateTab(1),
                  ),
                  children: [for (final c in courses) CourseRow(course: c)],
                ),
                _List(
                  isLoading: resultsLoading,
                  onRefresh:
                      context.read<TestSeriesController>().fetchTestSeries,
                  empty: EmptyState(
                    icon: Icons.assignment_outlined,
                    title: 'No results yet',
                    message: 'Take a test and your score will be saved here.',
                    actionLabel: 'See tests',
                    actionIcon: Icons.arrow_forward_rounded,
                    onAction: () => onNavigateTab(2),
                  ),
                  children: [
                    for (final r in results) AttemptCard(attempt: r),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  final bool isLoading;
  final Future<void> Function() onRefresh;
  final Widget empty;
  final List<Widget> children;

  const _List({
    required this.isLoading,
    required this.onRefresh,
    required this.empty,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty && isLoading) {
      return const SkeletonList(leading: Size(104, 58));
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: children.isEmpty
          ? empty
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpace.lg),
              itemCount: children.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpace.md),
              itemBuilder: (_, i) => children[i],
            ),
    );
  }
}
