import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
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
  YoutubePlayerController? _ytController;
  StreamSubscription<YoutubeVideoState>? _stateSub;
  StreamSubscription<YoutubePlayerValue>? _valueSub;

  final ValueNotifier<Duration> _positionNotifier = ValueNotifier(Duration.zero);
  final ValueNotifier<bool> _isPlayingNotifier = ValueNotifier(true);
  final ValueNotifier<bool> _showControlsNotifier = ValueNotifier(true);
  bool get _isPlaying => _isPlayingNotifier.value;
  Duration _duration = Duration.zero;
  double _playbackRate = 1.0;
  bool _isFullscreen = false;
  Timer? _hideControlsTimer;

  // Brief double-tap feedback ("-10s" / "+10s")
  int? _seekFeedbackSeconds;
  Timer? _seekFeedbackTimer;
  DateTime? _lastDoubleTapSeekAt;

  static const List<double> _speedOptions = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  @override
  void initState() {
    super.initState();
    _currentVideo = widget.video;
    _initPlayerFor(_currentVideo);
  }

  void _disposeController() {
    _stateSub?.cancel();
    _valueSub?.cancel();
    _stateSub = null;
    _valueSub = null;
    _ytController?.close();
    _ytController = null;
  }

  void _initPlayerFor(EducationalVideoModel video) {
    _disposeController();
    _positionNotifier.value = Duration.zero;
    _duration = Duration(seconds: video.durationSeconds > 0 ? video.durationSeconds : 0);

    final url = video.videoUrl?.trim() ?? '';
    final videoId = url.isNotEmpty ? YoutubePlayerController.convertUrlToId(url) : null;
    if (videoId != null && videoId.isNotEmpty) {
      final ctrl = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: true,
        params: const YoutubePlayerParams(
          showFullscreenButton: false,
          showControls: false,
          strictRelatedVideos: true,
          mute: false,
        ),
      );
      _ytController = ctrl;

      // Update ValueNotifier directly so YoutubePlayer never rebuilds per tick.
      _stateSub = ctrl.videoStateStream.listen((state) {
        if (!mounted) return;
        _positionNotifier.value = state.position;
      });

      _valueSub = ctrl.listen((value) {
        if (!mounted) return;
        final metaDur = value.metaData.duration;
        if (metaDur.inSeconds > 0 && metaDur != _duration) {
          _duration = metaDur;
        }
        final playingNow = value.playerState == PlayerState.playing;
        if (playingNow != _isPlaying) {
          _isPlayingNotifier.value = playingNow;
        }
      });
    }
  }

  void _switchVideo(EducationalVideoModel newVideo) {
    setState(() {
      _currentVideo = newVideo;
      _playbackRate = 1.0;
      _initPlayerFor(newVideo);
    });
  }

  Future<void> _seekRelative(int seconds) async {
    final ctrl = _ytController;
    if (ctrl == null) return;
    final wasPlaying = _isPlaying;
    _lastDoubleTapSeekAt = DateTime.now();
    final current = _positionNotifier.value.inSeconds;
    final maxSec = _duration.inSeconds > 0 ? _duration.inSeconds.toDouble() : double.infinity;
    final target = (current + seconds).toDouble().clamp(0.0, maxSec);
    _positionNotifier.value = Duration(seconds: target.toInt());
    _showControlsNotifier.value = false;
    _hideControlsTimer?.cancel();

    _seekFeedbackTimer?.cancel();
    setState(() => _seekFeedbackSeconds = seconds);
    _seekFeedbackTimer = Timer(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _seekFeedbackSeconds = null);
    });

    await ctrl.seekTo(seconds: target, allowSeekAhead: true);
    if (wasPlaying && mounted) {
      await ctrl.playVideo();
    }
  }

  Future<void> _setSpeed(double rate) async {
    setState(() => _playbackRate = rate);
    await _ytController?.setPlaybackRate(rate);
  }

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

  void _toggleControls() {
    if (_seekFeedbackSeconds != null) return;
    if (_lastDoubleTapSeekAt != null &&
        DateTime.now().difference(_lastDoubleTapSeekAt!) <
            const Duration(milliseconds: 900)) {
      return;
    }
    final next = !_showControlsNotifier.value;
    _showControlsNotifier.value = next;
    if (next) {
      _resetHideTimer();
    } else {
      _hideControlsTimer?.cancel();
    }
  }

  void _resetHideTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _isPlaying) {
        _showControlsNotifier.value = false;
      }
    });
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    _seekFeedbackTimer?.cancel();
    _positionNotifier.dispose();
    _isPlayingNotifier.dispose();
    _showControlsNotifier.dispose();
    _disposeController();
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final totalSecs = d.inSeconds;
    final mins = (totalSecs ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSecs % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final playerHeight = _isFullscreen
        ? screenSize.height
        : screenSize.width * 9 / 16;

    final playerWidget = (_ytController != null)
        ? _buildPlayerWithGestures(context)
        : _UnavailablePlayerPanel(video: _currentVideo);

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
                title: Text(
                  _currentVideo.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.subtitle.copyWith(fontWeight: FontWeight.w600),
                ),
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
              // Keep YoutubePlayer in the exact same Column slot across portrait
              // and landscape fullscreen so the WebView is never recreated.
              SizedBox(
                width: screenSize.width,
                height: playerHeight,
                child: playerWidget,
              ),

              if (!_isFullscreen)
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpace.md),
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
      ),
    );
  }

  Widget _buildSpeedMenu(BuildContext context, {VoidCallback? onInteraction}) {
    return PopupMenuButton<double>(
      tooltip: 'Playback Speed',
      initialValue: _playbackRate,
      onOpened: onInteraction,
      onSelected: (rate) {
        _setSpeed(rate);
        onInteraction?.call();
      },
      itemBuilder: (_) => _speedOptions
          .map(
            (rate) => PopupMenuItem<double>(
              value: rate,
              height: 36,
              child: Text(
                '${rate}x',
                style: context.label.copyWith(
                  fontWeight: rate == _playbackRate ? FontWeight.w700 : FontWeight.w500,
                  color: rate == _playbackRate ? AppColors.primary : null,
                ),
              ),
            ),
          )
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: AppRadii.pillAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.speed_rounded, color: Colors.white, size: 17),
            if (_playbackRate != 1.0) ...[
              const SizedBox(width: 4),
              Text(
                '${_playbackRate}x',
                style: context.caption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerWithGestures(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final aspect = _isFullscreen && size.height > 0
        ? size.width / size.height
        : 16 / 9;

    return YoutubePlayer(
      controller: _ytController!,
      aspectRatio: aspect,
      autoFullScreen: false,
      enableFullScreenOnVerticalDrag: false,
      builder: (ctx, _, controller) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // Layer 1: Dark gradient backdrop (ignores pointer so taps/double-taps pass through)
            ValueListenableBuilder<bool>(
              valueListenable: _showControlsNotifier,
              builder: (_, isVisible, _) {
                if (!isVisible) return const SizedBox.shrink();
                return IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.55),
                          Colors.black.withValues(alpha: 0.15),
                          Colors.black.withValues(alpha: 0.72),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                );
              },
            ),

            // Layer 2: Full-screen tap (show/hide) & left/right double-tap (-10s/+10s)
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggleControls,
                    onDoubleTap: () => _seekRelative(-10),
                    child: const SizedBox.expand(),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _toggleControls,
                    onDoubleTap: () => _seekRelative(10),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),

            // Layer 3: Interactive controls only (empty space passes through to Layer 2)
            ValueListenableBuilder<bool>(
              valueListenable: _showControlsNotifier,
              builder: (_, isVisible, _) {
                if (!isVisible) return const SizedBox.shrink();
                return SafeArea(
                  top: _isFullscreen,
                  bottom: _isFullscreen,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top-right: Speed icon
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _buildSpeedMenu(
                            context,
                            onInteraction: _resetHideTimer,
                          ),
                        ),
                      ),

                      // Center: Play / Pause button
                      ValueListenableBuilder<bool>(
                        valueListenable: _isPlayingNotifier,
                        builder: (_, playing, _) => InkWell(
                          onTap: () {
                            if (playing) {
                              controller.pauseVideo();
                            } else {
                              controller.playVideo();
                            }
                            _resetHideTimer();
                          },
                          borderRadius: AppRadii.pillAll,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.88),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white24, width: 1),
                            ),
                            child: Icon(
                              playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ),

                      // Bottom: Timestamp + Seekbar + Fullscreen toggle
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 6, 6),
                        child: ValueListenableBuilder<Duration>(
                          valueListenable: _positionNotifier,
                          builder: (_, pos, _) {
                            final totalSecs = _duration.inSeconds > 0
                                ? _duration.inSeconds.toDouble()
                                : 1.0;
                            final currentSecs = pos.inSeconds
                                .toDouble()
                                .clamp(0.0, totalSecs);
                            return Row(
                              children: [
                                Text(
                                  '${_formatDuration(pos)} / ${_duration.inSeconds > 0 ? _formatDuration(_duration) : _currentVideo.duration}',
                                  style: context.caption
                                      .copyWith(
                                        fontSize: 11,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      )
                                      .tabular,
                                ),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 2.5,
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 5.5,
                                      ),
                                      overlayShape: const RoundSliderOverlayShape(
                                        overlayRadius: 11,
                                      ),
                                    ),
                                    child: Slider(
                                      value: currentSecs,
                                      min: 0,
                                      max: totalSecs,
                                      activeColor: AppColors.primary,
                                      inactiveColor: Colors.white30,
                                      onChanged: (val) {
                                        controller.seekTo(
                                          seconds: val,
                                          allowSeekAhead: true,
                                        );
                                        _positionNotifier.value =
                                            Duration(seconds: val.toInt());
                                        _resetHideTimer();
                                      },
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: _isFullscreen
                                      ? 'Exit Fullscreen'
                                      : 'Fullscreen',
                                  icon: Icon(
                                    _isFullscreen
                                        ? Icons.fullscreen_exit_rounded
                                        : Icons.fullscreen_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    _setFullscreen(!_isFullscreen);
                                    _resetHideTimer();
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Layer 4: Brief double-tap seek indicator ("-10s" or "+10s")
            if (_seekFeedbackSeconds != null)
              IgnorePointer(
                child: Align(
                  alignment: _seekFeedbackSeconds! < 0
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: AppRadii.pillAll,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _seekFeedbackSeconds! < 0
                                ? Icons.replay_10_rounded
                                : Icons.forward_10_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _seekFeedbackSeconds! < 0 ? '-10s' : '+10s',
                            style: context.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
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
