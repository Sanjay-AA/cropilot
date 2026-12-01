import 'package:flutter/material.dart';

/// Design tokens extracted from the Cropilot Figma file (Hdnw84pycjtF0RmCHfQ8Ju),
/// including the Home frame (node 210:35).
class AppColors {
  const AppColors._();

  // Brand & Primary Greens
  static const Color primary = Color(0xFF1C8D48);
  static const Color primaryDark = Color(0xFF146A36);
  static const Color primaryTint = Color(0xFFE6F8ED);
  static const Color primaryBorder = Color(0xFFC5E8CE);

  // Neutrals & Text
  static const Color textPrimary = Color(0xFF171717);
  static const Color textDark = Color(0xFF0F172A);
  static const Color textSlate = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF525252);
  static const Color textMuted = Color(0xFF737373);
  static const Color textLight = Color(0xFF94A3B8);

  // Surfaces & Borders
  static const Color white = Color(0xFFFFFFFF);
  static const Color bgApp = Color(0xFFF6F6FA);
  static const Color bgSoft = Color(0xFFF3F4F6);
  static const Color border = Color(0xFFF1F5F9);
  static const Color borderInput = Color(0xFFE8E8ED);

  // Semantic & Accents
  static const Color blue = Color(0xFF1B68B2);
  static const Color amber = Color(0xFFE65100);
  static const Color error = Color(0xFFDC2626);
  static const Color errorTint = Color(0xFFFEF2F2);
}

class AppSpacing {
  const AppSpacing._();

  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

class AppRadii {
  const AppRadii._();

  static const double sm = 6;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double card = 24;
  static const double pill = 9999;
}

class AppTheme {
  const AppTheme._();

  static const String displayFont = 'Plus Jakarta Sans';
  static const String bodyFont = 'Inter';

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      fontFamily: bodyFont,
      scaffoldBackgroundColor: AppColors.bgApp,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.white,
        error: AppColors.error,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontFamily: displayFont,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          color: AppColors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: displayFont,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: bodyFont,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: bodyFont,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
        bodySmall: TextStyle(
          fontFamily: bodyFont,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: AppColors.textMuted,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        hintStyle: const TextStyle(
          fontSize: 13,
          color: AppColors.textLight,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.borderInput),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.borderInput),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          textStyle: const TextStyle(
            fontFamily: bodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
