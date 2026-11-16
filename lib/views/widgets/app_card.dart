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

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg),
    this.onTap,
    this.raised = false,
    this.selected = false,
    this.hasShadow = false,
    this.color,
    this.radius = AppRadii.lg,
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
          color: selected ? context.colors.primary : palette.border,
          width: selected ? 1.5 : 1,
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

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xs,
      ),
      decoration: BoxDecoration(
        color: solid ? tone : tone.withValues(alpha: context.isDark ? 0.22 : 0.10),
        borderRadius: AppRadii.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: solid ? Colors.white : tone),
            const SizedBox(width: AppSpace.xs),
          ],
          Text(
            label,
            style: context.caption
                .copyWith(
                  color: solid ? Colors.white : tone,
                  fontWeight: FontWeight.w700,
                )
                .tabular,
          ),
        ],
      ),
    );
  }
}
