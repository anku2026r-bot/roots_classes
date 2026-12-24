import 'package:flutter/material.dart';
import 'skeleton_loader.dart';

/// A picture from the server, decoded no larger than it is drawn. The course
/// thumbnails are close to 1 MB each at full size.
class NetworkPhoto extends StatelessWidget {
  final String? url;

  /// Shown instead of a picture that is missing or broken.
  final Widget placeholder;
  final BoxFit fit;
  final Alignment alignment;

  const NetworkPhoto({
    super.key,
    required this.url,
    required this.placeholder,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final link = url?.trim() ?? '';
    if (link.isEmpty) return placeholder;

    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth.isFinite ? box.maxWidth : 400.0;
        return Image.network(
          link,
          fit: fit,
          alignment: alignment,
          width: double.infinity,
          height: double.infinity,
          cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).ceil(),
          excludeFromSemantics: true,
          frameBuilder: (_, child, frame, alreadyLoaded) =>
              alreadyLoaded || frame != null ? child : const PhotoShimmer(),
          errorBuilder: (_, _, _) => placeholder,
        );
      },
    );
  }
}
