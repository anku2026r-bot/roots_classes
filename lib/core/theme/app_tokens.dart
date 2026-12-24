import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// ---------------------------------------------------------------------------
/// Design tokens.
///
/// One place for every spacing, corner, shadow and duration in the app.
/// Before this file there were 33 different font sizes, 17 different corner
/// radii and 11 different shadow blurs, each chosen screen by screen. If you
/// need a value that is not here, add it here rather than inline.
/// ---------------------------------------------------------------------------

/// Spacing. Every gap in the app is one of these, so changing one here makes
/// every screen tighter or looser together.
class AppSpace {
  AppSpace._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 18;
  static const double xxl = 24;
  static const double huge = 36;

  /// The side margin for page content on a phone.
  static const double pageGutter = lg;
}

/// Corner radii. Four steps, plus a pill.
class AppRadii {
  AppRadii._();

  /// Chips, small badges, tags.
  static const double sm = 8;

  /// Inputs and buttons.
  static const double md = 10;

  /// Cards and tiles - the most common one.
  static const double lg = 12;

  /// Bottom sheets, dialogs, hero panels.
  static const double xl = 18;

  /// Fully rounded.
  static const double pill = 999;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
  static BorderRadius get pillAll => BorderRadius.circular(pill);

  /// Top-only, for bottom sheets.
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}

/// Shadows.
///
/// Each one is two layers: a tight close shadow that reads as contact, and a
/// wide faint one that reads as lift. A single blurry shadow is what made the
/// old cards look smudged rather than raised.
///
/// On a dark background a shadow is nearly invisible, so in dark mode these
/// return nothing and the card's border does the work instead.
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> none = [];

  /// Resting cards and tiles.
  static List<BoxShadow> card(bool isDark) {
    if (isDark) return none;
    return const [
      BoxShadow(
        color: Color(0x0D0A1628), // 5%
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x140A1628), // 8%
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ];
  }

  /// Something deliberately lifted: a hero panel, a pressed-forward card.
  static List<BoxShadow> raised(bool isDark) {
    if (isDark) return none;
    return const [
      BoxShadow(
        color: Color(0x0F0A1628),
        blurRadius: 3,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x1F0A1628),
        blurRadius: 24,
        offset: Offset(0, 10),
      ),
    ];
  }

  /// Floating above the page: bottom bars, sheets, snack surfaces.
  static List<BoxShadow> overlay(bool isDark) {
    return [
      BoxShadow(
        color: isDark ? const Color(0x66000000) : const Color(0x1A0A1628),
        blurRadius: 28,
        offset: const Offset(0, -2),
      ),
    ];
  }

  /// A coloured glow, for a primary call to action.
  static List<BoxShadow> glow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.28),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];
}

/// The standard height of the things a student taps, the same on every screen.
class AppSizes {
  AppSizes._();

  /// A button on a page or in a bottom bar.
  static const double button = 42;

  /// A button inside a card.
  static const double buttonSmall = 32;

  /// The icon square at the start of a row.
  static const double iconTile = 36;
}

/// Motion. Durations and curves, so animations feel like one app.
class AppMotion {
  AppMotion._();

  /// A press, a ripple, a colour change.
  static const Duration fast = Duration(milliseconds: 150);

  /// The default: expanding a panel, swapping a tab.
  static const Duration normal = Duration(milliseconds: 250);

  /// A page or sheet moving in.
  static const Duration slow = Duration(milliseconds: 400);

  /// Comes to rest naturally. Use this for almost everything.
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// A little overshoot, for a success tick or a reward.
  static const Curve bounce = Curves.easeOutBack;
}

/// Screen-size breakpoints.
///
/// This replaces the same three-line MediaQuery block that was copy-pasted
/// into seven files.
class AppBreakpoints {
  AppBreakpoints._();

  static const double tablet = 640;
  static const double desktop = 1024;
}

