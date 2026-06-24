import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/note_model.dart';

/// Centralized design tokens — colors, gradients, text styles.
/// Changing values here updates the look of the entire app.
class AppColors {
  // Brand
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color accent = Color(0xFFFF6584);

  // Light theme surfaces
  static const Color lightBg = Color(0xFFF7F7FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);

  // Dark theme surfaces
  static const Color darkBg = Color(0xFF121218);
  static const Color darkSurface = Color(0xFF1C1C26);
  static const Color darkCard = Color(0xFF22222E);

  // Text
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textSecondaryLight = Color(0xFF6E6E85);
  static const Color textPrimaryDark = Color(0xFFF2F2F7);
  static const Color textSecondaryDark = Color(0xFFA0A0B8);

  // Note tag colors (soft pastel palette)
  static const Map<NoteColor, Color> noteColorsLight = {
    NoteColor.defaultColor: Color(0xFFFFFFFF),
    NoteColor.peach: Color(0xFFFFE8D6),
    NoteColor.mint: Color(0xFFD7F4E6),
    NoteColor.lavender: Color(0xFFE6E0FA),
    NoteColor.sky: Color(0xFFDCEEFB),
    NoteColor.rose: Color(0xFFFCE0E8),
  };

  static const Map<NoteColor, Color> noteColorsDark = {
    NoteColor.defaultColor: Color(0xFF22222E),
    NoteColor.peach: Color(0xFF3A2E26),
    NoteColor.mint: Color(0xFF223830),
    NoteColor.lavender: Color(0xFF2C2840),
    NoteColor.sky: Color(0xFF223240),
    NoteColor.rose: Color(0xFF3A2530),
  };

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF8B7FFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFFFF6584), Color(0xFFFF8FA3)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.lightSurface,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimaryLight,
        displayColor: AppColors.textPrimaryLight,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: AppColors.textPrimaryLight),
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimaryLight),
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        hintStyle: GoogleFonts.poppins(color: AppColors.textSecondaryLight),
      ),
    );


  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.darkSurface,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textPrimaryDark,
        displayColor: AppColors.textPrimaryDark,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: AppColors.textPrimaryDark),
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimaryDark),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        hintStyle: GoogleFonts.poppins(color: AppColors.textSecondaryDark),
      ),
    );
  }
}
