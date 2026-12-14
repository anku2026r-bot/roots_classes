import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import 'app_tokens.dart';

/// The app's two themes, both built from the same tokens and the same type
/// scale, so light and dark cannot drift apart.
///
/// Screens should read type and colour from the theme (see the shortcuts in
/// app_tokens.dart: context.title, context.body, context.palette) rather than
/// building their own TextStyle.
class AppTheme {
  AppTheme._();

  // ---------------------------------------------------------------------------
  // One type scale, used by both themes.
  // ---------------------------------------------------------------------------
  /// The app's typeface. Change these two lines and the whole app follows.
  ///
  /// This was Outfit - a geometric display face with tight tracking and narrow
  /// counters. Fine for a headline, cramped at the 13-16px sizes most of this
  /// app is made of, which is why the UI read as compact. Plus Jakarta Sans
  /// has a taller x-height and more open apertures, so it reads larger and
  /// calmer at the same point size, and its figures are clearer for marks,
  /// ranks and prices.
  ///
  /// NOTE: Plus Jakarta Sans has no Devanagari. If Hindi content arrives,
  /// switch these two lines to Poppins or Noto Sans, which cover both scripts.
  static TextStyle _font({
    required double size,
    required FontWeight weight,
    double? spacing,
    double? height,
    Color? color,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      letterSpacing: spacing,
      height: height,
      color: color,
    );
  }

  static TextTheme _baseFontTheme(TextTheme base) =>
      GoogleFonts.plusJakartaSansTextTheme(base);

  static TextTheme _textTheme(TextTheme base, AppPalette palette) {
    final primary = palette.textPrimary;
    final secondary = palette.textSecondary;

    TextStyle style({
      required double size,
      required FontWeight weight,
      double? spacing,
      double? height,
      Color? color,
    }) {
      return _font(
        size: size,
        weight: weight,
        spacing: spacing,
        height: height,
        color: color ?? primary,
      );
    }

    // The scale is deliberately looser than it was: a point or two larger at
    // reading sizes, noticeably more line height, and the negative tracking
    // pulled back towards zero. Tight tracking is what made dense screens feel
    // squeezed.
    return _baseFontTheme(base).copyWith(
      // Hero numbers and the biggest headline on a page.
      displayLarge: style(size: 40, weight: FontWeight.w800, spacing: -0.8, height: 1.15),
      displayMedium: style(size: 36, weight: FontWeight.w800, spacing: -0.6, height: 1.16),
      displaySmall: style(size: 32, weight: FontWeight.w800, spacing: -0.4, height: 1.18),

      // Screen titles.
      headlineLarge: style(size: 28, weight: FontWeight.w700, spacing: -0.3, height: 1.25),
      headlineMedium: style(size: 26, weight: FontWeight.w700, spacing: -0.2, height: 1.26),
      headlineSmall: style(size: 24, weight: FontWeight.w700, spacing: -0.2, height: 1.28),

      // Section and card titles.
      titleLarge: style(size: 21, weight: FontWeight.w700, height: 1.3),
      titleMedium: style(size: 18, weight: FontWeight.w600, height: 1.35),
      titleSmall: style(size: 16, weight: FontWeight.w600, height: 1.4),

      // Reading text.
      bodyLarge: style(size: 17, weight: FontWeight.w400, height: 1.6),
      bodyMedium: style(size: 16, weight: FontWeight.w400, height: 1.55),
      bodySmall: style(size: 14, weight: FontWeight.w400, height: 1.5, color: secondary),

      // Buttons, chips, tabs, meta text.
      labelLarge: style(size: 14.5, weight: FontWeight.w600, spacing: 0.15),
      labelMedium: style(size: 13.5, weight: FontWeight.w600, spacing: 0.15),
      labelSmall: style(size: 12.5, weight: FontWeight.w500, spacing: 0.3, color: secondary),
    );
  }

