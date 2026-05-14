import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'quotepro_design_tokens.dart';

ThemeData buildQuoteProTheme([Brightness brightness = Brightness.dark]) {
  final isDark = brightness == Brightness.dark;
  final background = isDark
      ? QuoteProColors.graphite
      : QuoteProColors.lightBackground;
  final surface = isDark
      ? QuoteProColors.graphiteRaised
      : QuoteProColors.lightSurface;
  final elevated = isDark
      ? QuoteProColors.graphiteElevated
      : const Color(0xFFF6F6F6);
  final foreground = isDark ? QuoteProColors.ink : QuoteProColors.clientInk;
  final muted = isDark ? QuoteProColors.ink60 : QuoteProColors.lightMuted;
  final line = isDark ? QuoteProColors.line : QuoteProColors.lightLine;
  final primary = isDark ? QuoteProColors.primary : QuoteProColors.lightPrimary;
  final onPrimary = isDark ? QuoteProColors.clientInk : Colors.white;
  final overlayStyle = isDark
      ? SystemUiOverlayStyle.light
      : SystemUiOverlayStyle.dark;

  final base = ThemeData(
    brightness: brightness,
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: QuoteProColors.hotPink,
      onSecondary: QuoteProColors.ink,
      error: const Color(0xFFFF6B6B),
      onError: QuoteProColors.ink,
      surface: surface,
      onSurface: foreground,
    ),
  );

  final textTheme = GoogleFonts.interTextTheme(base.textTheme).copyWith(
    displayLarge: GoogleFonts.spaceGrotesk(
      textStyle: base.textTheme.displayLarge,
      color: foreground,
      fontSize: 58,
      fontWeight: FontWeight.w800,
      height: 0.88,
      letterSpacing: -2.6,
    ),
    displayMedium: GoogleFonts.spaceGrotesk(
      textStyle: base.textTheme.displayMedium,
      color: foreground,
      fontSize: 42,
      fontWeight: FontWeight.w800,
      height: 0.94,
      letterSpacing: -1.9,
    ),
    headlineMedium: GoogleFonts.spaceGrotesk(
      textStyle: base.textTheme.headlineMedium,
      color: foreground,
      fontSize: 31,
      fontWeight: FontWeight.w800,
      height: 1,
      letterSpacing: -0.9,
    ),
    titleLarge: GoogleFonts.inter(
      textStyle: base.textTheme.titleLarge,
      color: foreground,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.2,
      fontSize: 18,
    ),
    bodyLarge: GoogleFonts.inter(
      textStyle: base.textTheme.bodyLarge,
      color: muted,
      fontSize: 17,
      height: 1.42,
    ),
    bodyMedium: GoogleFonts.inter(
      textStyle: base.textTheme.bodyMedium,
      color: muted,
      fontSize: 15.5,
      height: 1.42,
    ),
    labelSmall: GoogleFonts.ibmPlexMono(
      textStyle: base.textTheme.labelSmall,
      color: muted,
      fontSize: 11.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.8,
      height: 1.2,
    ),
    labelMedium: GoogleFonts.ibmPlexMono(
      textStyle: base.textTheme.labelMedium,
      color: muted,
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.5,
      height: 1.2,
    ),
  );

  return base.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: foreground,
      centerTitle: true,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: overlayStyle,
      titleTextStyle: GoogleFonts.ibmPlexMono(
        color: foreground,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(QuoteProRadius.md),
        side: BorderSide(color: line),
      ),
      margin: EdgeInsets.zero,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: primary,
        foregroundColor: onPrimary,
        textStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w900,
          fontSize: 14.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        foregroundColor: foreground,
        side: BorderSide(color: line),
        backgroundColor: elevated,
        textStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w800,
          fontSize: 14.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: elevated,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      labelStyle: textTheme.labelSmall?.copyWith(color: muted),
      hintStyle: textTheme.bodyMedium?.copyWith(color: muted),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    ),
    dividerTheme: DividerThemeData(color: line),
    listTileTheme: ListTileThemeData(
      iconColor: muted,
      textColor: foreground,
      titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 15.5),
      subtitleTextStyle: textTheme.bodyMedium?.copyWith(fontSize: 13.5),
    ),
  );
}
