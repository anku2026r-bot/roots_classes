import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_tokens.dart';

/// A wrapper widget that gives any child a satisfying bouncy press animation
/// and tactile haptic feedback when tapped.
class BouncingPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double lowerBound;
  final Duration duration;
  final bool enableHaptics;
  final BorderRadius? borderRadius;

  const BouncingPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.lowerBound = 0.95,
    this.duration = AppMotion.fast,
    this.enableHaptics = true,
    this.borderRadius,
  });

  @override
  State<BouncingPressable> createState() => _BouncingPressableState();
}

class _BouncingPressableState extends State<BouncingPressable>
    with SingleTickerProviderStateMixin {
  /// Stands in for the press animation until the card is actually pressed.
  ///
  /// Every card in the Home and Classes grids used to build an
  /// AnimationController - and therefore a Ticker the scheduler has to track -
  /// just to sit still. A ProxyAnimation costs nothing, reads as 0.0 (so the
  /// scale below is exactly 1.0) and is swapped onto the real controller on the
  /// first press. Because the AnimatedBuilder listens to the proxy, the swap
  /// takes effect in the same frame as the tap: no rebuild, no dropped frame,
  /// and the durations and curves are unchanged.
  final ProxyAnimation _press = ProxyAnimation();

  late final Animation<double> _scaleAnimation = Tween<double>(
    begin: 1.0,
    end: widget.lowerBound,
  ).animate(_press);

  AnimationController? _controller;

  AnimationController _pressController() {
    final existing = _controller;
    if (existing != null) return existing;

    final created = AnimationController(
      vsync: this,
      duration: widget.duration,
      reverseDuration: AppMotion.normal,
    );
    _press.parent = CurvedAnimation(
      parent: created,
      curve: AppMotion.enter,
      reverseCurve: AppMotion.bounce,
    );
    _controller = created;
    return created;
  }

  @override
  void dispose() {
    _press.parent = null;
    _controller?.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.onTap != null || widget.onLongPress != null) {
      if (widget.enableHaptics) {
        HapticFeedback.lightImpact();
      }
      _pressController().forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.onTap != null || widget.onLongPress != null) {
      _controller?.reverse();
    }
  }

  void _onTapCancel() {
    if (widget.onTap != null || widget.onLongPress != null) {
      _controller?.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null && widget.onLongPress == null) {
      return widget.child;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            alignment: Alignment.center,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// A smooth entrance animation for screen headers, cards, and list tiles.
class AnimatedFadeSlide extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final Duration delay;
  final Offset offset;

  const AnimatedFadeSlide({
    super.key,
    required this.child,
    this.duration = AppMotion.slow,
    this.delay = Duration.zero,
    this.offset = const Offset(0, 0.08),
  });

  @override
  State<AnimatedFadeSlide> createState() => _AnimatedFadeSlideState();
}

class _AnimatedFadeSlideState extends State<AnimatedFadeSlide>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: AppMotion.enter);
    _slideAnimation = Tween<Offset>(
      begin: widget.offset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: AppMotion.enter));

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.child,
      ),
    );
  }
}
