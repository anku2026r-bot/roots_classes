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
                width: 3,
                height: 12,
                decoration: BoxDecoration(
                  color: tone,
                  borderRadius: AppRadii.pillAll,
                ),
              ),
              const SizedBox(width: AppSpace.xs),
              Text(
                eyebrow!.toUpperCase(),
                style: context.caption.copyWith(
                  fontSize: 10.5,
                  color: tone,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
        ],
        Text(
          title,
          style: context.subtitle.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: context.caption.copyWith(
              color: context.palette.textSecondary,
            ),
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );

    if (actionLabel == null) return heading;

    return Row(
      children: [
        Expanded(child: heading),
        const SizedBox(width: AppSpace.sm),
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 30),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
          ),
          onPressed: onAction,
          child: Text(actionLabel!),
        ),
      ],
    );
  }
}
