import 'package:flutter/material.dart';

/// Visual identity taken from the RideCard presentation:
/// deep navy, a working blue, green for "help / confirmed", amber for
/// "attention", on a white ground with softly tinted panels.
///
/// Type: Source Serif 4 for headings (the deck's serif titles) and
/// Atkinson Hyperlegible for everything else: a typeface designed by the
/// Braille Institute for readers with low vision.
class RC {
  static const navy = Color(0xFF0E2A6B);
  static const navyDeep = Color(0xFF0A1F52);
  static const blue = Color(0xFF1F4BA5);
  static const panel = Color(0xFFF1F4FA);
  static const line = Color(0xFFDCE2EE);
  static const green = Color(0xFF17703A);
  static const greenPanel = Color(0xFFE4F3E9);
  static const amber = Color(0xFFA9670F);
  static const amberPanel = Color(0xFFFFF2D4);
  static const ink = Color(0xFF141B2D);
  static const muted = Color(0xFF586176);
  static const ground = Colors.white;

  static const textFamily = 'Atkinson';
  static const displayFamily = 'SourceSerif';
}

/// Serif display style. Source Serif 4 is a variable font, so the weight is
/// set on its axis as well.
TextStyle display(double size, {Color color = RC.navy, double weight = 700}) => TextStyle(
      fontFamily: RC.displayFamily,
      fontSize: size,
      height: 1.1,
      letterSpacing: -0.3,
      color: color,
      fontWeight: weight >= 700 ? FontWeight.w700 : FontWeight.w600,
      fontVariations: [FontVariation('wght', weight)],
    );

const small = TextStyle(fontSize: 14, color: RC.muted, height: 1.25);
const body = TextStyle(fontSize: 16, color: RC.ink, height: 1.35);
const strong = TextStyle(fontSize: 18, color: RC.ink, fontWeight: FontWeight.w700, height: 1.25);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: RC.navy,
    primary: RC.navy,
    secondary: RC.blue,
    surface: RC.ground,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: RC.textFamily,
    scaffoldBackgroundColor: RC.ground,
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: const DividerThemeData(color: RC.line, thickness: 1, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: RC.navy,
        disabledBackgroundColor: RC.line,
        disabledForegroundColor: RC.muted,
        minimumSize: const Size.fromHeight(60),
        textStyle:
            const TextStyle(fontFamily: RC.textFamily, fontSize: 19, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: RC.blue,
        minimumSize: const Size(48, 48),
        textStyle:
            const TextStyle(fontFamily: RC.textFamily, fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: RC.ground,
      surfaceTintColor: Colors.transparent,
      indicatorColor: RC.panel,
      height: 72,
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected) ? RC.navy : RC.muted,
            size: 26,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontFamily: RC.textFamily,
            fontSize: 14,
            color: s.contains(WidgetState.selected) ? RC.navy : RC.muted,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w400,
          )),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: RC.navyDeep,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: RC.ground,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: const DialogTheme(
      backgroundColor: RC.ground,
      surfaceTintColor: Colors.transparent,
    ),
  );
}
