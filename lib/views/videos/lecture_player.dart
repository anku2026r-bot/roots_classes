import 'dart:async';
import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';

/// Plays one YouTube video with the app's own controls.
///
/// Tap shows or hides the controls, and they hide by themselves after three
/// seconds. Double-tap on the left or right half jumps ten seconds, and every
/// further tap ten more.
///
/// Giving it another [videoId] plays that one in the same player. A new
/// controller must never be handed to a [YoutubePlayer] already on screen: the
/// package starts a controller only when its widget is first built, so the
/// second lecture of a course used to stay on its still picture.
class LecturePlayer extends StatefulWidget {
  final String videoId;
  final bool isFullscreen;
  final ValueChanged<bool> onFullscreenChanged;

  const LecturePlayer({
    super.key,
    required this.videoId,
    required this.isFullscreen,
    required this.onFullscreenChanged,
  });

  @override
  State<LecturePlayer> createState() => _LecturePlayerState();
}

/// What the middle of the player shows.
enum _Stage { loading, playing, paused, ended, failed }

class _LecturePlayerState extends State<LecturePlayer>
    with WidgetsBindingObserver {
  static const _hideAfter = Duration(seconds: 3);
  static const _doubleTap = Duration(milliseconds: 280);
  static const _seekStreak = Duration(milliseconds: 800);
  static const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  late YoutubePlayerController _controller;
  StreamSubscription<YoutubeVideoState>? _positionSub;
  StreamSubscription<YoutubePlayerValue>? _valueSub;

  // Notifiers rather than setState: the video itself must not rebuild.
  final _stage = ValueNotifier(_Stage.loading);
  final _controlsVisible = ValueNotifier(true);
  final _position = ValueNotifier(Duration.zero);
  final _duration = ValueNotifier(Duration.zero);
  final _speed = ValueNotifier(1.0);

  /// Seconds jumped in the current run of double-taps, 0 when there is none.
  final _jumped = ValueNotifier(0);

  /// Where the finger is on the bar, while it is being dragged.
  final _dragged = ValueNotifier<double?>(null);

  Timer? _hideTimer;
  Timer? _tapTimer;
  Timer? _streakTimer;
  Timer? _startTimer;
  bool? _tappedForward;
  int _jumpedFrom = 0;

  /// Position reports from before a seek are ignored until the player is there.
  Duration? _seekTarget;
  DateTime _seekAt = DateTime(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _createController();
  }

  @override
  void didUpdateWidget(LecturePlayer old) {
    super.didUpdateWidget(old);
    if (old.videoId == widget.videoId) return;
    if (_stage.value == _Stage.failed) {
      _retry();
      return;
    }
    _prepare();
    _controller.loadVideoById(videoId: widget.videoId).ignore();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // No sound from the pocket: YouTube does not allow playing in background.
    if (state == AppLifecycleState.paused && _stage.value != _Stage.failed) {
      _controller.pauseVideo().ignore();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    for (final t in [_hideTimer, _tapTimer, _streakTimer, _startTimer]) {
      t?.cancel();
    }
    _closeController();
    for (final n in <ChangeNotifier>[
      _stage,
      _controlsVisible,
      _position,
      _duration,
      _speed,
      _jumped,
      _dragged,
    ]) {
      n.dispose();
    }
    super.dispose();
  }

  void _createController() {
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showFullscreenButton: false,
        showControls: false,
        strictRelatedVideos: true,
      ),
    );
    _positionSub = _controller.videoStateStream.listen(_onPosition);
    _valueSub = _controller.listen(_onValue);
    _prepare();
  }

  void _closeController() {
    _positionSub?.cancel();
    _valueSub?.cancel();
    _controller.close().ignore();
  }

  void _retry() {
    _closeController();
    setState(_createController);
  }

  /// Back to the beginning, for the first video or the next one.
  void _prepare() {
    _tapTimer?.cancel();
    _streakTimer?.cancel();
    _tappedForward = null;
    _jumped.value = 0;
    _dragged.value = null;
    _duration.value = Duration.zero;
    _expectPosition(Duration.zero);
    _stage.value = _Stage.loading;
    _showControls();

    _startTimer?.cancel();
    _startTimer = Timer(const Duration(seconds: 15), () {
      if (_stage.value != _Stage.loading) return;
      final heard = _controller.value.playerState != PlayerState.unknown;
      // The phone may refuse to start by itself; then offer the play button.
      _stage.value = heard ? _Stage.paused : _Stage.failed;
      _showControls();
    });
  }

  /// Takes away YouTube's own play/pause button, which it flashes over the
  /// video after every seek, on top of ours. Its spinner, title and logo stay.
  ///
  /// If YouTube renames the button this does nothing, and playing is not
  /// affected.
  void _hideDuplicateButton() {
    _controller.webViewController.runJavaScript('''
try {
  var doc = document.getElementsByTagName('iframe')[0].contentWindow.document;
  if (!doc.getElementById('rc-style')) {
    var style = doc.createElement('style');
    style.id = 'rc-style';
    style.textContent =
        '.player-control-play-pause-icon { visibility: hidden !important; }';
    doc.head.appendChild(style);
  }
} catch (e) {}
''').ignore();
  }

  void _onPosition(YoutubeVideoState state) {
    final target = _seekTarget;
    if (target != null) {
      final arrived = (state.position - target).inSeconds.abs() <= 3;
      final waited = DateTime.now().difference(_seekAt).inSeconds >= 4;
      if (!arrived && !waited) return;
      _seekTarget = null;
    }
    _position.value = state.position;
  }

  void _expectPosition(Duration target) {
    _seekTarget = target;
    _seekAt = DateTime.now();
    _position.value = target;
  }

  void _onValue(YoutubePlayerValue value) {
    // Until the next video plays, the details are still the last one's.
    final meta = value.metaData;
    if (meta.videoId == widget.videoId && meta.duration > Duration.zero) {
      _duration.value = meta.duration;
    }

    final before = _stage.value;
    if (value.playerState != PlayerState.unknown) _hideDuplicateButton();
    switch (value.playerState) {
      case PlayerState.playing:
        _startTimer?.cancel();
        _stage.value = _Stage.playing;
        if (before != _Stage.playing) {
          if (_speed.value != 1) {
            _controller.setPlaybackRate(_speed.value).ignore();
          }
          if (_controlsVisible.value && !(_hideTimer?.isActive ?? false)) {
            _hideSoon();
          }
        }
      case PlayerState.buffering:
        if (before != _Stage.failed) _stage.value = _Stage.loading;
      case PlayerState.paused:
        _startTimer?.cancel();
        _stage.value = _Stage.paused;
        if (before != _Stage.paused && _jumped.value == 0) _showControls();
      case PlayerState.ended:
        _startTimer?.cancel();
        _stage.value = _Stage.ended;
        _showControls();
      default:
        break;
    }
  }

  // --- Showing and hiding ---------------------------------------------------

  void _showControls() {
    _controlsVisible.value = true;
    _hideSoon();
  }

  void _hideSoon() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_hideAfter, () {
      // A video that is standing still keeps its play button.
      final stage = _stage.value;
      if (_dragged.value == null &&
          (stage == _Stage.playing || stage == _Stage.loading)) {
        _controlsVisible.value = false;
      }
    });
  }

  void _hideControls() {
    _hideTimer?.cancel();
    _controlsVisible.value = false;
  }

  // --- Taps -----------------------------------------------------------------

  void _onTap({required bool forward}) {
    final sameSide = _tappedForward == forward;
    final inStreak = _jumped.value != 0;
    if (sameSide && (inStreak || (_tapTimer?.isActive ?? false))) {
      _tapTimer?.cancel();
      _jump(forward: forward);
      return;
    }
    if (inStreak) _endStreak();
    _tappedForward = forward;
    _tapTimer?.cancel();
    _tapTimer = Timer(_doubleTap, () {
      _tappedForward = null;
      _controlsVisible.value ? _hideControls() : _showControls();
    });
  }

  void _jump({required bool forward}) {
    // Only the "+10s" note shows, not the buttons.
    _hideControls();
    if (_jumped.value == 0) _jumpedFrom = _position.value.inSeconds;
    final wanted = _jumped.value + (forward ? 10 : -10);
    _jumped.value = wanted;
    _seekTo(_jumpedFrom + wanted);
    _streakTimer?.cancel();
    _streakTimer = Timer(_seekStreak, _endStreak);
  }

  void _endStreak() {
    _streakTimer?.cancel();
    _jumped.value = 0;
    _tappedForward = null;
    if (_stage.value == _Stage.paused || _stage.value == _Stage.ended) {
      _showControls();
    }
  }

  void _seekTo(int seconds) {
    final length = _duration.value.inSeconds;
    final target = seconds.clamp(0, length > 0 ? length : seconds.abs());
    _expectPosition(Duration(seconds: target));
    _controller
        .seekTo(seconds: target.toDouble(), allowSeekAhead: true)
        .ignore();
  }

  void _playOrPause() {
    switch (_stage.value) {
      case _Stage.playing:
        _controller.pauseVideo().ignore();
      case _Stage.ended:
        _seekTo(0);
        _controller.playVideo().ignore();
      default:
        _controller.playVideo().ignore();
    }
    _hideSoon();
  }

  static String _clock(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final rest = '${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
    return d.inHours > 0 ? '${d.inHours}:$rest' : rest;
  }

  // --- Drawing --------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return YoutubePlayer(
      key: ObjectKey(_controller),
      controller: _controller,
      aspectRatio: widget.isFullscreen && size.height > 0
          ? size.width / size.height
          : 16 / 9,
      backgroundColor: Colors.black,
      autoFullScreen: false,
      enableFullScreenOnVerticalDrag: false,
      builder: (context, video, _) => Stack(
        fit: StackFit.expand,
        children: [
          video,
          Row(
            children: [
              for (final forward in [false, true])
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _onTap(forward: forward),
                  ),
                ),
            ],
          ),
          ValueListenableBuilder(
            valueListenable: _controlsVisible,
            builder: (_, visible, child) => IgnorePointer(
              ignoring: !visible,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: visible ? 1 : 0,
                child: child,
              ),
            ),
            child: _controls(context),
          ),
          ValueListenableBuilder(
            valueListenable: _jumped,
            builder: (_, seconds, _) => seconds == 0
                ? const SizedBox.shrink()
                : _JumpNote(seconds: seconds),
          ),
          ValueListenableBuilder(
            valueListenable: _stage,
            builder: (_, stage, _) => stage == _Stage.failed
                ? _LoadProblem(onRetry: _retry)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _controls(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x73000000), Color(0x1A000000), Color(0xB3000000)],
              ),
            ),
          ),
        ),
        SafeArea(
          top: widget.isFullscreen,
          bottom: widget.isFullscreen,
          child: Stack(
            children: [
              Positioned(top: 4, right: 6, child: _speedMenu(context)),
              Center(child: _centreButton()),
              Positioned(left: 12, right: 2, bottom: 0, child: _bar(context)),
            ],
          ),
        ),
      ],
    );
  }

  /// Nothing while loading: YouTube draws its own spinner there.
  Widget _centreButton() {
    return ValueListenableBuilder(
      valueListenable: _stage,
      builder: (_, stage, _) {
        final (icon, label) = switch (stage) {
          _Stage.playing => (Icons.pause_rounded, 'Pause'),
          _Stage.paused => (Icons.play_arrow_rounded, 'Play'),
          _Stage.ended => (Icons.replay_rounded, 'Play again'),
          _ => (null, ''),
        };
        if (icon == null) return const SizedBox.shrink();
        return IconButton(
          tooltip: label,
          onPressed: _playOrPause,
          style: IconButton.styleFrom(
            backgroundColor: Colors.black.withValues(alpha: 0.7),
            fixedSize: const Size.square(50),
          ),
          icon: Icon(icon, color: Colors.white, size: 30),
        );
      },
    );
  }

  Widget _speedMenu(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _speed,
      builder: (context, speed, _) => PopupMenuButton<double>(
        tooltip: 'Playback speed',
        initialValue: speed,
        // The buttons stay while the menu is open. They used to vanish under
        // it, and the speed picked was then lost.
        onOpened: () => _hideTimer?.cancel(),
        onCanceled: _hideSoon,
        onSelected: (rate) {
          _speed.value = rate;
          _controller.setPlaybackRate(rate).ignore();
          _hideSoon();
        },
        itemBuilder: (_) => [
          for (final rate in _speeds)
            PopupMenuItem(
              value: rate,
              height: 36,
              child: Text(
                rate == 1 ? 'Normal' : '${rate}x',
                style: context.label.copyWith(
                  fontWeight: rate == speed ? FontWeight.w700 : null,
                  color: rate == speed ? context.colors.primary : null,
                ),
              ),
            ),
        ],
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xs),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: AppRadii.pillAll,
            ),
            child: Row(
              children: [
                const Icon(Icons.speed_rounded, color: Colors.white, size: 17),
                if (speed != 1) ...[
                  const SizedBox(width: 4),
                  Text('${speed}x', style: _white(context)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static TextStyle _white(BuildContext context) => context.caption
      .copyWith(
        fontSize: 11,
        color: Colors.white,
        fontWeight: FontWeight.w600,
      )
      .tabular;

  Widget _bar(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_position, _duration, _dragged]),
      builder: (context, _) {
        final length = _duration.value.inSeconds.toDouble();
        final known = length > 0;
        final at = _dragged.value ?? _position.value.inSeconds.toDouble();
        final now = _clock(Duration(seconds: at.toInt()));
        return Row(
          children: [
            Text(
              known ? '$now / ${_clock(_duration.value)}' : now,
              style: _white(context),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 2.5,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 5.5),
                  overlayShape:
                      const RoundSliderOverlayShape(overlayRadius: 11),
                  disabledThumbColor: Colors.white54,
                ),
                child: Slider(
                  value: known ? at.clamp(0, length) : 0,
                  max: known ? length : 1,
                  activeColor: AppColors.primary,
                  inactiveColor: Colors.white30,
                  // The video jumps once, when the finger lifts.
                  onChanged: known ? (v) => _dragged.value = v : null,
                  onChangeStart: (_) => _hideTimer?.cancel(),
                  onChangeEnd: (v) {
                    _dragged.value = null;
                    _seekTo(v.toInt());
                    _hideSoon();
                  },
                ),
              ),
            ),
            IconButton(
              tooltip: widget.isFullscreen ? 'Exit full screen' : 'Full screen',
              visualDensity: VisualDensity.compact,
              icon: Icon(
                widget.isFullscreen
                    ? Icons.fullscreen_exit_rounded
                    : Icons.fullscreen_rounded,
                color: Colors.white,
                size: 22,
              ),
              onPressed: () {
                widget.onFullscreenChanged(!widget.isFullscreen);
                _hideSoon();
              },
            ),
          ],
        );
      },
    );
  }
}

/// "+10s", "+20s"... on the side that was tapped.
class _JumpNote extends StatelessWidget {
  final int seconds;

  const _JumpNote({required this.seconds});

  @override
  Widget build(BuildContext context) {
    final back = seconds < 0;
    return IgnorePointer(
      child: Align(
        alignment: Alignment(back ? -0.7 : 0.7, 0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.7),
            borderRadius: AppRadii.pillAll,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                back ? Icons.fast_rewind_rounded : Icons.fast_forward_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 4),
              Text(
                '${back ? '' : '+'}${seconds}s',
                style: context.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadProblem extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadProblem({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0F172A),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'The video could not be loaded',
            style: context.label.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSpace.xxs),
          Text(
            'Check your internet and try again.',
            style: context.caption.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: AppSpace.md),
          ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
