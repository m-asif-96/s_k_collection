import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';

/// Material 3 theme pairing Playfair Display headings with Figtree body text.
class AppTheme {
  AppTheme._();

  static TextTheme get _textTheme {
    final base = GoogleFonts.figtreeTextTheme();
    return base.copyWith(
      displayLarge: GoogleFonts.playfairDisplay(
        fontSize: 56,
        fontWeight: FontWeight.w700,
        color: AppColors.brand950,
        height: 1.12,
        letterSpacing: -1.2,
      ),
      displayMedium: GoogleFonts.playfairDisplay(
        fontSize: 42,
        fontWeight: FontWeight.w700,
        color: AppColors.brand950,
        height: 1.18,
        letterSpacing: -0.8,
      ),
      headlineLarge: GoogleFonts.playfairDisplay(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.brand950,
        height: 1.25,
      ),
      headlineMedium: GoogleFonts.playfairDisplay(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: AppColors.slate900,
        height: 1.3,
      ),
      titleLarge: GoogleFonts.figtree(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.slate900,
      ),
      titleMedium: GoogleFonts.figtree(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.brand950,
      ),
      bodyLarge: GoogleFonts.figtree(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.slate700,
        height: 1.6,
      ),
      bodyMedium: GoogleFonts.figtree(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.slate600,
        height: 1.55,
      ),
      bodySmall: GoogleFonts.figtree(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.slate500,
        height: 1.45,
      ),
      labelLarge: GoogleFonts.figtree(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.white,
      colorScheme: const ColorScheme.light(
        primary: AppColors.brand900,
        onPrimary: AppColors.white,
        secondary: AppColors.gold,
        onSecondary: AppColors.obsidian,
        surface: AppColors.white,
        onSurface: AppColors.slate800,
        error: AppColors.danger,
        onError: AppColors.white,
      ),
      textTheme: _textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.brand950,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.slate200,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.slate300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.slate300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.brand600, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
        hintStyle: GoogleFonts.figtree(
          fontSize: 13,
          color: AppColors.slate400,
        ),
        errorStyle: GoogleFonts.figtree(
          fontSize: 12,
          color: AppColors.danger,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brand900,
          foregroundColor: AppColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.figtree(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.brand900,
          side: const BorderSide(color: AppColors.brand300),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.figtree(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.brand700;
          return AppColors.white;
        }),
        side: const BorderSide(color: AppColors.slate300, width: 1.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.brand700;
          return AppColors.slate400;
        }),
      ),
    );
  }
}
