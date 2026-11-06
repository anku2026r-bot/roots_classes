import 'package:flutter/material.dart';

/// The one place that decides how an exam stream looks.
///
/// This used to be `_getCategoryGradient` / `_getCategoryIcon`, copy-pasted
/// into three screens. The copies had drifted - a Foundation batch was indigo
/// on the Classes tab and grey on Home, because the Home copy had no
/// Foundation branch. One course should look the same everywhere, so there is
/// now one definition.
class CategoryStyle {
  final List<Color> gradient;
  final IconData icon;

  /// A flat colour for small marks: a dot, a chip, a thin rule.
  Color get solid => gradient.last;

  const CategoryStyle({required this.gradient, required this.icon});

  static const _jee = CategoryStyle(
    gradient: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF2563EB)],
    icon: Icons.architecture_rounded,
  );

  static const _neet = CategoryStyle(
    gradient: [Color(0xFF064E3B), Color(0xFF065F46), Color(0xFF059669)],
    icon: Icons.biotech_rounded,
  );

  static const _foundation = CategoryStyle(
    gradient: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
    icon: Icons.school_rounded,
  );

  static const _board = CategoryStyle(
    gradient: [Color(0xFF7C2D12), Color(0xFF9A3412), Color(0xFFEA580C)],
    icon: Icons.menu_book_rounded,
  );

  static const _gate = CategoryStyle(
    gradient: [Color(0xFF581C87), Color(0xFF7E22CE), Color(0xFF9333EA)],
    icon: Icons.computer_rounded,
  );

  static const _fallback = CategoryStyle(
    gradient: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF334155)],
    icon: Icons.auto_stories_rounded,
  );

  /// Works out the style from a category label such as
  /// "Engineering (JEE)" or "Foundation (8-10)".
  factory CategoryStyle.of(String category) {
    final c = category.toUpperCase();
    if (c.contains('JEE') || c.contains('ENGINEERING')) return _jee;
    if (c.contains('NEET') || c.contains('MEDICAL')) return _neet;
    if (c.contains('FOUNDATION') ||
        c.contains('10') ||
        c.contains('9') ||
        c.contains('8')) {
      return _foundation;
    }
    if (c.contains('BOARD') || c.contains('CUET')) return _board;
    if (c.contains('GATE')) return _gate;
    return _fallback;
  }

  LinearGradient get linearGradient => LinearGradient(
        colors: gradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}
