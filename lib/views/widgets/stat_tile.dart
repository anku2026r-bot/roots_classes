import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

/// A single figure with a label under it: "94.8% / Attendance".
///
/// The same idea existed three times - `_buildMetricCol` in the profile,
/// `_QuickStatPill` in the drawer and `_StatItem` in the hero banner - each
/// with its own sizes. This is the one version.
///
/// The value uses tabular figures, so a row of these does not jiggle when a
/// number changes.
class StatTile extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;

  /// Colours the ICON, to say which figure this is. It deliberately does not
  /// recolour the number: a row of figures in four different colours reads as
  /// noise, and the number is what you want to read first.
  final Color? tone;

  /// Override the number's own colour. Rarely needed.
  final Color? valueColor;

  /// White text, for use on a coloured or photographic background.
  final bool onDark;

  const StatTile({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.tone,
    this.valueColor,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final valueColor = this.valueColor ??
        (onDark ? Colors.white : context.palette.textPrimary);
    final labelColor = onDark
        ? Colors.white.withValues(alpha: 0.75)
        : context.palette.textSecondary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 18, color: tone ?? valueColor),
          const SizedBox(height: AppSpace.xs),
        ],
        Text(
          value,
          style: context.title.copyWith(color: valueColor).tabular,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: AppSpace.xxs),
        Text(
          label,
          style: context.caption.copyWith(color: labelColor),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
