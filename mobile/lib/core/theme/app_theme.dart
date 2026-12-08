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

@immutable
class AppThemeTokens extends ThemeExtension<AppThemeTokens> {
  const AppThemeTokens({
    required this.isDark,
    required this.bgApp,
    required this.surface,
    required this.surfaceSoft,
    required this.border,
    required this.borderInput,
    required this.primary,
    required this.primaryDark,
    required this.primaryTint,
    required this.primaryBorder,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.textLight,
    required this.blue,
    required this.amber,
    required this.error,
    required this.errorTint,
    required this.heroDayStart,
    required this.heroDayEnd,
    required this.heroNightStart,
    required this.heroNightEnd,
  });

  final bool isDark;
  final Color bgApp;
  final Color surface;
  final Color surfaceSoft;
  final Color border;
  final Color borderInput;
  final Color primary;
  final Color primaryDark;
  final Color primaryTint;
  final Color primaryBorder;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color textLight;
  final Color blue;
  final Color amber;
  final Color error;
  final Color errorTint;
  final Color heroDayStart;
  final Color heroDayEnd;
  final Color heroNightStart;
  final Color heroNightEnd;

  static const light = AppThemeTokens(
    isDark: false,
    bgApp: AppColors.bgApp,
    surface: AppColors.white,
    surfaceSoft: AppColors.bgSoft,
    border: AppColors.border,
    borderInput: AppColors.borderInput,
    primary: AppColors.primary,
    primaryDark: AppColors.primaryDark,
    primaryTint: AppColors.primaryTint,
    primaryBorder: AppColors.primaryBorder,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textMuted: AppColors.textMuted,
    textLight: AppColors.textLight,
    blue: AppColors.blue,
    amber: AppColors.amber,
    error: AppColors.error,
    errorTint: AppColors.errorTint,
    heroDayStart: Color(0xFF198743),
    heroDayEnd: Color(0xFF0E5329),
    heroNightStart: Color(0xFF12233E),
    heroNightEnd: Color(0xFF091426),
  );

  static const dark = AppThemeTokens(
    isDark: true,
    bgApp: Color(0xFF0E1411),
    surface: Color(0xFF17201C),
    surfaceSoft: Color(0xFF202B26),
    border: Color(0xFF2A3831),
    borderInput: Color(0xFF35463E),
    primary: Color(0xFF36C96E),
    primaryDark: Color(0xFF74E49D),
    primaryTint: Color(0xFF183324),
    primaryBorder: Color(0xFF28583D),
    textPrimary: Color(0xFFF1F5F3),
    textSecondary: Color(0xFFC8D3CC),
    textMuted: Color(0xFF97A69E),
    textLight: Color(0xFF728279),
    blue: Color(0xFF60A5FA),
    amber: Color(0xFFFB923C),
    error: Color(0xFFF87171),
    errorTint: Color(0xFF3B1B1D),
    heroDayStart: Color(0xFF176938),
    heroDayEnd: Color(0xFF0C3B20),
    heroNightStart: Color(0xFF101D33),
    heroNightEnd: Color(0xFF08101E),
  );

  @override
  AppThemeTokens copyWith({
    bool? isDark,
    Color? bgApp,
    Color? surface,
    Color? surfaceSoft,
    Color? border,
    Color? borderInput,
    Color? primary,
    Color? primaryDark,
    Color? primaryTint,
    Color? primaryBorder,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? textLight,
    Color? blue,
    Color? amber,
    Color? error,
    Color? errorTint,
    Color? heroDayStart,
    Color? heroDayEnd,
    Color? heroNightStart,
    Color? heroNightEnd,
  }) {
    return AppThemeTokens(
      isDark: isDark ?? this.isDark,
      bgApp: bgApp ?? this.bgApp,
      surface: surface ?? this.surface,
      surfaceSoft: surfaceSoft ?? this.surfaceSoft,
      border: border ?? this.border,
      borderInput: borderInput ?? this.borderInput,
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      primaryTint: primaryTint ?? this.primaryTint,
      primaryBorder: primaryBorder ?? this.primaryBorder,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      textLight: textLight ?? this.textLight,
      blue: blue ?? this.blue,
      amber: amber ?? this.amber,
      error: error ?? this.error,
      errorTint: errorTint ?? this.errorTint,
      heroDayStart: heroDayStart ?? this.heroDayStart,
      heroDayEnd: heroDayEnd ?? this.heroDayEnd,
      heroNightStart: heroNightStart ?? this.heroNightStart,
      heroNightEnd: heroNightEnd ?? this.heroNightEnd,
    );
  }

