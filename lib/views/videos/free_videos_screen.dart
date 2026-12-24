import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/classes_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../models/class_model.dart';
import '../widgets/empty_state.dart';
import '../widgets/lecture_tile.dart';
import '../widgets/skeleton_loader.dart';

/// Every lecture the student can watch now, course by course: all of them in a
/// joined course, the free preview in the others.
class FreeVideosScreen extends StatelessWidget {
  const FreeVideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final (all, isLoading, error) = context
        .select<ClassesController, (List<ClassModel>, bool, String?)>(
      (c) => (c.classes, c.isLoading, c.errorMessage),
    );
    final courses = all.where((c) => c.lectures.isNotEmpty).toList()
      ..sort((a, b) => (b.isEnrolled ? 1 : 0) - (a.isEnrolled ? 1 : 0));
    final reload = context.read<ClassesController>().fetchClasses;

    return Scaffold(
      appBar: AppBar(title: const Text('Videos')),
      body: courses.isEmpty
          ? (isLoading
              ? const SkeletonList.videos()
              : EmptyState(
                  icon: Icons.play_circle_outline_rounded,
                  title: error ?? 'No videos yet',
                  isError: error != null,
                  actionLabel: 'Try again',
                  onAction: reload,
                ))
          : RefreshIndicator(
              onRefresh: reload,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
                children: [
                  for (final course in courses) ...[
                    CourseLessons(
                      course: course,
                      children: [
                        for (final (i, lecture) in course.lectures.indexed)
                          if (course.isEnrolled || i == 0)
                            LectureTile.of(
                              course,
                              lecture,
                              number: i + 1,
                              label: course.isEnrolled ? null : 'Free preview',
                              onTap: () => playLecture(
                                context,
                                course,
                                lecture,
                                canWatchAll: course.isEnrolled,
                              ),
                            ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),
                  ],
                ],
              ),
            ),
    );
  }
}

/// A course's name over its lectures or notes.
class CourseLessons extends StatelessWidget {
  final ClassModel course;
  final List<Widget> children;

  const CourseLessons({
    super.key,
    required this.course,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, 5),
          child: Text(
            course.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        ...children,
      ],
    );
  }
}
