// lib/theme/app_theme.dart
// ─────────────────────────────────────────────────────────────────────────────
// Dawini Design System — Single source of truth for all colors, gradients,
// typography, and Material 3 ThemeData.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

/// ── Brand colors & gradients ──────────────────────────────────────────────────
class AppColors {
  AppColors._();

  // Backgrounds & surfaces
  static const Color background = Color(0xFFEAF7FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSoft = Color(0xFFF2F9FD);
  static const Color surface94 = Color(0xF0FFFFFF); // 94% white

  // Primary blues
  static const Color primary = Color(0xFF1679B8);
  static const Color primaryDark = Color(0xFF0B588B);
  static const Color primarySoft = Color(0xFFDDF3FF);

  // Main teal button gradient
  static const Color buttonStart = Color(0xFF147D80);
  static const Color buttonEnd = Color(0xFF086568);
  static const Color buttonShadow = Color(0x42147D80); // 26% opacity

  // Greens (taken / privacy)
  static const Color green = Color(0xFF24865C);
  static const Color greenSoft = Color(0xFFE1F6EB);
  static const Color takenDot = Color(0xFF2B9663);
  static const Color textOnGreen = Color(0xFF175F43);

  // Pinks & alerts
  static const Color pink = Color(0xFFDC6590);
  static const Color pinkAccent = Color(0xFFE06B8F);
  static const Color pinkSoft = Color(0xFFF9E7EF);
  static const Color alertSoft = Color(0xFFFCE8F0);
  static const Color pinkTint = Color(0xFFFFF7F5);

  // Red (missed / delete)
  static const Color red = Color(0xFFBD425D);
  static const Color deleteBorder = Color(0xFFE5A6B5);

  // Text
  static const Color ink = Color(0xFF273244);
  static const Color muted = Color(0xFF617083);
  static const Color navUnselected = Color(0xFF657875);

  // Borders & neutral indicators
  static const Color line = Color(0xFFD4E7F2);
  static const Color inputBorder = Color(0xFFA8B9B5);
  static const Color noDayBg = Color(0xFFD9E4E1);
  static const Color noDayText = Color(0xFF5D706D);
  static const Color chartGrid = Color(0xFFDFEAE7);

  // Progress & contrast text tokens
  static const Color progressFill = Color(0xFF80D0B8);
  static const Color textOnPink = Color(0xFF8B3F37);
  static const Color textOnPinkDark = Color(0xFF75354E);
  static const Color textOnPinkDeep = Color(0xFF713248);
  static const Color textOnAlert = Color(0xFF6E3B11);

  // Component-specific borders & selected fills
  static const Color photoBoxBorder = Color(0xFFE3A49C);
  static const Color nextDoseBorder = Color(0xFF9ED7F5);
  static const Color selectedLanguageCard = Color(0xFFF3FAFF);
  static const Color selectedUseCard = Color(0xFFF4FBFF);
  static const Color bigConsent = Color(0xFFF3FAFF);

  // Shadows & translucent overlays
  static const Color cardShadow = Color(0x24314A63); // #314A63 at 14%
  static const Color shadowSoft = Color(0x14000000);
  static const Color whiteOverlay = Color(0x38FFFFFF); // 22% white
  static const Color white70 = Color(0xB3FFFFFF);
  static const Color white30 = Color(0x4DFFFFFF);
  static const Color lockGlowBlue = Color(0x6B71D6EE); // 42%
  static const Color lockGlowPink = Color(0x6BF287AE); // 42%
  static const Color transparent = Color(0x00000000);

  // Gradients
  static const LinearGradient buttonGradient = LinearGradient(
    colors: [buttonStart, buttonEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient nextDoseGradient = LinearGradient(
    colors: [Color(0xFFD9F1FF), Color(0xFFEEF9FF), Color(0xFFFBE9F2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient onboardingGradient = LinearGradient(
    colors: [Color(0xFFF2FAFF), Color(0x7AFFFFFF), Color(0xFFFFF7FB)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient illustrationGradient = LinearGradient(
    colors: [primarySoft, pinkSoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient textPreviewGradient = LinearGradient(
    colors: [primarySoft, Color(0xFFF5FBFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient assistantAvatarGradient = LinearGradient(
    colors: [primary, Color(0xFF6D71C9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient chatBackgroundGradient = LinearGradient(
    colors: [Color(0xFFF4FAFF), surface],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient lockScreenGradient = LinearGradient(
    colors: [Color(0xFF07558A), Color(0xFF1686BD), Color(0xFF8B5D97)],
    begin: Alignment(-0.34, -1.0),
    end: Alignment(0.34, 1.0),
  );
}

/// ── Text styles ───────────────────────────────────────────────────────────────
class AppTextStyles {
  AppTextStyles._();

  static const String _fontFamily = 'Roboto';
  static const List<String> _fontFallback = ['Noto Sans', 'Arial'];

  static const TextStyle displayTitle = TextStyle(
    fontFamily: _fontFamily,
    fontFamilyFallback: _fontFallback,
    fontSize: 26,
    fontWeight: FontWeight.w900,
    color: AppColors.ink,
    height: 1.2,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: _fontFamily,
    fontFamilyFallback: _fontFallback,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
  );

  static const TextStyle subheading = TextStyle(
    fontFamily: _fontFamily,
    fontFamilyFallback: _fontFallback,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontFamily: _fontFamily,
    fontFamilyFallback: _fontFallback,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
    height: 1.5,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: _fontFamily,
    fontFamilyFallback: _fontFallback,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.muted,
  );

  static const TextStyle inputText = TextStyle(
    fontFamily: _fontFamily,
    fontFamilyFallback: _fontFallback,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  static const TextStyle button = TextStyle(
    fontFamily: _fontFamily,
    fontFamilyFallback: _fontFallback,
    fontSize: 18,
    fontWeight: FontWeight.w800,
    color: AppColors.surface,
    letterSpacing: 0.2,
  );
}

/// ── Material 3 ThemeData ─────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.pink,
      error: AppColors.red,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTextStyles._fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) => Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.surfaceSoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.ink,
            size: 22,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        toolbarHeight: 82,
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        shape: const Border(
          bottom: BorderSide(color: AppColors.line, width: 1),
        ),
        titleTextStyle: AppTextStyles.heading.copyWith(
          fontSize: 27,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.54,
          color: AppColors.ink,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.line, width: 1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          textStyle: AppTextStyles.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: AppTextStyles.subheading,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primaryDark,
        unselectedItemColor: AppColors.navUnselected,
        selectedLabelStyle:
            TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        constraints: const BoxConstraints(minHeight: 48),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: AppColors.inputBorder, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide:
              const BorderSide(color: AppColors.inputBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 16,
      ),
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