/// Light and dark surface colours, grouped so a widget can read the right one
/// without writing an `isDark ? ... : ...` branch. There were 713 of those.
class AppPalette {
  final Color background;
  final Color surface;
  final Color card;
  final Color border;
  final Color inputFill;
  final Color textPrimary;
  final Color textSecondary;

  /// A faint tint of the brand colour, for selected rows and quiet highlights.
  final Color primarySoft;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.card,
    required this.border,
    required this.inputFill,
    required this.textPrimary,
    required this.textSecondary,
    required this.primarySoft,
  });

  static const AppPalette light = AppPalette(
    background: AppColors.backgroundLight,
    surface: AppColors.surfaceLight,
    card: AppColors.cardLight,
    border: AppColors.borderLight,
    inputFill: AppColors.inputFillLight,
    textPrimary: AppColors.textPrimaryLight,
    textSecondary: AppColors.textSecondaryLight,
    primarySoft: Color(0xFFEAF3FF),
  );

  static const AppPalette dark = AppPalette(
    background: AppColors.backgroundDark,
    surface: AppColors.surfaceDark,
    card: AppColors.cardDark,
    border: AppColors.borderDark,
    inputFill: AppColors.inputFillDark,
    textPrimary: AppColors.textPrimaryDark,
    textSecondary: AppColors.textSecondaryDark,
    primarySoft: Color(0xFF14294A),
  );
}

/// Shortcuts so a widget can reach the design system in one word.
///
/// Instead of:
///   final isDark = Theme.of(context).brightness == Brightness.dark;
///   Text('Hi', style: GoogleFonts.someFont(fontSize: 15, color: isDark ? ...))
/// write:
///   Text('Hi', style: context.body)
extension AppContextX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  /// Surface and text colours for the current light/dark mode.
  AppPalette get palette => isDark ? AppPalette.dark : AppPalette.light;

  ColorScheme get colors => Theme.of(this).colorScheme;

  /// [color] for an icon or text on this theme's cards. The accents are picked
  /// for white, and are too dark to read on a dark card.
  Color readable(Color color) =>
      isDark ? Color.lerp(color, Colors.white, 0.38)! : color;

  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isTablet => screenWidth >= AppBreakpoints.tablet && screenWidth < AppBreakpoints.desktop;
  bool get isDesktop => screenWidth >= AppBreakpoints.desktop;
  bool get isPhone => screenWidth < AppBreakpoints.tablet;

  /// A narrow phone (iPhone SE and similar). Worth checking before using a
  /// two-column row.
  bool get isCompactPhone => screenWidth < 360;

  // --- The type scale -------------------------------------------------------
  // Seven roles. Everything in the app is one of these.

  TextTheme get _text => Theme.of(this).textTheme;

  /// Hero numbers and the largest headline on a page.
  TextStyle get display => _text.displaySmall!;

  /// A screen title.
  TextStyle get headline => _text.headlineSmall!;

  /// A section title, a card title.
  TextStyle get title => _text.titleLarge!;

  /// A sub-heading, a list-row title.
  TextStyle get subtitle => _text.titleMedium!;

  /// A compact title, for a tight space such as an app bar with a second line
  /// under it. Same weight as [subtitle], two points smaller.
  TextStyle get titleSmall => _text.titleSmall!;

  /// Normal reading text.
  TextStyle get body => _text.bodyMedium!;

  /// Normal reading text, quieter. For supporting lines and descriptions.
  TextStyle get bodyMuted => _text.bodyMedium!.copyWith(
        color: palette.textSecondary,
      );

  /// Buttons, chips, tabs.
  TextStyle get label => _text.labelLarge!;

  /// Meta text: timestamps, counts, footnotes.
  TextStyle get caption => _text.labelSmall!;
}

/// Figures that line up in a column - marks, ranks, prices, timers.
///
/// Without this, a running exam timer visibly jitters as the digits change
/// width.
extension AppNumericText on TextStyle {
  TextStyle get tabular => copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}
