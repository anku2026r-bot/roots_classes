import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/educational_video_model.dart';
import '../widgets/app_card.dart';

/// The page for a single lecture.
///
/// There is no player here. There used to be one: a `Timer.periodic` moved the
/// seek bar and the timestamp forward one second at a time over silence, so the
/// screen looked like it was playing a lecture that was never loaded. Nothing
/// was ever fetched and no video package is in `pubspec.yaml`, so the whole
/// thing was a mime. It has been removed - the page now says plainly that the
/// video cannot be played yet and shows the lecture's real details instead.
///
/// TODO(backend): real playback needs two things that do not exist yet.
/// 1. A `videoUrl` for each lecture from the server. The field is already on
///    `EducationalVideoModel`, but `GET /videos` never fills it, so it is null
///    for every lecture in the app today.
/// 2. A video playback package in `pubspec.yaml` (for example `video_player`
///    plus `chewie`, or a HLS-capable player if the lectures are streamed).
///    Choosing and adding one is a separate decision, not part of this change.
class VideoLectureScreen extends StatefulWidget {
  final EducationalVideoModel video;
  final List<EducationalVideoModel> relatedVideos;

  const VideoLectureScreen({
    super.key,
    required this.video,
    this.relatedVideos = const [],
  });

  @override
  State<VideoLectureScreen> createState() => _VideoLectureScreenState();
}

class _VideoLectureScreenState extends State<VideoLectureScreen> {
  late EducationalVideoModel _currentVideo;

  @override
  void initState() {
    super.initState();
    _currentVideo = widget.video;
  }

  void _switchVideo(EducationalVideoModel newVideo) {
    setState(() => _currentVideo = newVideo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentVideo.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.subtitle.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => AppNavigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. Where the player would go.
            _UnavailablePlayerPanel(video: _currentVideo),

            // 2. Lecture Information & Related Videos
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpace.pageGutter),
                children: [
                  Text(_currentVideo.title, style: context.subtitle),
                  const SizedBox(height: AppSpace.xs),
                  Row(
                    children: [
                      AppBadge(label: _currentVideo.category),
                      const SizedBox(width: AppSpace.sm),
                      // Long faculty names used to push this row off the
                      // right edge of a 360pt phone.
                      Expanded(
                        child: Text(
                          'Faculty: ${_currentVideo.instructorName} • ${_currentVideo.views} views',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.caption,
                        ),
                      ),
                    ],
                  ),
                  if (_currentVideo.description.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.md),
                    Text(
                      _currentVideo.description,
                      style: context.bodyMuted.copyWith(height: 1.4),
                    ),
                  ],

                  // Topics, straight from the lecture record.
                  if (_currentVideo.topicsCovered.isNotEmpty) ...[
                    const SizedBox(height: AppSpace.xl),
                    Text('Key Topics in This Lecture', style: context.subtitle),
                    const SizedBox(height: AppSpace.md),
                    ..._currentVideo.topicsCovered.map((topic) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 16,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: AppSpace.sm),
                            Expanded(child: Text(topic, style: context.body)),
                          ],
                        ),
                      );
                    }),
                  ],

                  // Related Lectures
                  if (widget.relatedVideos
                      .any((v) => v.id != _currentVideo.id)) ...[
                    const SizedBox(height: AppSpace.xl),
                    Text(
                      'More Free Lectures in this Series',
                      style: context.subtitle,
                    ),
                    const SizedBox(height: AppSpace.md),
                    ...widget.relatedVideos
                        .where((v) => v.id != _currentVideo.id)
                        .map((rv) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.md),
                        child: AppCard(
                          padding: const EdgeInsets.all(AppSpace.sm),
                          radius: AppRadii.md,
                          onTap: () => _switchVideo(rv),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: AppRadii.smAll,
                                child: Image.network(
                                  rv.thumbnailUrl ?? '',
                                  width: 90,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  // 2x the 90x60 slot.
                                  cacheWidth: 180,
                                  cacheHeight: 120,
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return SizedBox(
                                      width: 90,
                                      height: 60,
                                      child: ColoredBox(
                                        color: context.palette.inputFill,
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    width: 90,
                                    height: 60,
                                    color: context.palette.inputFill,
                                    child: const Icon(Icons.videocam_rounded),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpace.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rv.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.label.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpace.xs),
                                    Text(
                                      '${rv.instructorName} • ${rv.duration}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.caption,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stands where the player used to. It says the lecture cannot be played in the
/// app yet, rather than drawing controls that do nothing.
class _UnavailablePlayerPanel extends StatelessWidget {
  final EducationalVideoModel video;

  const _UnavailablePlayerPanel({required this.video});

  @override
  Widget build(BuildContext context) {
    final thumbnail = video.thumbnailUrl;

    return Container(
      width: double.infinity,
      height: 230,
      color: const Color(0xFF0F172A),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The lecture's own thumbnail, dimmed well back so it reads as a
          // still picture and not as a paused video.
          if (thumbnail != null && thumbnail.isNotEmpty)
            Opacity(
              opacity: 0.25,
              child: Image.network(
                thumbnail,
                fit: BoxFit.cover,
                // Roughly 2x a phone's width for a full-bleed backdrop.
                cacheWidth: 860,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const ColoredBox(color: Color(0xFF0F172A));
                },
                errorBuilder: (context, error, stackTrace) =>
                    const ColoredBox(color: Color(0xFF0F172A)),
              ),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.videocam_off_rounded,
                    size: 40,
                    color: Colors.white70,
                  ),
                  const SizedBox(height: AppSpace.md),
                  Text(
                    'This lecture cannot be played in the app yet',
                    textAlign: TextAlign.center,
                    style: context.subtitle.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    'Roots Classes has not published a video file for this '
                    'lecture, so there is nothing to play. The lecture details '
                    'are below, and the centre can tell you when the recording '
                    'goes up.',
                    textAlign: TextAlign.center,
                    style: context.caption.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