  // ---------------------------------------------------------------------------
  // Shared pieces, so the two themes only differ by colour.
  // ---------------------------------------------------------------------------
  static InputDecorationTheme _inputTheme(AppPalette palette, Color focus) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: AppRadii.mdAll,
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecorationTheme(
      filled: true,
      fillColor: palette.inputFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 11,
      ),
      border: border(palette.border),
      enabledBorder: border(palette.border),
      focusedBorder: border(focus, 1.8),
      errorBorder: border(AppColors.error, 1.5),
      focusedErrorBorder: border(AppColors.error, 1.8),
      hintStyle: _font(
        size: 13.5,
        weight: FontWeight.w400,
        color: palette.textSecondary.withValues(alpha: 0.7),
      ),
      labelStyle: _font(
        size: 13.5,
        weight: FontWeight.w500,
        color: palette.textSecondary,
      ),
      errorStyle: _font(
        size: 11.5,
        weight: FontWeight.w500,
        color: AppColors.error,
      ),
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    required AppPalette palette,
    required ColorScheme colorScheme,
  }) {
    final base = brightness == Brightness.dark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    final text = _textTheme(base.textTheme, palette);
    final isDark = brightness == Brightness.dark;
    final accent = colorScheme.primary;

    return base.copyWith(
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: colorScheme,
      textTheme: text,
      primaryTextTheme: text,

      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SmoothPageTransitionsBuilder(),
          TargetPlatform.iOS: SmoothPageTransitionsBuilder(),
          TargetPlatform.windows: SmoothPageTransitionsBuilder(),
          TargetPlatform.macOS: SmoothPageTransitionsBuilder(),
          TargetPlatform.linux: SmoothPageTransitionsBuilder(),
        },
      ),

      inputDecorationTheme: _inputTheme(palette, accent),

      appBarTheme: AppBarTheme(
        backgroundColor: palette.surface,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 50,
        centerTitle: false,
        titleTextStyle: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),

      cardTheme: CardThemeData(
        color: palette.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.lgAll,
          side: BorderSide(color: palette.border),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: palette.border,
          disabledForegroundColor: palette.textSecondary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: AppSpace.lg,
          ),
          // Buttons sit in rows of two or three, so they must be allowed to
          // shrink rather than push a Row into an overflow.
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
          textStyle: text.labelLarge?.copyWith(fontSize: 14),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.border),
          padding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: AppSpace.md,
          ),
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
          textStyle: text.labelLarge?.copyWith(fontSize: 13.5),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.smAll),
        ),
      ),

      chipTheme: ChipThemeData(
        showCheckmark: false,
        backgroundColor: palette.inputFill,
        selectedColor: palette.primarySoft,
        side: BorderSide(color: palette.border),
        labelStyle: text.labelMedium!,
        secondaryLabelStyle: text.labelMedium!.copyWith(color: accent),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.sm,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.pillAll),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        indicatorColor: palette.primarySoft,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          // Five tabs share the bar, so "My Learnings" has about 80pt to fit
          // in. At 13 it wrapped onto two lines. Tab labels are conventionally
          // smaller than body text for exactly this reason.
          return _font(
            size: selected ? 11.5 : 11.5,
            weight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accent : palette.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? accent : palette.textSecondary,
          );
        }),
      ),

      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        dividerHeight: 0,
        labelColor: accent,
        unselectedLabelColor: palette.textSecondary,
        labelStyle: text.labelLarge!.copyWith(fontSize: 14.5),
        unselectedLabelStyle: text.labelLarge!.copyWith(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
        ),
        indicatorSize: TabBarIndicatorSize.tab,
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTop),
        showDragHandle: true,
        dragHandleColor: palette.border,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.xlAll),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium,
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.cardDark : AppColors.textPrimaryLight,
        contentTextStyle: text.bodyMedium!.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
        insetPadding: const EdgeInsets.all(AppSpace.lg),
      ),

      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: 1,
        space: 1,
      ),

      listTileTheme: ListTileThemeData(
        iconColor: palette.textSecondary,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
      ),

      iconTheme: IconThemeData(color: palette.textSecondary, size: 22),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: palette.inputFill,
        circularTrackColor: palette.inputFill,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : palette.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : palette.inputFill,
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? accent : Colors.transparent,
        ),
        side: BorderSide(color: palette.border, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.cardDark : AppColors.textPrimaryLight,
          borderRadius: AppRadii.smAll,
        ),
        textStyle: text.labelSmall!.copyWith(color: Colors.white),
      ),
    );
  }

  static ThemeData get lightTheme => _build(
        brightness: Brightness.light,
        palette: AppPalette.light,
        colorScheme: const ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.accent,
          onSecondary: Colors.white,
          tertiary: AppColors.brandYellow,
          surface: AppColors.surfaceLight,
          onSurface: AppColors.textPrimaryLight,
          error: AppColors.error,
          onError: Colors.white,
          outline: AppColors.borderLight,
        ),
      );

  static ThemeData get darkTheme => _build(
        brightness: Brightness.dark,
        palette: AppPalette.dark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryLight,
          onPrimary: Colors.white,
          secondary: AppColors.accentLight,
          onSecondary: Colors.white,
          tertiary: AppColors.brandYellow,
          surface: AppColors.surfaceDark,
          onSurface: AppColors.textPrimaryDark,
          error: AppColors.accentLight,
          onError: Colors.white,
          outline: AppColors.borderDark,
        ),
      );
}

/// A fluid, physics-driven page transitions builder providing iOS/Android
/// modern slide & fade navigation curves across the entire application.
class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: AppMotion.enter,
      reverseCurve: AppMotion.exit,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.06, 0.0),
        end: Offset.zero,
      ).animate(curvedAnimation),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curvedAnimation),
        child: child,
      ),
    );
  }
}
