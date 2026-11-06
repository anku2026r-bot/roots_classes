import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/validators.dart';

class PasswordStrengthBar extends StatelessWidget {
  final String password;

  const PasswordStrengthBar({
    super.key,
    required this.password,
  });

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) {
      return const SizedBox.shrink();
    }

    final strength = Validators.evaluatePassword(password);

    Color color;
    if (strength.score >= 0.8) {
      color = AppColors.success;
    } else if (strength.score >= 0.6) {
      color = AppColors.accent;
    } else if (strength.score >= 0.4) {
      color = AppColors.warning;
    } else {
      color = AppColors.error;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpace.sm),
        // Progress Meter & Label
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: AppRadii.pillAll,
                child: LinearProgressIndicator(
                  value: strength.score,
                  minHeight: 5,
                  backgroundColor: context.palette.border,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Text(
              strength.label,
              style: context.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        // Criteria Checklist
        Wrap(
          spacing: AppSpace.md,
          runSpacing: AppSpace.xs,
          children: [
            _buildCriterionItem(context, '8+ chars', strength.hasMinLength),
            _buildCriterionItem(context, 'Uppercase (A-Z)', strength.hasUppercase),
            _buildCriterionItem(context, 'Number (0-9)', strength.hasDigit),
            _buildCriterionItem(context, 'Special symbol', strength.hasSpecialChar),
          ],
        ),
      ],
    );
  }

  Widget _buildCriterionItem(BuildContext context, String label, bool isMet) {
    final activeColor =
        isMet ? AppColors.success : context.palette.textSecondary;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isMet ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 13,
          color: activeColor,
        ),
        const SizedBox(width: AppSpace.xs),
        Text(
          label,
          style: context.caption.copyWith(
            color: activeColor,
            fontWeight: isMet ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
