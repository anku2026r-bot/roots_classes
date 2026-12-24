import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import 'bouncing_pressable.dart';

/// The app's primary button.
///
/// Colour, padding, height, corner and label style all come from
/// `elevatedButtonTheme` in app_theme.dart - this widget only adds the press
/// bounce, the loading spinner and the optional leading icon.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final double height;
  final double borderRadius;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.height = AppSizes.button,
    this.borderRadius = AppRadii.md,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onPressed != null && !isLoading;

    final child = ElevatedButton(
      onPressed: isEnabled ? onPressed : null,
      // Only the caller's own overrides are set here; everything left null
      // falls through to the theme.
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        minimumSize: Size(0, height),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: AppSpace.sm),
                ],
                Text(text),
              ],
            ),
    );

    final button = SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height,
      child: child,
    );

    if (!isEnabled) return button;

    return BouncingPressable(
      lowerBound: 0.96,
      borderRadius: BorderRadius.circular(borderRadius),
      child: button,
    );
  }
}
