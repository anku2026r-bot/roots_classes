import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/educational_video_model.dart';
import '../widgets/lecture_tile.dart';
import 'lecture_player.dart';

/// Plays one lecture, with the rest of its course listed underneath.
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
  late EducationalVideoModel _currentVideo = widget.video;
  bool _isFullscreen = false;

  Future<void> _setFullscreen(bool enable) async {
    if (_isFullscreen == enable) return;
    setState(() => _isFullscreen = enable);
    if (enable) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final playerHeight = _isFullscreen
        ? screenSize.height
        : screenSize.width * 9 / 16;

    final url = _currentVideo.videoUrl?.trim() ?? '';
    final videoId =
        url.isEmpty ? null : YoutubePlayerController.convertUrlToId(url);
    final playerWidget = videoId == null
        ? _UnavailablePlayerPanel(video: _currentVideo)
        : LecturePlayer(
            videoId: videoId,
            isFullscreen: _isFullscreen,
            onFullscreenChanged: _setFullscreen,
          );

    return PopScope(
      canPop: !_isFullscreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isFullscreen) {
          _setFullscreen(false);
        }
      },
      child: Scaffold(
        backgroundColor: _isFullscreen ? Colors.black : null,
        appBar: _isFullscreen
            ? null
            : AppBar(
                title: const Text('Lecture'),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => AppNavigator.pop(context),
                ),
              ),
        body: SafeArea(
          top: !_isFullscreen,
          bottom: !_isFullscreen,
          left: false,
          right: false,
          child: Column(
            children: [
              // Keep the player in the exact same Column slot across portrait
              // and landscape fullscreen so the WebView is never recreated.
              SizedBox(
                width: screenSize.width,
                height: playerHeight,
                child: playerWidget,
              ),

              if (!_isFullscreen)
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
                    children: _details(context),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _details(BuildContext context) {
    final video = _currentVideo;
    final facts = [
      if (video.category.trim().isNotEmpty) video.category.trim(),
      if (video.instructorName.trim().isNotEmpty) video.instructorName.trim(),
      if (video.duration.trim().isNotEmpty) video.duration.trim(),
    ].join('  •  ');
    final lectures = widget.relatedVideos;

    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              video.title,
              style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpace.xxs),
            Text(facts, style: context.caption),
          ],
        ),
      ),
      if (lectures.length > 1) ...[
        const SizedBox(height: AppSpace.lg),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpace.lg, 0, AppSpace.lg, 5),
          child: Text(
            'Lectures in this course',
            style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        for (final (i, v) in lectures.indexed)
          LectureTile(
            videoUrl: v.videoUrl,
            fallbackImageUrl: v.thumbnailUrl,
            title: v.title,
            subtitle: 'Lecture ${i + 1}',
            duration: v.duration,
            isPlaying: v.id == video.id,
            onTap: () {
              if (v.id != video.id) setState(() => _currentVideo = v);
            },
          ),
      ],
      if (video.description.trim().isNotEmpty) ...[
        const SizedBox(height: AppSpace.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'About this course',
                style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(video.description, style: context.bodyMuted),
            ],
          ),
        ),
      ],
    ];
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
                    'This lecture is not available yet',
                    textAlign: TextAlign.center,
                    style: context.subtitle.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    'The recording has not been added. Please check again later.',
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
