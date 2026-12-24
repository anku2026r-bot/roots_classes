import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/classes_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../models/class_model.dart';
import '../videos/free_videos_screen.dart';
import '../widgets/empty_state.dart';
import '../widgets/lecture_tile.dart';
import '../widgets/skeleton_loader.dart';

/// The notes from every course the student has joined.
class StudyMaterialsScreen extends StatelessWidget {
  const StudyMaterialsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final (enrolled, isLoading) =
        context.select<ClassesController, (List<ClassModel>, bool)>(
      (c) => (c.enrolledClasses, c.isLoading && !c.hasLoaded),
    );
    final courses = enrolled.where((c) => c.materials.isNotEmpty).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: courses.isEmpty
          ? (isLoading
              ? const SkeletonList(inCard: false)
              : EmptyState(
                  icon: Icons.description_outlined,
                  title: 'No notes yet',
                  message: enrolled.isEmpty
                      ? 'Enroll in a course and its notes will be collected '
                          'here.'
                      : 'Your courses do not have notes yet.',
                ))
          : RefreshIndicator(
              onRefresh: context.read<ClassesController>().fetchClasses,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
                children: [
                  for (final course in courses) ...[
                    CourseLessons(
                      course: course,
                      children: [
                        for (final note in course.materials)
                          NoteTile(
                            note: note,
                            onTap: () => openNote(context, note),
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
