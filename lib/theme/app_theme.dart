import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const _ink = Color(0xFF14213D);

/// Colors that change between light and dark mode. Read them with `context.colors`.
/// The rest of the color on the page comes from each app's own brand color.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  final Color paper;
  final Color surface;
  final Color ink;
  final Color slate;
  final Color line;
  final Color prose;
  final Color button;
  final Color onButton;
  final Color frame;
  final Color screenTop;
  final Color screenBottom;
  final Color live;
  final Color liveBackground;
  final Color progress;
  final Color progressBackground;
  final Color danger;
  final Color shadow;

  /// Strength of the moving clouds of color behind the first section.
  final double glow;

  const AppColors({
    required this.paper,
    required this.surface,
    required this.ink,
    required this.slate,
    required this.line,
    required this.prose,
    required this.button,
    required this.onButton,
    required this.frame,
    required this.screenTop,
    required this.screenBottom,
    required this.live,
    required this.liveBackground,
    required this.progress,
    required this.progressBackground,
    required this.danger,
    required this.shadow,
    required this.glow,
  });

  static const light = AppColors(
    paper: Color(0xFFF5F7FA),
    surface: Color(0xFFFFFFFF),
    ink: _ink,
    slate: Color(0xFF5B6478),
    line: Color(0xFFDCE1EA),
    prose: Color(0xFF2E3A55),
    button: _ink,
    onButton: Color(0xFFFFFFFF),
    frame: _ink,
    screenTop: Color(0xFFE9EEF7),
    screenBottom: Color(0xFFF8FAFD),
    live: Color(0xFF15803D),
    liveBackground: Color(0xFFDCFCE7),
    progress: Color(0xFF92400E),
    progressBackground: Color(0xFFFEF3C7),
    danger: Color(0xFFDC2626),
    shadow: Color(0x7314213D),
    glow: 0.32,
  );

  static const dark = AppColors(
    paper: Color(0xFF0E1526),
    surface: Color(0xFF16203A),
    ink: Color(0xFFE8ECF5),
    slate: Color(0xFF9AA6BF),
    line: Color(0xFF26314F),
    prose: Color(0xFFC9D1E2),
    button: Color(0xFFE8ECF5),
    onButton: Color(0xFF0E1526),
    frame: Color(0xFF05080F),
    screenTop: Color(0xFF1A2542),
    screenBottom: Color(0xFF111A30),
    live: Color(0xFF4ADE80),
    liveBackground: Color(0x244ADE80),
    progress: Color(0xFFFBBF24),
    progressBackground: Color(0x24FBBF24),
    danger: Color(0xFFF87171),
    shadow: Color(0xCC000000),
    glow: 0.30,
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    // Blends every color, so switching between light and dark mode fades smoothly
    return AppColors(
      paper: Color.lerp(paper, other.paper, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      slate: Color.lerp(slate, other.slate, t)!,
      line: Color.lerp(line, other.line, t)!,
      prose: Color.lerp(prose, other.prose, t)!,
      button: Color.lerp(button, other.button, t)!,
      onButton: Color.lerp(onButton, other.onButton, t)!,
      frame: Color.lerp(frame, other.frame, t)!,
      screenTop: Color.lerp(screenTop, other.screenTop, t)!,
      screenBottom: Color.lerp(screenBottom, other.screenBottom, t)!,
      live: Color.lerp(live, other.live, t)!,
      liveBackground: Color.lerp(liveBackground, other.liveBackground, t)!,
      progress: Color.lerp(progress, other.progress, t)!,
      progressBackground: Color.lerp(progressBackground, other.progressBackground, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      glow: lerpDouble(glow, other.glow, t)!,
    );
  }
}

abstract final class AppTheme {
  /// How long switching between light and dark mode takes.
  static const switchDuration = Duration(milliseconds: 500);

  static const whatsapp = Color(0xFF25D366);
  static const onWhatsapp = Color(0xFF0B3D20);

  static final ThemeData light = _build(Brightness.light, AppColors.light);
  static final ThemeData dark = _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final base = ThemeData(
      brightness: brightness,
      // Same control sizes on desktop and phones
      visualDensity: VisualDensity.standard,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB), brightness: brightness).copyWith(
        primary: colors.button,
        onPrimary: colors.onButton,
        surface: colors.paper,
        onSurface: colors.ink,
        onSurfaceVariant: colors.slate,
        secondaryContainer: colors.button,
        onSecondaryContainer: colors.onButton,
        outline: colors.line,
        error: colors.danger,
      ),
      scaffoldBackgroundColor: colors.paper,
      extensions: [colors],
      appBarTheme: AppBarTheme(backgroundColor: colors.paper, surfaceTintColor: Colors.transparent),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: colors.surface),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? colors.onButton : colors.slate),
        trackColor: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.selected) ? colors.button : colors.surface),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? Colors.transparent : colors.slate,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.button,
          foregroundColor: colors.onButton,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: sans(16, colors.onButton, weight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.ink,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          side: BorderSide(color: colors.ink, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: sans(16, colors.ink, weight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: sans(16, colors.slate.withValues(alpha: 0.8), height: 1.5),
        labelStyle: sans(16, colors.slate),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        border: _inputBorder(colors.line),
        enabledBorder: _inputBorder(colors.line),
        focusedBorder: _inputBorder(colors.ink),
        errorBorder: _inputBorder(colors.danger),
        focusedErrorBorder: _inputBorder(colors.danger),
      ),
    );
    return base.copyWith(textTheme: GoogleFonts.instrumentSansTextTheme(base.textTheme));
  }

  static OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: 1.5),
  );
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  double get screenWidth => MediaQuery.sizeOf(this).width;

  /// Phone layout.
  bool get isSmall => screenWidth <= 640;

  /// Room for side-by-side columns.
  bool get isWide => screenWidth > 960;

  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}

