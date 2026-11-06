import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

/// The heading above a home-page section.
///
/// The same block - a short coloured bar, a small caps label, a big title and
/// a grey subtitle - was written out separately in five section files. This is
/// that block, once.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;

  /// Optional "See all" style action on the right.
  final String? actionLabel;
  final VoidCallback? onAction;

  final Color? accent;
  final TextAlign align;

  const SectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.accent,
    this.align = TextAlign.start,
  });

  @override
  Widget build(BuildContext context) {
    final tone = accent ?? context.colors.primary;
    final centred = align == TextAlign.center;

    final heading = Column(
      crossAxisAlignment:
          centred ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: tone,
                  borderRadius: AppRadii.pillAll,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Text(
                eyebrow!.toUpperCase(),
                style: context.caption.copyWith(
                  color: tone,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
        ],
        Text(title, style: context.headline, textAlign: align),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpace.xs),
          Text(subtitle!, style: context.bodyMuted, textAlign: align),
        ],
      ],
    );

    if (actionLabel == null) return heading;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: heading),
        const SizedBox(width: AppSpace.sm),
        TextButton(
          onPressed: onAction,
          child: Text(actionLabel!),
        ),
      ],
    );
  }
}
