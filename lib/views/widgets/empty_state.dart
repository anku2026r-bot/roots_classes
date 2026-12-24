import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

/// What a screen shows when there is nothing to show.
///
/// This block was written out four times across the app. Having it in one
/// place also means a screen with no data can say so honestly instead of
/// falling back to made-up sample content.
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData actionIcon;

  /// Tints the icon with the error colour, for a failure rather than an
  /// ordinary empty list.
  final bool isError;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.refresh_rounded,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final tone = isError ? context.colors.error : context.palette.textSecondary;

    return Center(
      child: SingleChildScrollView(
        // Always scrollable, so an EmptyState inside a RefreshIndicator still
        // lets the pull-to-refresh drag through. Without this, a tab that is
        // empty or erroring - exactly when a student wants to retry - cannot
        // be pulled down.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpace.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpace.lg),
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: context.isDark ? 0.18 : 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 26, color: tone),
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                title,
                style: context.subtitle.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              if (message != null) ...[
                const SizedBox(height: 4),
                Text(
                  message!,
                  style: context.caption.copyWith(
                    fontSize: 12.5,
                    height: 1.45,
                    color: context.palette.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              if (actionLabel != null) ...[
                const SizedBox(height: AppSpace.md),
                OutlinedButton.icon(
                  onPressed: onAction,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: Icon(actionIcon, size: 16),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
