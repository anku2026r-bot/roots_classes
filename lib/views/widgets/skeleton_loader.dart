import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

/// The grey placeholder shown in a card's place while it loads.
class SkeletonCard extends StatelessWidget {
  final double height;
  final EdgeInsetsGeometry? margin;

  const SkeletonCard({
    super.key,
    this.height = 146,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    Widget block(double width, double blockHeight, {double opacity = 1}) {
      return Container(
        width: width,
        height: blockHeight,
        decoration: BoxDecoration(
          color: palette.border.withValues(alpha: opacity),
          borderRadius: AppRadii.smAll,
        ),
      );
    }

    return Container(
      height: height,
      margin: margin,
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: palette.inputFill,
        borderRadius: AppRadii.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          block(90, 14),
          const SizedBox(height: AppSpace.sm),
          block(double.infinity, 16),
          const SizedBox(height: 6),
          block(160, 12, opacity: 0.6),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              block(70, 18),
              block(84, 26),
            ],
          ),
        ],
      ),
    );
  }
}