/// White or ink, whichever reads better on [background].
Color onBrand(Color background) {
  final luminance = background.computeLuminance();
  final onWhite = 1.05 / (luminance + 0.05);
  final onInk = (luminance + 0.05) / (_ink.computeLuminance() + 0.05);
  return onWhite >= onInk ? Colors.white : _ink;
}

/// Like CSS color-mix: [amount] of [color] over [base].
Color mix(Color color, double amount, Color base) => Color.lerp(base, color, amount)!;

/// Set while the site is in Arabic: the Latin fonts have no Arabic letters, so Arabic text falls back to
/// IBM Plex Sans Arabic in body text and Cairo in headings. Latin words on the Arabic page keep their usual fonts.
bool useArabicFonts = false;

/// Loads the fonts before they're shown, so text doesn't change shape right after it appears.
Future<void> loadFonts() async {
  for (final weight in const [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700]) {
    sans(16, _ink, weight: weight);
  }
  for (final weight in const [FontWeight.w600, FontWeight.w700, FontWeight.w800]) {
    display(16, _ink, weight: weight);
  }
  await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 3), onTimeout: () => const []);
}

// These load the exact weight; `copyWith(fontWeight:)` on a google_fonts style would fake the bold.

TextStyle sans(double size, Color color, {FontWeight weight = FontWeight.w400, double height = 1.5}) {
  final style = GoogleFonts.instrumentSans(fontSize: size, color: color, fontWeight: weight, height: height, letterSpacing: 0);
  if (!useArabicFonts) return style;
  return style.copyWith(fontFamilyFallback: [GoogleFonts.ibmPlexSansArabic(fontWeight: weight).fontFamily!]);
}

TextStyle display(double size, Color color, {FontWeight weight = FontWeight.w700, double height = 1.1}) {
  if (useArabicFonts) {
    // Arabic letters join up, so no tightened spacing, and they need taller lines
    return GoogleFonts.bricolageGrotesque(
      fontSize: size,
      color: color,
      fontWeight: weight,
      height: height < 1.4 ? height + 0.25 : height,
      letterSpacing: 0,
    ).copyWith(fontFamilyFallback: [GoogleFonts.cairo(fontWeight: weight).fontFamily!]);
  }
  return GoogleFonts.bricolageGrotesque(
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: height,
    letterSpacing: size * (size > 36 ? -0.03 : -0.015),
  );
}
