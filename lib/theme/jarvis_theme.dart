import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// JARVIS hologram palette.
abstract final class J {
  static const bg0 = Color(0xFF01030A);
  static const bg1 = Color(0xFF020A18);
  static const bg2 = Color(0xFF031327);
  static const panel = Color(0xB8041224);
  static const panelSolid = Color(0xFF061426);

  static const arc = Color(0xFF38BDF8);
  static const arcHot = Color(0xFF7DD3FC);
  static const ice = Color(0xFFE0F2FE);
  static const deep = Color(0xFF0369A1);

  static const line = Color(0x407DD3FC);
  static const lineSoft = Color(0x227DD3FC);
  static const muted = Color(0xFF8FB8D6);

  static const danger = Color(0xFFF87171);
  static const warn = Color(0xFFFBBF24);
  static const ok = Color(0xFF34D399);
}

/// Orbitron has no Cyrillic, so it is reserved for Latin labels and digits.
abstract final class JText {
  static TextStyle display({
    double size = 16,
    FontWeight weight = FontWeight.w700,
    Color color = J.ice,
    double spacing = 3,
  }) =>
      GoogleFonts.orbitron(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: spacing,
      );

  static TextStyle heading({
    double size = 20,
    FontWeight weight = FontWeight.w500,
    Color color = J.ice,
    double spacing = 0.5,
    List<Shadow>? shadows,
  }) =>
      GoogleFonts.exo2(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: spacing,
        height: 1.15,
        shadows: shadows,
      );

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = J.ice,
  }) =>
      GoogleFonts.exo2(fontSize: size, fontWeight: weight, color: color);

  static TextStyle mono({
    double size = 12,
    Color color = J.muted,
    double spacing = 0.6,
    FontWeight weight = FontWeight.w400,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: size,
        color: color,
        letterSpacing: spacing,
        fontWeight: weight,
      );

  static const glow = [
    Shadow(color: Color(0x997DD3FC), blurRadius: 18),
  ];
}

ThemeData buildJarvisTheme() {
  final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  final textTheme = GoogleFonts.exo2TextTheme(base.textTheme).apply(
    bodyColor: J.ice,
    displayColor: J.ice,
  );

  final radius = BorderRadius.circular(12);
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: c, width: w),
      );

  final buttonText = JText.mono(size: 12, color: J.ice, spacing: 1.6,
      weight: FontWeight.w600);

  return base.copyWith(
    textTheme: textTheme,
    scaffoldBackgroundColor: J.bg1,
    canvasColor: J.panelSolid,
    colorScheme: const ColorScheme.dark(
      primary: J.arc,
      onPrimary: J.bg0,
      secondary: J.arcHot,
      onSecondary: J.bg0,
      surface: J.panelSolid,
      onSurface: J.ice,
      error: J.danger,
      onError: J.bg0,
      outline: J.line,
      surfaceTint: Colors.transparent,
    ),
    splashFactory: InkSparkle.splashFactory,
    cardTheme: CardThemeData(
      color: J.panel,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: J.line),
      ),
    ),
    listTileTheme: ListTileThemeData(
      textColor: J.ice,
      iconColor: J.arcHot,
      subtitleTextStyle: JText.body(size: 13, color: J.muted),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0x0F38BDF8),
      labelStyle: JText.body(size: 14, color: J.muted),
      floatingLabelStyle: JText.mono(size: 12, color: J.arcHot, spacing: 1.2),
      hintStyle: JText.body(size: 14, color: J.muted.withValues(alpha: 0.6)),
      border: border(J.line),
      enabledBorder: border(J.line),
      focusedBorder: border(J.arcHot, 1.4),
      errorBorder: border(J.danger),
      focusedErrorBorder: border(J.danger, 1.4),
      disabledBorder: border(J.lineSoft),
      prefixIconColor: J.arcHot,
      suffixIconColor: J.arcHot,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0x3338BDF8),
        foregroundColor: J.ice,
        disabledBackgroundColor: const Color(0x1438BDF8),
        disabledForegroundColor: J.muted,
        textStyle: buttonText,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: J.arcHot),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: J.arcHot,
        textStyle: buttonText,
        side: const BorderSide(color: J.line),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: J.arcHot,
        textStyle: buttonText,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: J.arcHot),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0x1438BDF8),
      side: const BorderSide(color: J.line),
      labelStyle: JText.mono(size: 12, color: J.ice),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xF2061426),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: J.line),
      ),
      titleTextStyle: JText.heading(size: 19),
      contentTextStyle: JText.body(color: J.muted),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xF2072036),
      contentTextStyle: JText.mono(size: 12.5, color: J.ice),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: J.line),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: J.arcHot,
      linearTrackColor: J.lineSoft,
      circularTrackColor: J.lineSoft,
    ),
    dividerTheme: const DividerThemeData(color: J.lineSoft),
    popupMenuTheme: const PopupMenuThemeData(color: J.panelSolid),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: J.arcHot,
      selectionColor: Color(0x557DD3FC),
      selectionHandleColor: J.arcHot,
    ),
  );
}
