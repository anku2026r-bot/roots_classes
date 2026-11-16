import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_tokens.dart';

class AppLogo extends StatelessWidget {
  final double iconSize;
  final bool showTagline;
  final bool isCompact;

  const AppLogo({
    super.key,
    this.iconSize = 56,
    this.showTagline = true,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    // The wordmark is a one-off: heavier and wider-tracked than any text role.
    final wordmark = context.headline.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: 1.2,
    );
    final emblemRadius = BorderRadius.circular(iconSize * 0.28);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Brand Icon Emblem
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: emblemRadius,
            border: Border.all(
              color: context.isDark
                  ? Colors.white.withValues(alpha: 0.15)
                  : Colors.black.withValues(alpha: 0.08),
              width: 0.8,
            ),
          ),
          child: ClipRRect(
            borderRadius: emblemRadius,
            child: Padding(
              padding: EdgeInsets.all(iconSize * 0.08),
              child: Image.asset(
                'assets/images/roots_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Center(
                  child: Icon(
                    Icons.school_rounded,
                    color: AppColors.primary,
                    size: iconSize * 0.54,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!isCompact) ...[
          const SizedBox(height: AppSpace.md),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ROOTS ',
                style: wordmark.copyWith(
                  color: context.isDark
                      ? context.palette.textPrimary
                      : AppColors.primary,
                ),
              ),
              Text(
                'CLASSES',
                style: wordmark.copyWith(color: AppColors.accent),
              ),
            ],
          ),
          if (showTagline) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              AppStrings.appTagline,
              textAlign: TextAlign.center,
              style: context.caption.copyWith(fontSize: 12),
            ),
          ],
        ],
      ],
    );
  }
}
