import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData buildTempleTheme({required Brightness brightness}) {
  final base = ColorScheme.fromSeed(
    seedColor: const Color(0xFF8B1538),
    brightness: brightness,
    primary: const Color(0xFF8B1538),
    secondary: const Color(0xFFC9A227),
  );
  return ThemeData(
    colorScheme: base,
    useMaterial3: true,
    brightness: brightness,
    textTheme: GoogleFonts.notoSansDevanagariTextTheme(),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: base.surface,
      foregroundColor: base.onSurface,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
