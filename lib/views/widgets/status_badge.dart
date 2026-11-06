import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import 'app_card.dart';

enum BadgeType {
  free,
  enrolled,
  purchased,
  locked,
  live,
  category,
}

/// A status pill: "Free", "Enrolled", "Live".
///
/// This is now a thin wrapper over [AppBadge] - it only chooses the colour and
/// icon for the status; the padding, corner, tint and text style belong to
/// AppBadge. The old version also hardcoded light-mode backgrounds, which made
/// these pills unreadable in dark mode.
class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeType type;

  const StatusBadge({
    super.key,
    required this.label,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final (Color tone, IconData? icon) = switch (type) {
      BadgeType.free => (
          AppColors.success,
          Icons.check_circle_outline_rounded,
        ),
      BadgeType.enrolled || BadgeType.purchased => (
          const Color(0xFF0284C7), // Sky 600
          Icons.verified_rounded,
        ),
      BadgeType.locked => (
          context.palette.textSecondary,
          Icons.lock_outline_rounded,
        ),
      BadgeType.live => (
          AppColors.error,
          Icons.fiber_manual_record_rounded,
        ),
      BadgeType.category => (context.colors.primary, null),
    };

    return AppBadge(label: label, color: tone, icon: icon);
  }
}
