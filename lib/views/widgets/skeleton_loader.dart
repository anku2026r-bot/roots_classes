import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

/// The grey placeholder shown in a card's place while it loads.
class SkeletonCard extends StatelessWidget {
  final double height;

  const SkeletonCard({super.key, this.height = 180});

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
      margin: const EdgeInsets.only(bottom: AppSpace.lg),
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: palette.inputFill,
        borderRadius: AppRadii.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          block(120, 18),
          const SizedBox(height: AppSpace.md),
          block(double.infinity, 22),
          const SizedBox(height: AppSpace.sm),
          block(220, 14, opacity: 0.6),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              block(90, 24),
              block(100, 36),
            ],
          ),
        ],
      ),
    );
  }
}
