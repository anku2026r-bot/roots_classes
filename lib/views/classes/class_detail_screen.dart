import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/classes_controller.dart';
import '../../core/theme/app_tokens.dart';
import '../../models/class_model.dart';
import '../widgets/app_card.dart';
import '../widgets/course_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/lecture_tile.dart';
import '../widgets/skeleton_loader.dart';

/// One course: its artwork, what is inside, and the way in.
class ClassDetailScreen extends StatelessWidget {
  final String classId;

  const ClassDetailScreen({super.key, required this.classId});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<ClassesController>();
    final course = context.select<ClassesController, ClassModel?>(
      (c) => c.byId(classId),
    );

    if (course == null) {
      final (isLoading, error) =
          context.select<ClassesController, (bool, String?)>(
        (c) => (c.isLoading, c.errorMessage),
      );
      return Scaffold(
        appBar: AppBar(title: const Text('Course')),
        body: isLoading
            ? const SkeletonList.videos()
            : EmptyState(
                icon: error == null
                    ? Icons.school_outlined
                    : Icons.cloud_off_rounded,
                title: error ?? 'This course is no longer available',
                isError: error != null,
                actionLabel: 'Try again',
                onAction: controller.fetchClasses,
              ),
      );
    }

    // Lectures first for a student who has joined, the description for one who
    // is still deciding.
    return DefaultTabController(
      key: ValueKey(course.isEnrolled),
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: const Text('Course details')),
        bottomNavigationBar: _BottomBar(course: course),
        body: NestedScrollView(
          headerSliverBuilder: (context, _) => [
            SliverToBoxAdapter(child: _Header(course: course)),
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedTabs(
                color: context.palette.background,
                border: context.palette.border,
                tabBar: TabBar(
                  tabs: [
                    if (!course.isEnrolled) const Tab(text: 'About'),
                    Tab(text: 'Lectures (${course.lectures.length})'),
                    Tab(text: 'Notes (${course.materials.length})'),
                    if (course.isEnrolled) const Tab(text: 'About'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              if (!course.isEnrolled) _About(course: course),
              _Lectures(course: course),
              _Notes(course: course),
              if (course.isEnrolled) _About(course: course),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinnedTabs extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color color;
  final Color border;

  const _PinnedTabs({
    required this.tabBar,
    required this.color,
    required this.border,
  });

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          border: Border(bottom: BorderSide(color: border)),
        ),
        child: tabBar,
      );

  @override
  bool shouldRebuild(_PinnedTabs old) =>
      old.tabBar != tabBar || old.color != color;
}

class _Header extends StatelessWidget {
  final ClassModel course;

  const _Header({required this.course});

  @override
  Widget build(BuildContext context) {
    final contents = courseContents(course);
    final facts = [
      if (course.category.trim().isNotEmpty) course.category.trim(),
      if (contents.isNotEmpty) contents,
      if (course.validity.trim().isNotEmpty) course.validity.trim(),
    ].join('  •  ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.lg,
        AppSpace.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Beside the title: at full width the picture alone would fill the
          // first page.
          SizedBox(
            width: 136,
            child: CourseThumbnail(
              course: course,
              borderRadius: AppRadii.smAll,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
                ),
                if (facts.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xs),
                  Text(facts, style: context.caption),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _About extends StatelessWidget {
  final ClassModel course;

  const _About({required this.course});

  @override
  Widget build(BuildContext context) {
    final teacher = course.educator;
    final description = course.description.trim();
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        if (description.isNotEmpty) ...[
          Text(
            'About this course',
            style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            description,
            style: context.bodyMuted,
          ),
        ],
        if (teacher.isKnown) ...[
          const SizedBox(height: AppSpace.xl),
          Text(
            'Your teacher',
            style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpace.sm),
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: context.palette.primarySoft,
                  child: Text(
                    teacher.name.trim()[0].toUpperCase(),
                    style: context.title.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher.name.trim(),
                        style:
                            context.label.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        [teacher.subject, teacher.qualification, teacher.experience]
                            .where((s) => s.trim().isNotEmpty)
                            .join('  •  '),
                        style: context.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

void _askToEnroll(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(content: Text('Enroll in this course to open it.')),
    );
}

class _Lectures extends StatelessWidget {
  final ClassModel course;

  const _Lectures({required this.course});

  @override
  Widget build(BuildContext context) {
    if (course.lectures.isEmpty) {
      return const EmptyState(
        icon: Icons.play_circle_outline_rounded,
        title: 'No lectures yet',
        message: 'They will appear here once they are added.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      itemCount: course.lectures.length,
      itemBuilder: (context, i) {
        final lecture = course.lectures[i];
        // The first lecture is open to everyone, as a sample.
        final isPreview = !course.isEnrolled && i == 0;
        final isLocked = !course.isEnrolled && !isPreview;
        return LectureTile.of(
          course,
          lecture,
          number: i + 1,
          isLocked: isLocked,
          label: isPreview ? 'Free preview' : null,
          onTap: () => isLocked
              ? _askToEnroll(context)
              : playLecture(
                  context,
                  course,
                  lecture,
                  canWatchAll: course.isEnrolled,
                ),
        );
      },
    );
  }
}

class _Notes extends StatelessWidget {
  final ClassModel course;

  const _Notes({required this.course});

  @override
  Widget build(BuildContext context) {
    if (course.materials.isEmpty) {
      return const EmptyState(
        icon: Icons.description_outlined,
        title: 'No notes yet',
        message: 'They will appear here once they are added.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      itemCount: course.materials.length,
      itemBuilder: (context, i) {
        final note = course.materials[i];
        return NoteTile(
          note: note,
          isLocked: !course.isEnrolled,
          onTap: () => course.isEnrolled
              ? openNote(context, note)
              : _askToEnroll(context),
        );
      },
    );
  }
}

class _BottomBar extends StatelessWidget {
  final ClassModel course;

  const _BottomBar({required this.course});

  @override
  Widget build(BuildContext context) {
    // Nothing to start in a joined course with no lectures.
    if (course.isEnrolled && course.lectures.isEmpty) {
      return const SizedBox.shrink();
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.palette.surface,
        border: Border(top: BorderSide(color: context.palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.md,
          ),
          child: Row(
            children: [
              if (!course.isEnrolled) ...[
                Text(
                  course.isFree ? 'Free' : '₹${course.price.toInt()}',
                  style: context.title.copyWith(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: AppSpace.xl),
              ],
              Expanded(
                child: CourseActionButton(
                  course: course,
                  large: true,
                  continueLabel: 'Start learning',
                  onContinue: () =>
                      playLecture(context, course, course.lectures.first),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
