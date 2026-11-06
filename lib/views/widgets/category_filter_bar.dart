import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import 'bouncing_pressable.dart';

/// A horizontal row of category pills, one of them selected.
class CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = context.colors.primary;

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = cat == selectedCategory;

          return BouncingPressable(
            onTap: () => onSelected(cat),
            lowerBound: 0.92,
            child: AnimatedContainer(
              duration: AppMotion.normal,
              curve: AppMotion.enter,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.sm,
              ),
              decoration: BoxDecoration(
                color: isSelected ? accent : palette.surface,
                borderRadius: AppRadii.pillAll,
                border: Border.all(
                  color: isSelected ? accent : palette.border,
                ),
                boxShadow: isSelected ? AppShadows.glow(accent) : null,
              ),
              child: Center(
                child: Text(
                  cat,
                  style: context.label.copyWith(
                    color: isSelected ? Colors.white : palette.textSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
