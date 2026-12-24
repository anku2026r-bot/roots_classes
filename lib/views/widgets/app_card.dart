import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

/// The app's one card.
///
/// A hairline border plus a soft two-layer shadow in light mode; in dark mode
/// the border alone, because a shadow does not read on a dark background.
/// Every list tile, panel and section box should be one of these rather than a
/// hand-rolled Container with its own radius and blur.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  /// A deliberately lifted card - a hero panel, a featured course.
  final bool raised;

  /// Draw the brand colour as the border, for a selected card.
  final bool selected;

  /// Whether to render a drop shadow (defaults to false for modern flat UI).
  final bool hasShadow;

  final Color? color;
  final double radius;
  final double? borderWidth;
  final Color? borderColor;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.md),
    this.onTap,
    this.raised = false,
    this.selected = false,
    this.hasShadow = false,
    this.color,
    this.radius = AppRadii.md,
    this.borderWidth,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final borderRadius = BorderRadius.circular(radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? palette.card,
        borderRadius: borderRadius,
        border: Border.all(
          color: selected
              ? context.colors.primary
              : (borderColor ?? palette.border),
          width: selected ? 1.5 : (borderWidth ?? 1),
        ),
        boxShadow: hasShadow
            ? (raised
                ? AppShadows.raised(context.isDark)
                : AppShadows.card(context.isDark))
            : AppShadows.none,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: padding ?? EdgeInsets.zero,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// An icon on a soft square of its own colour, at the start of a row.
class AppIconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const AppIconTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = AppSizes.iconTile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDark ? 0.24 : 0.12),
        borderRadius: AppRadii.mdAll,
      ),
      child: Icon(icon, color: context.readable(color), size: size * 0.5),
    );
  }
}

/// A small pill of text: "NEW", "4.8 ★", "Paid", "Live".
class AppBadge extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;

  /// Solid background instead of a tint.
  final bool solid;

  const AppBadge({
    super.key,
    required this.label,
    this.color,
    this.icon,
    this.solid = false,
  });

  @override
  Widget build(BuildContext context) {
    final tone = color ?? context.colors.primary;
    final ink = solid ? Colors.white : context.readable(tone);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: solid ? tone : tone.withValues(alpha: context.isDark ? 0.22 : 0.10),
        borderRadius: AppRadii.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: ink),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: context.caption
                .copyWith(
                  fontSize: 10,
                  color: ink,
                  fontWeight: FontWeight.w700,
                )
                .tabular,
          ),
        ],
      ),
    );
  }
}

/// Compact metadata chip (e.g. "12 Live", "40 Mins", "100 Marks").
class AppMetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const AppMetaChip({
    super.key,
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final tone = color ?? context.palette.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: context.palette.inputFill,
        borderRadius: AppRadii.smAll,
        border: Border.all(color: context.palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: tone),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.caption.copyWith(
              fontSize: 10.5,
              color: tone,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable compact footer row for course/test cards: Price + Action button.
class AppCardFooter extends StatelessWidget {
  final bool isFree;
  final double price;
  final double originalPrice;
  final String? subtitle;
  final String actionLabel;
  final Color? actionColor;
  final VoidCallback onAction;

  const AppCardFooter({
    super.key,
    required this.isFree,
    required this.price,
    this.originalPrice = 0,
    this.subtitle,
    required this.actionLabel,
    this.actionColor,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final priceColor = isFree
        ? const Color(0xFF10B981)
        : context.colors.primary;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.caption.copyWith(fontSize: 10),
                ),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    isFree ? 'FREE' : '₹${price.toInt()}',
                    style: context.label
                        .copyWith(
                          fontWeight: FontWeight.w800,
                          color: priceColor,
                        )
                        .tabular,
                  ),
                  if (!isFree && originalPrice > price) ...[
                    const SizedBox(width: 5),
                    Text(
                      '₹${originalPrice.toInt()}',
                      style: context.caption
                          .copyWith(
                            fontSize: 10,
                            decoration: TextDecoration.lineThrough,
                          )
                          .tabular,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        ElevatedButton(
          onPressed: onAction,
          style: ElevatedButton.styleFrom(
            backgroundColor: actionColor,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 30),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
            textStyle: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