  @override
  AppThemeTokens lerp(ThemeExtension<AppThemeTokens>? other, double t) {
    if (other is! AppThemeTokens) return this;
    return AppThemeTokens(
      isDark: t < 0.5 ? isDark : other.isDark,
      bgApp: Color.lerp(bgApp, other.bgApp, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSoft: Color.lerp(surfaceSoft, other.surfaceSoft, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderInput: Color.lerp(borderInput, other.borderInput, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      primaryTint: Color.lerp(primaryTint, other.primaryTint, t)!,
      primaryBorder: Color.lerp(primaryBorder, other.primaryBorder, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      textLight: Color.lerp(textLight, other.textLight, t)!,
      blue: Color.lerp(blue, other.blue, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorTint: Color.lerp(errorTint, other.errorTint, t)!,
      heroDayStart: Color.lerp(heroDayStart, other.heroDayStart, t)!,
      heroDayEnd: Color.lerp(heroDayEnd, other.heroDayEnd, t)!,
      heroNightStart: Color.lerp(heroNightStart, other.heroNightStart, t)!,
      heroNightEnd: Color.lerp(heroNightEnd, other.heroNightEnd, t)!,
    );
  }
}

extension AppThemeBuildContextX on BuildContext {
  AppThemeTokens get appColors =>
      Theme.of(this).extension<AppThemeTokens>() ?? AppThemeTokens.light;
}

class AppTheme {
  const AppTheme._();

  static const String displayFont = 'Plus Jakarta Sans';
  static const String bodyFont = 'Inter';
  static const String tamilFont = 'NotoSansTamil';
  static const String devanagariFont = 'NotoSansDevanagari';

  static String fontForLocale(Locale? locale) {
    switch (locale?.languageCode) {
      case 'ta':
        return tamilFont;
      case 'hi':
        return devanagariFont;
      default:
        return bodyFont;
    }
  }

  static double _lineHeightForLocale(Locale? locale) {
    switch (locale?.languageCode) {
      case 'ta':
        return 1.5;
      case 'hi':
        return 1.48;
      default:
        return 1.35;
    }
  }

  static ThemeData get light => lightFor(null);
  static ThemeData get dark => darkFor(null);

  static ThemeData lightFor(Locale? locale) => _buildTheme(
        brightness: Brightness.light,
        tokens: AppThemeTokens.light,
        locale: locale,
      );

  static ThemeData darkFor(Locale? locale) => _buildTheme(
        brightness: Brightness.dark,
        tokens: AppThemeTokens.dark,
        locale: locale,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppThemeTokens tokens,
    required Locale? locale,
  }) {
    final isIndic = locale?.languageCode == 'ta' || locale?.languageCode == 'hi';
    final effectiveBodyFont = fontForLocale(locale);
    final effectiveDisplayFont = isIndic ? effectiveBodyFont : displayFont;
    final lineHeight = _lineHeightForLocale(locale);
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.primary,
      onPrimary: isDark ? const Color(0xFF062111) : AppColors.white,
      primaryContainer: tokens.primaryTint,
      onPrimaryContainer: tokens.primaryDark,
      secondary: tokens.blue,
      onSecondary: AppColors.white,
      secondaryContainer: tokens.surfaceSoft,
      onSecondaryContainer: tokens.textPrimary,
      error: tokens.error,
      onError: isDark ? const Color(0xFF2B0909) : AppColors.white,
      errorContainer: tokens.errorTint,
      onErrorContainer: tokens.error,
      surface: tokens.surface,
      onSurface: tokens.textPrimary,
      onSurfaceVariant: tokens.textMuted,
      outline: tokens.borderInput,
      outlineVariant: tokens.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: effectiveBodyFont,
      scaffoldBackgroundColor: tokens.bgApp,
      colorScheme: colorScheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.bgApp,
        foregroundColor: tokens.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerTheme: DividerThemeData(color: tokens.border, thickness: 1),
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontFamily: effectiveDisplayFont,
          fontSize: 24,
          height: lineHeight,
          fontWeight: FontWeight.w700,
          letterSpacing: isIndic ? 0 : -0.5,
          color: tokens.textPrimary,
        ),
        titleLarge: TextStyle(
          fontFamily: effectiveDisplayFont,
          fontSize: 18,
          height: lineHeight,
          fontWeight: FontWeight.w700,
          letterSpacing: isIndic ? 0 : -0.3,
          color: tokens.textPrimary,
        ),
        titleMedium: TextStyle(
          fontFamily: effectiveBodyFont,
          fontSize: 14,
          height: lineHeight,
          fontWeight: FontWeight.w700,
          color: tokens.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontFamily: effectiveBodyFont,
          fontSize: 13,
          height: lineHeight,
          fontWeight: FontWeight.w400,
          color: tokens.textSecondary,
        ),
        bodySmall: TextStyle(
          fontFamily: effectiveBodyFont,
          fontSize: 11,
          height: lineHeight,
          fontWeight: FontWeight.w500,
          color: tokens.textMuted,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: tokens.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? tokens.surfaceSoft : const Color(0xFF1E293B),
        contentTextStyle: TextStyle(
          fontFamily: effectiveBodyFont,
          color: AppColors.white,
          fontSize: 13,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.surfaceSoft,
        selectedColor: tokens.primaryTint,
        side: BorderSide(color: tokens.borderInput),
        labelStyle: TextStyle(
          fontFamily: effectiveBodyFont,
          color: tokens.textPrimary,
          fontSize: 12,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.surface,
        indicatorColor: tokens.primaryTint,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: effectiveBodyFont,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? tokens.primary : tokens.textMuted,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        hintStyle: TextStyle(
          fontFamily: effectiveBodyFont,
          fontSize: 13,
          color: tokens.textLight,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: BorderSide(color: tokens.borderInput),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: BorderSide(color: tokens.borderInput),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: BorderSide(color: tokens.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          borderSide: BorderSide(color: tokens.error),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.primary,
          foregroundColor: isDark ? const Color(0xFF062111) : AppColors.white,
          minimumSize: const Size.fromHeight(48),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          textStyle: TextStyle(
            fontFamily: effectiveBodyFont,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
