import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import 'app_card.dart';

/// Sweeps a soft light across the grey shapes in [child] while a page loads.
///
/// One of these goes around a whole group of [SkeletonBox]es, so the light
/// crosses them together. It stands still when the phone has animations off.
class Shimmer extends StatefulWidget {
  final Widget child;

  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final light = Colors.white.withValues(alpha: context.isDark ? 0.10 : 0.65);
    final clear = Colors.white.withValues(alpha: 0);
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _sweep,
          child: widget.child,
          builder: (_, child) => ShaderMask(
            // Only the grey shapes catch the light, not the gaps between them.
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              begin: const Alignment(-1, -0.2),
              end: const Alignment(1, 0.2),
              colors: [clear, light, clear],
              stops: const [0.05, 0.5, 0.95],
              transform: _Slide(_sweep.value * 2 - 1),
            ).createShader(bounds),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _Slide extends GradientTransform {
  final double by;

  const _Slide(this.by);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * by, 0, 0);
}

/// One grey shape: a line of text, a picture or a button still to come.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;

  const SkeletonBox({super.key, this.width, this.height, this.radius = 5});

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.isDark
              ? const Color(0xFF2B3F60)
              : const Color(0xFFE4E9F1),
          borderRadius: BorderRadius.circular(radius),
        ),
      );
}

/// Fills a picture's place with the moving light until it arrives.
class PhotoShimmer extends StatelessWidget {
  const PhotoShimmer({super.key});

  @override
  Widget build(BuildContext context) => const Shimmer(
        child: SkeletonBox(
          width: double.infinity,
          height: double.infinity,
          radius: 0,
        ),
      );
}

/// Stands in for a row: a picture or an icon, then two lines of text.
class SkeletonRow extends StatelessWidget {
  /// The size of what is at the start of the row.
  final Size leading;
  final bool inCard;

  const SkeletonRow({
    super.key,
    this.leading = const Size.square(AppSizes.iconTile),
    this.inCard = true,
  });

  @override
  Widget build(BuildContext context) {
    final row = Shimmer(
      child: Row(
        children: [
          SkeletonBox(
            width: leading.width,
            height: leading.height,
            radius: AppRadii.sm,
          ),
          const SizedBox(width: AppSpace.md),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.85,
                  child: SkeletonBox(height: 12),
                ),
                SizedBox(height: AppSpace.sm),
                FractionallySizedBox(
                  widthFactor: 0.5,
                  child: SkeletonBox(height: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return inCard
        ? AppCard(radius: AppRadii.lg, child: row)
        : Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: 7,
            ),
            child: row,
          );
  }
}

/// A page of [SkeletonRow]s, in place of a spinner in an empty page.
class SkeletonList extends StatelessWidget {
  final Size leading;
  final bool inCard;

  const SkeletonList({
    super.key,
    this.leading = const Size.square(AppSizes.iconTile),
    this.inCard = true,
  });

  /// For a list of lectures, whose rows start with a video picture.
  const SkeletonList.videos({super.key})
      : leading = videoThumbnailSize,
        inCard = false;

  @override
  Widget build(BuildContext context) => ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: inCard ? AppSpace.lg : 0,
          vertical: AppSpace.lg,
        ),
        itemCount: 6,
        separatorBuilder: (_, _) =>
            SizedBox(height: inCard ? AppSpace.md : 0),
        itemBuilder: (_, _) => SkeletonRow(leading: leading, inCard: inCard),
      );
}

/// A lecture's picture in a list, 16:9.
const videoThumbnailSize = Size(112, 63);
