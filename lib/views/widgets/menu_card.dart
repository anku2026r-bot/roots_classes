import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import 'app_card.dart';

/// Rows that each open something, in one card with lines between them.
class MenuCard extends StatelessWidget {
  final List<MenuRow> rows;

  const MenuCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      radius: AppRadii.lg,
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: AppSizes.iconTile + AppSpace.md * 2),
            row,
          ],
        ],
      ),
    );
  }
}

class MenuRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const MenuRow({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.lgAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: 7,
        ),
        child: Row(
          children: [
            AppIconTile(icon: icon, color: color),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: context.label.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (subtitle != null)
                    Text(subtitle!, style: context.caption.tabular),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.palette.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
