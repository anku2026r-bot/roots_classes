import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_navigator.dart';
import '../../models/educational_video_model.dart';
import '../widgets/app_card.dart';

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
  bool _isPlaying = true;
  double _currentPositionSeconds = 0.0;
  double _playbackSpeed = 1.0;
  bool _isMuted = false;
  Timer? _playbackTimer;

  @override
  void initState() {
    super.initState();
    _currentVideo = widget.video;
    _startSimulatedPlayback();
  }

  void _startSimulatedPlayback() {
    _playbackTimer?.cancel();
    _playbackTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_isPlaying) {
        setState(() {
          _currentPositionSeconds += 1.0 * _playbackSpeed;
          final totalSec = _currentVideo.durationSeconds > 0
              ? _currentVideo.durationSeconds.toDouble()
              : 1800.0;
          if (_currentPositionSeconds >= totalSec) {
            _currentPositionSeconds = totalSec;
            _isPlaying = false;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(double seconds) {
    final int totalSec = seconds.toInt();
    final int minutes = totalSec ~/ 60;
    final int sec = totalSec % 60;
    final String sMinutes = minutes < 10 ? '0$minutes' : '$minutes';
    final String sSec = sec < 10 ? '0$sec' : '$sec';
    return '$sMinutes:$sSec';
  }

  void _switchVideo(EducationalVideoModel newVideo) {
    setState(() {
      _currentVideo = newVideo;
      _currentPositionSeconds = 0.0;
      _isPlaying = true;
    });
    _startSimulatedPlayback();
  }

  @override
  Widget build(BuildContext context) {
    final totalSec = _currentVideo.durationSeconds > 0
        ? _currentVideo.durationSeconds.toDouble()
        : 1800.0;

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
        actions: [
          IconButton(
            tooltip: 'Refresh Video & Lectures',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Refreshing lecture stream...'), duration: Duration(milliseconds: 600)),
              );
              await Future.delayed(const Duration(milliseconds: 350));
              if (mounted) setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Sharing lecture link for "${_currentVideo.title}"'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 1. High-Tech Simulated Video Player
            Container(
              width: double.infinity,
              height: 230,
              color: Colors.black,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Video Thumbnail Backdrop
                  Opacity(
                    opacity: 0.65,
                    child: Image.network(
                      _currentVideo.thumbnailUrl ?? '',
                      fit: BoxFit.cover,
                      // Roughly 2x a phone's width for a full-bleed backdrop.
                      cacheWidth: 860,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const ColoredBox(color: Color(0xFF0F172A));
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFF0F172A),
                        child: const Center(
                          child: Icon(Icons.videocam_rounded, size: 64, color: Colors.white24),
                        ),
                      ),
                    ),
                  ),


                  // Player Controls Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withValues(alpha: 0.6),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.8),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.lg,
                      vertical: AppSpace.sm,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Top Bar: Stream tag & Speed
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.sm,
                                vertical: AppSpace.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                borderRadius: AppRadii.smAll,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.fiber_manual_record_rounded, size: 10, color: Colors.white),
                                  const SizedBox(width: AppSpace.xs),
                                  Text(
                                    'ROOTS HD',
                                    style: context.caption.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<double>(
                              initialValue: _playbackSpeed,
                              tooltip: 'Playback Speed',
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpace.sm,
                                  vertical: AppSpace.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: AppRadii.smAll,
                                ),
                                child: Text(
                                  '${_playbackSpeed}x',
                                  style: context.caption
                                      .copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      )
                                      .tabular,
                                ),
                              ),
                              onSelected: (speed) => setState(() => _playbackSpeed = speed),
                              itemBuilder: (_) => [0.75, 1.0, 1.25, 1.5, 2.0].map((s) {
                                return PopupMenuItem(value: s, child: Text('${s}x Speed'));
                              }).toList(),
                            ),
                          ],
                        ),

                        // Center Controls (Rewind, Play/Pause, Forward)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.replay_10_rounded, color: Colors.white, size: 30),
                              onPressed: () {
                                setState(() {
                                  _currentPositionSeconds = (_currentPositionSeconds - 10).clamp(0.0, totalSec);
                                });
                              },
                            ),
                            const SizedBox(width: AppSpace.xl),
                            IconButton(
                              icon: Icon(
                                _isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
                                color: Colors.white,
                                size: 54,
                              ),
                              onPressed: () => setState(() => _isPlaying = !_isPlaying),
                            ),
                            const SizedBox(width: AppSpace.xl),
                            IconButton(
                              icon: const Icon(Icons.forward_10_rounded, color: Colors.white, size: 30),
                              onPressed: () {
                                setState(() {
                                  _currentPositionSeconds = (_currentPositionSeconds + 10).clamp(0.0, totalSec);
                                });
                              },
                            ),
                          ],
                        ),

                        // Bottom Player Timeline & Duration
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                activeTrackColor: AppColors.primary,
                                inactiveTrackColor: Colors.white30,
                                thumbColor: Colors.white,
                              ),
                              child: Slider(
                                value: _currentPositionSeconds.clamp(0.0, totalSec),
                                min: 0.0,
                                max: totalSec,
                                onChanged: (v) => setState(() => _currentPositionSeconds = v),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${_formatDuration(_currentPositionSeconds)} / ${_formatDuration(totalSec)}',
                                  // Tabular figures so the running time does
                                  // not shift the row every second.
                                  style: context.caption
                                      .copyWith(color: Colors.white)
                                      .tabular,
                                ),
                                IconButton(
                                  icon: Icon(_isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: Colors.white, size: 18),
                                  onPressed: () => setState(() => _isMuted = !_isMuted),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 2. Lecture Information & Related Videos
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  await Future.delayed(const Duration(milliseconds: 350));
                  if (mounted) setState(() {});
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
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
                    const SizedBox(height: AppSpace.md),
                    Text(
                      _currentVideo.description,
                      style: context.bodyMuted.copyWith(height: 1.4),
                    ),
                    const SizedBox(height: AppSpace.xl),

                    // Study Materials Download Bar
                    AppCard(
                      padding: const EdgeInsets.all(AppSpace.md),
                      color: context.palette.inputFill,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.picture_as_pdf_rounded, color: AppColors.error, size: 24),
                                const SizedBox(width: AppSpace.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Lecture Notes & Problem DPP',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.label.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'High-resolution PDF with key derivations',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.caption,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadii.smAll,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.md,
                                vertical: AppSpace.sm,
                              ),
                              textStyle: context.caption
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                            icon: const Icon(Icons.download_rounded, size: 16),
                            label: const Text('Download'),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Downloading Lecture Notes PDF...'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.xl),

                    // Related Lectures
                    if (widget.relatedVideos.isNotEmpty) ...[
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
                                    errorBuilder: (context, error, stackTrace) => Container(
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

                                const Icon(Icons.play_arrow_rounded, color: AppColors.primary),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
