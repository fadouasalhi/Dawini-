// lib/theme/app_theme.dart
// ─────────────────────────────────────────────────────────────────────────────
// Dawini Design System
// Defines all brand colors, text styles, and the Material 3 ThemeData.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

/// ── Brand colors ─────────────────────────────────────────────────────────────
class AppColors {
  AppColors._(); // prevent instantiation

  /// Light background used as the scaffold/page background
  static const Color background = Color(0xFFEEF6FC);

  /// Primary brand blue (app bar, active icons, primary text accents)
  static const Color primary = Color(0xFF1E73BE);

  /// Teal gradient – start (top / left)
  static const Color tealStart = Color(0xFF13788A);

  /// Teal gradient – end (bottom / right)
  static const Color tealEnd = Color(0xFF0F5F66);

  /// Soft pink accent (card highlights, feminine touches)
  static const Color softPink = Color(0xFFF8E1EA);

  /// Green used for "taken" dose status
  static const Color taken = Color(0xFF2E9E5B);

  /// Crimson used for "missed" dose status
  static const Color missed = Color(0xFFC2385A);

  /// Neutral card surface
  static const Color cardSurface = Colors.white;

  /// Subtle divider / border colour
  static const Color divider = Color(0xFFD0E4F5);

  /// Dark text (high-contrast for elderly users)
  static const Color textDark = Color(0xFF1A1A2E);

  /// Secondary text (subtitles, hints)
  static const Color textSecondary = Color(0xFF5A6A7A);

  /// The teal gradient used by PrimaryButton
  static const LinearGradient tealGradient = LinearGradient(
    colors: [tealStart, tealEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// ── Text styles ───────────────────────────────────────────────────────────────
/// All sizes are design-time values; the actual rendered size is multiplied
/// by the user's textScaleFactor (set in AppState → MediaQuery wrapper).
class AppTextStyles {
  AppTextStyles._();

  static const String _fontFamily = 'sans-serif'; // system font – no extra assets needed

  /// Large, bold screen title (e.g. "Good morning, Nadia")
  static const TextStyle displayTitle = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
    height: 1.2,
  );

  /// Section / card heading
  static const TextStyle heading = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textDark,
  );

  /// Sub-heading or tile title
  static const TextStyle subheading = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  /// Body copy
  static const TextStyle body = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.textDark,
    height: 1.5,
  );

  /// Smaller caption / hint
  static const TextStyle caption = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// Button label
  static const TextStyle button = TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    letterSpacing: 0.5,
  );
}

/// ── Material 3 ThemeData ─────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.cardSurface,
      surfaceContainerHighest: AppColors.background,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,

      // Page background
      scaffoldBackgroundColor: AppColors.background,

      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.heading.copyWith(color: Colors.white),
      ),

      // Cards
      cardTheme: CardThemeData(
        color: AppColors.cardSurface,
        elevation: 2,
        shadowColor: AppColors.primary.withAlpha(30),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      ),

      // ElevatedButton (fallback; primary buttons use PrimaryButton widget)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),

      // TextButton
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.subheading,
        ),
      ),

      // BottomNavigationBar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.tealStart,
        unselectedItemColor: AppColors.textSecondary,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),

      // Input fields
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),

      // Divider
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 16,
      ),

      // Global text theme
      textTheme: const TextTheme(
        displayLarge: AppTextStyles.displayTitle,
        headlineMedium: AppTextStyles.heading,
        titleMedium: AppTextStyles.subheading,
        bodyMedium: AppTextStyles.body,
        bodySmall: AppTextStyles.caption,
        labelLarge: AppTextStyles.button,
      ),
    );
  }
}
