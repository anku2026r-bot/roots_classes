import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/class_model.dart';
import '../../models/educational_video_model.dart';
import '../videos/video_lecture_screen.dart';
import 'app_card.dart';
import 'network_photo.dart';
import 'skeleton_loader.dart';

/// "45 min" or "1 h 20 min", and nothing when the length is not known.
String lectureLength(int minutes) {
  if (minutes <= 0) return '';
  if (minutes < 60) return '$minutes min';
  final rest = minutes % 60;
  return rest == 0 ? '${minutes ~/ 60} h' : '${minutes ~/ 60} h $rest min';
}

/// Plays a course's lecture, with the rest of the course listed under it.
///
/// [canWatchAll] is false for a visitor, who gets only this one.
void playLecture(
  BuildContext context,
  ClassModel course,
  LectureModel lecture, {
  bool canWatchAll = true,
}) {
  EducationalVideoModel video(LectureModel l) => EducationalVideoModel(
        id: l.id,
        title: l.title.trim().isEmpty ? course.title : l.title,
        description: course.description,
        category: course.category,
        subject: course.category,
        instructorName:
            course.educator.isKnown ? course.educator.name : 'Roots Classes',
        duration: lectureLength(l.durationMinutes),
        durationSeconds: l.durationMinutes * 60,
        thumbnailUrl: course.bannerUrl,
        videoUrl: l.videoUrl,
      );
  AppNavigator.push(
    context,
    VideoLectureScreen(
      video: video(lecture),
      relatedVideos:
          canWatchAll ? course.lectures.map(video).toList() : const [],
    ),
  );
}

/// Opens a PDF in the phone's own viewer.
Future<void> openNote(BuildContext context, StudyMaterialModel note) async {
  final messenger = ScaffoldMessenger.of(context);
  final uri = Uri.tryParse(note.downloadUrl ?? '');
  try {
    if (uri != null &&
        uri.hasScheme &&
        await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      return;
    }
  } catch (_) {}
  messenger.showSnackBar(
    const SnackBar(content: Text('These notes could not be opened.')),
  );
}

/// The picture YouTube shows for a video, or null for a link that is not one.
String? videoThumbnail(String? url) {
  final link = url?.trim() ?? '';
  final id = link.isEmpty ? null : YoutubePlayerController.convertUrlToId(link);
  return id == null ? null : 'https://img.youtube.com/vi/$id/mqdefault.jpg';
}

/// One lecture in a list, like a row of a YouTube playlist: the video's own
/// picture with its length on it, then the title.
class LectureTile extends StatelessWidget {
  final String? videoUrl;

  /// Used when the video has no picture of its own.
  final String? fallbackImageUrl;
  final String title;
  final String subtitle;

  /// "12 min", drawn on the picture. Left out when it is not known.
  final String duration;
  final bool isLocked;
  final bool isPlaying;
  final VoidCallback onTap;

  const LectureTile({
    super.key,
    required this.videoUrl,
    this.fallbackImageUrl,
    required this.title,
    required this.subtitle,
    this.duration = '',
    this.isLocked = false,
    this.isPlaying = false,
    required this.onTap,
  });

  /// [number] is the lecture's place in [course].
  LectureTile.of(
    ClassModel course,
    LectureModel lecture, {
    super.key,
    required int number,
    this.isLocked = false,
    String? label,
    required this.onTap,
  })  : videoUrl = lecture.videoUrl,
        fallbackImageUrl = course.bannerUrl,
        title = lecture.title.trim().isEmpty
            ? 'Lecture $number'
            : lecture.title.trim(),
        subtitle = [?label, 'Lecture $number'].join('  •  '),
        duration = lectureLength(lecture.durationMinutes),
        isPlaying = false;

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.primary;
    return Material(
      color: isPlaying ? context.palette.primarySoft : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: 7,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: AppRadii.smAll,
                child: SizedBox.fromSize(
                  size: videoThumbnailSize,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      NetworkPhoto(
                        url: videoThumbnail(videoUrl) ?? fallbackImageUrl,
                        placeholder: ColoredBox(
                          color: context.palette.primarySoft,
                          child: Icon(
                            Icons.smart_display_rounded,
                            size: 24,
                            color: accent,
                          ),
                        ),
                      ),
                      if (isLocked)
                        const ColoredBox(
                          color: Colors.black54,
                          child: Icon(
                            Icons.lock_rounded,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      if (duration.isNotEmpty)
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              duration,
                              style: context.caption
                                  .copyWith(
                                    fontSize: 10,
                                    height: 1.3,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  )
                                  .tabular,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.label.copyWith(
                        height: 1.35,
                        fontWeight: FontWeight.w600,
                        color: isPlaying ? accent : null,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    Text(
                      isPlaying ? 'Playing now' : subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One file of notes in a list.
class NoteTile extends StatelessWidget {
  final StudyMaterialModel note;
  final bool isLocked;
  final VoidCallback onTap;

  const NoteTile({
    super.key,
    required this.note,
    this.isLocked = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: 7,
        ),
        child: Row(
          children: [
            AppIconTile(
              icon: Icons.description_rounded,
              color: isLocked
                  ? context.palette.textSecondary
                  : const Color(0xFF059669),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.label.copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(note.fileType, style: context.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Icon(
              isLocked
                  ? Icons.lock_outline_rounded
                  : Icons.chevron_right_rounded,
              size: isLocked ? 16 : 20,
              color: context.palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
