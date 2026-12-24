import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/classes_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/theme/category_style.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/class_model.dart';
import '../classes/class_detail_screen.dart';
import '../enrollment/course_enrollment_screen.dart';
import 'app_card.dart';
import 'network_photo.dart';
import 'skeleton_loader.dart';

/// A course's artwork, always whole.
///
/// The artwork is 16:9 with its own lettering, so it is shown at that shape.
/// [showSubject] puts the subject's name on its top corner.
class CourseThumbnail extends StatelessWidget {
  final ClassModel course;
  final BorderRadius borderRadius;
  final bool showSubject;

  const CourseThumbnail({
    super.key,
    required this.course,
    this.borderRadius = BorderRadius.zero,
    this.showSubject = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = CategoryStyle.of(course.category);
    return ClipRRect(
      borderRadius: borderRadius,
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            NetworkPhoto(
              url: course.bannerUrl,
              placeholder: DecoratedBox(
                decoration: BoxDecoration(gradient: style.linearGradient),
                child: Center(
                  child: Icon(
                    style.icon,
                    size: 28,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
            if (showSubject && course.category.trim().isNotEmpty)
              Positioned(
                top: 6,
                left: 6,
                right: 6,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: _SubjectTag(
                    course.category.trim(),
                    accent: Color.lerp(style.solid, Colors.white, 0.35)!,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The subject's name, shown as a compact pill on top of the thumbnail.
class _SubjectTag extends StatelessWidget {
  final String subject;
  final Color accent;

  const _SubjectTag(this.subject, {required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xC20A1628),
        borderRadius: AppRadii.pillAll,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              subject,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.caption.copyWith(
                fontSize: 9.5,
                height: 1.15,
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "12 lectures · 8 notes", from the counts that are known.
String courseContents(ClassModel course) {
  String count(int n, String one, [String? many]) =>
      '$n ${n == 1 ? one : many ?? '${one}s'}';
  return [
    if (course.liveClassesCount > 0)
      count(course.liveClassesCount, 'live class', 'live classes'),
    if (course.recordedLecturesCount > 0)
      count(course.recordedLecturesCount, 'lecture'),
    if (course.studyMaterialsCount > 0)
      count(course.studyMaterialsCount, 'note'),
    if (course.testSeriesCount > 0) count(course.testSeriesCount, 'test'),
  ].join('  •  ');
}

void openCourse(BuildContext context, ClassModel course) =>
    AppNavigator.push(context, ClassDetailScreen(classId: course.id));

/// Enrols in one tap when the course is free; a paid one goes to checkout.
Future<void> enrollInCourse(BuildContext context, ClassModel course) async {
  if (!course.isFree) {
    await AppNavigator.push(context, CourseEnrollmentScreen(classItem: course));
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final problem = await context.read<ClassesController>().enrollFree(course.id);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(problem ?? 'You are enrolled. Happy learning!'),
      backgroundColor: problem == null ? AppColors.success : AppColors.error,
    ));
}

/// A compact, clean course card for the horizontal Popular Batches strip on Home.
class CourseCard extends StatelessWidget {
  final ClassModel course;

  const CourseCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final teacherName = course.educator.name.trim();
    final hairline = context.palette.border.withValues(
      alpha: context.isDark ? 0.65 : 0.85,
    );
    final thumbBorder = context.isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.05);

    return AppCard(
      padding: EdgeInsets.zero,
      radius: AppRadii.lg,
      borderWidth: 0.5,
      borderColor: hairline,
      hasShadow: true,
      onTap: () => openCourse(context, course),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xs,
              AppSpace.xs,
              AppSpace.xs,
              0,
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: AppRadii.smAll,
                border: Border.all(color: thumbBorder, width: 0.5),
              ),
              child: CourseThumbnail(
                course: course,
                showSubject: true,
                borderRadius: AppRadii.smAll,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.sm,
              5,
              AppSpace.sm,
              6,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.title,
                  maxLines: 1,
                  // Consistent strut height keeps Hindi titles aligned with English.
                  strutStyle: const StrutStyle(
                    fontSize: 12,
                    height: 1.25,
                    forceStrutHeight: true,
                  ),
                  overflow: TextOverflow.ellipsis,
                  style: context.label.copyWith(
                    fontSize: 12,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (teacherName.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    teacherName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.caption.copyWith(
                      fontSize: 10.5,
                      height: 1.2,
                      color: context.palette.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpace.xs),
                Container(height: 0.5, color: hairline),
                const SizedBox(height: AppSpace.xs),
                Row(
                  children: [
                    Expanded(child: _CourseStatus(course: course, compact: true)),
                    const SizedBox(width: 6),
                    CourseActionButton(course: course, compact: true),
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

/// The teacher and what is inside, on one line.
class _CourseFacts extends StatelessWidget {
  final ClassModel course;

  const _CourseFacts({required this.course});

  @override
  Widget build(BuildContext context) {
    final teacher = course.educator.name.trim();
    final contents = courseContents(course);
    return Text(
      [
        if (teacher.isNotEmpty) teacher,
        if (contents.isNotEmpty) contents,
      ].join('  •  '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.caption.copyWith(fontSize: 11.5),
    );
  }
}

class _CourseStatus extends StatelessWidget {
  final ClassModel course;
  final bool compact;

  const _CourseStatus({required this.course, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final successInk = context.readable(AppColors.success);
    final style = context.label.copyWith(
      fontSize: compact ? 12 : null,
      fontWeight: FontWeight.w800,
      color: successInk,
    );
    if (course.isEnrolled) {
      return Row(
        children: [
          Icon(
            Icons.check_circle_rounded,
            size: compact ? 14 : 16,
            color: successInk,
          ),
          const SizedBox(width: AppSpace.xs),
          Flexible(
            child: Text(
              'Enrolled',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      );
    }
    if (course.isFree) {
      return Text(
        'FREE',
        style: style.copyWith(letterSpacing: 0.35),
      );
    }
    return Text.rich(
      TextSpan(
        text: '₹${course.price.toInt()}',
        style: context.label
            .copyWith(fontSize: compact ? 12 : null, fontWeight: FontWeight.w800)
            .tabular,
        children: [
          if (course.originalPrice > course.price)
            TextSpan(
              text: '  ₹${course.originalPrice.toInt()}',
              style: context.caption
                  .copyWith(decoration: TextDecoration.lineThrough)
                  .tabular,
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// "Enroll", or "Continue" once enrolled. Shows its own spinner.
class CourseActionButton extends StatefulWidget {
  final ClassModel course;

  /// Replaces what "Continue" does; by default it opens the course.
  final VoidCallback? onContinue;
  final String continueLabel;

  /// Full height, for a bottom bar.
  final bool large;

  /// Slimmer height and padding, for compact cards on Home.
  final bool compact;

  const CourseActionButton({
    super.key,
    required this.course,
    this.onContinue,
    this.continueLabel = 'Continue',
    this.large = false,
    this.compact = false,
  });

  @override
  State<CourseActionButton> createState() => _CourseActionButtonState();
}

class _CourseActionButtonState extends State<CourseActionButton> {
  bool _isBusy = false;

  Future<void> _enroll() async {
    setState(() => _isBusy = true);
    await enrollInCourse(context, widget.course);
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final size = Size(
      widget.large ? 160 : (widget.compact ? 52 : 68),
      widget.large
          ? AppSizes.button
          : (widget.compact ? 24 : AppSizes.buttonSmall),
    );
    final padding = EdgeInsets.symmetric(
      horizontal: widget.large ? AppSpace.lg : (widget.compact ? 9 : AppSpace.md),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: widget.compact ? AppRadii.smAll : AppRadii.mdAll,
    );
    final textStyle = context.label.copyWith(
      fontSize: widget.large ? null : (widget.compact ? 11 : 12.5),
      fontWeight: FontWeight.w700,
    );
    final density = widget.compact ? VisualDensity.compact : null;

    if (course.isEnrolled) {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          minimumSize: size,
          padding: padding,
          visualDensity: density,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: shape,
          textStyle: textStyle,
          backgroundColor:
              widget.large ? context.colors.primary : context.palette.primarySoft,
          foregroundColor:
              widget.large ? Colors.white : context.readable(AppColors.primary),
        ),
        onPressed: widget.onContinue ?? () => openCourse(context, course),
        child: Text(widget.continueLabel),
      );
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        minimumSize: size,
        padding: padding,
        visualDensity: density,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: shape,
        textStyle: textStyle,
      ),
      onPressed: _isBusy ? null : _enroll,
      child: _isBusy
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Text(
              course.isFree
                  ? (widget.large ? 'Enroll for free' : 'Enroll')
                  : 'Buy now',
            ),
    );
  }
}

/// A course as a slim row: small artwork beside its title. [showAction] adds
/// the price and the button to join, for a list of courses to choose from.
class CourseRow extends StatelessWidget {
  final ClassModel course;
  final bool showAction;

  const CourseRow({super.key, required this.course, this.showAction = false});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.sm),
      radius: AppRadii.lg,
      onTap: () => openCourse(context, course),
      child: Row(
        children: [
          SizedBox(
            width: showAction ? (context.isCompactPhone ? 112 : 136) : 104,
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
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.label.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpace.xxs),
                _CourseFacts(course: course),
                if (showAction) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: _CourseStatus(course: course)),
                      const SizedBox(width: AppSpace.xs),
                      CourseActionButton(course: course),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (!showAction)
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.palette.textSecondary,
            ),
        ],
      ),
    );
  }
}

/// Stands in for a [CourseCard] while courses load.
class CourseCardSkeleton extends StatelessWidget {
  const CourseCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final hairline = context.palette.border.withValues(
      alpha: context.isDark ? 0.65 : 0.85,
    );
    return AppCard(
      padding: EdgeInsets.zero,
      radius: AppRadii.lg,
      borderWidth: 0.5,
      borderColor: hairline,
      child: const Shimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpace.xs,
                AppSpace.xs,
                AppSpace.xs,
                0,
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: SkeletonBox(radius: AppRadii.sm),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpace.sm,
                5,
                AppSpace.sm,
                6,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 142, height: 11),
                  SizedBox(height: AppSpace.xxs),
                  SkeletonBox(width: 90, height: 9),
                  SizedBox(height: AppSpace.xs),
                  SkeletonBox(height: 0.5, radius: 0),
                  SizedBox(height: AppSpace.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(width: 34, height: 11),
                      SkeletonBox(
                        width: 54,
                        height: 24,
                        radius: AppRadii.sm,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
