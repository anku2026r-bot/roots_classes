import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';
import 'bouncing_pressable.dart';

/// A horizontal row of category pills, one of them selected.
class CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  /// Lets the row scroll out to the screen edges.
  final EdgeInsetsGeometry padding;

  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = context.colors.primary;

    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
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
              ),
              decoration: BoxDecoration(
                color: isSelected ? accent : palette.surface,
                borderRadius: AppRadii.pillAll,
                border: Border.all(
                  color: isSelected ? accent : palette.border,
                ),
              ),
              child: Center(
                child: Text(
                  cat,
                  style: context.label.copyWith(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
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
