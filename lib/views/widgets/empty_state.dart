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
        padding: const EdgeInsets.all(AppSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpace.lg),
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: context.isDark ? 0.18 : 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 36, color: tone),
              ),
              const SizedBox(height: AppSpace.lg),
              Text(title, style: context.subtitle, textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: AppSpace.sm),
                Text(
                  message!,
                  style: context.bodyMuted,
                  textAlign: TextAlign.center,
                ),
              ],
              if (actionLabel != null) ...[
                const SizedBox(height: AppSpace.xl),
                OutlinedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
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
