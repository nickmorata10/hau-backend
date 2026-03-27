import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors from Figma design
  static const Color bgDark = Color(0xFF0D1117);
  static const Color bgCard = Color(0xFF161B2E);
  static const Color bgCardLight = Color(0xFF1E2440);
  static const Color accentBlue = Color(0xFF5B6EF5);
  static const Color accentBlueBright = Color(0xFF7B8FF7);
  static const Color accentPurple = Color(0xFF6C63FF);
  static const Color accentGreen = Color(0xFF4CAF50);
  static const Color accentRed = Color(0xFFEF5350);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8892B0);
  static const Color textMuted = Color(0xFF4A5568);
  static const Color borderColor = Color(0xFF2D3561);
  static const Color toggleOn = Color(0xFF5B6EF5);

  static ThemeData get theme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgDark,
        colorScheme: const ColorScheme.dark(
          primary: accentBlue,
          secondary: accentPurple,
          surface: bgCard,
          background: bgDark,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: bgDark,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.pressStart2p(
            color: textPrimary,
            fontSize: 14,
            letterSpacing: 0.5,
          ),
          iconTheme: const IconThemeData(color: textPrimary),
        ),
        textTheme: TextTheme(
          displayLarge: GoogleFonts.pressStart2p(
            color: textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          displayMedium: GoogleFonts.pressStart2p(
            color: textPrimary,
            fontSize: 20,
          ),
          headlineLarge: GoogleFonts.pressStart2p(
            color: textPrimary,
            fontSize: 18,
          ),
          headlineMedium: GoogleFonts.pressStart2p(
            color: textPrimary,
            fontSize: 14,
          ),
          titleLarge: GoogleFonts.exo2(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: GoogleFonts.exo2(
            color: textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          bodyLarge: GoogleFonts.exo2(
            color: textPrimary,
            fontSize: 14,
          ),
          bodyMedium: GoogleFonts.exo2(
            color: textSecondary,
            fontSize: 12,
          ),
          labelSmall: GoogleFonts.exo2(
            color: textMuted,
            fontSize: 11,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: bgCardLight,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: accentBlue, width: 1.5),
          ),
          labelStyle: GoogleFonts.exo2(color: textSecondary, fontSize: 13),
          hintStyle: GoogleFonts.exo2(color: textMuted, fontSize: 13),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentBlue,
            foregroundColor: textPrimary,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.pressStart2p(fontSize: 11),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
        cardTheme: CardThemeData(
          color: bgCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: borderColor, width: 0.5),
          ),
        ),
        drawerTheme: const DrawerThemeData(
          backgroundColor: bgCard,
        ),
      );
}
