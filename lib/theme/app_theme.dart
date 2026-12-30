import 'package:flutter/material.dart';

class AppTheme {
  // ==========================================
  // PRIMARY BRAND COLORS
  // ==========================================

  static const Color imperialBlue = Color(0xFF002366);
  static const Color midnightRoyalBlue = Color(0xFF0A1D56);

  static const Color primary = imperialBlue;
  static const Color secondary = midnightRoyalBlue;

  // ==========================================
  // NEUTRAL COLORS
  // ==========================================

  static const Color background = Color(0xFFF5F7FC);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF172033);
  static const Color textSecondary = Color(0xFF667085);

  static const Color border = Color(0xFFE4E8F0);
  static const Color divider = Color(0xFFEAECF0);

  static const Color disabled = Color(0xFFB8C0CC);

  // ==========================================
  // ATTENDANCE STATUS COLORS
  // ==========================================

  static const Color present = Color(0xFF16865B);
  static const Color absent = Color(0xFFD92D20);
  static const Color leave = Color(0xFFE49B20);
  static const Color onDuty = Color(0xFF2875C7);
  static const Color late = Color(0xFFDA7417);

  // Light backgrounds for status badges/cards
  static const Color presentLight = Color(0xFFE7F6EF);
  static const Color absentLight = Color(0xFFFEECEB);
  static const Color leaveLight = Color(0xFFFFF5DF);
  static const Color onDutyLight = Color(0xFFEAF3FF);
  static const Color lateLight = Color(0xFFFFF0E5);

  // ==========================================
  // LIGHT THEME
  // ==========================================

  static ThemeData get lightTheme {
    final baseTextTheme = ThemeData.light().textTheme;

    return ThemeData(
      useMaterial3: true,

      // Brand colors
      colorScheme: ColorScheme.light(
        primary: primary,
        onPrimary: Colors.white,
        secondary: secondary,
        onSecondary: Colors.white,
        surface: surface,
        onSurface: textPrimary,
        error: absent,
        onError: Colors.white,
      ),

      // App background
      scaffoldBackgroundColor: background,

      // Typography
      textTheme: baseTextTheme
          .apply(bodyColor: textPrimary, displayColor: textPrimary)
          .copyWith(
            headlineLarge: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
            headlineMedium: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
            titleLarge: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
            titleMedium: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textPrimary,
            ),
            bodyLarge: const TextStyle(fontSize: 16, color: textPrimary),
            bodyMedium: const TextStyle(fontSize: 14, color: textSecondary),
            labelLarge: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),

      // ========================================
      // APP BAR
      // ========================================
      appBarTheme: const AppBarTheme(
        backgroundColor: imperialBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,

        // Back button and leading icons
        iconTheme: IconThemeData(color: Colors.white),

        // Action icons
        actionsIconTheme: IconThemeData(color: Colors.white),

        // AppBar title
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),

      // ========================================
      // CARDS
      // ========================================
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: border),
        ),
      ),

      // ========================================
      // INPUT FIELDS
      // ========================================
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: const TextStyle(color: textSecondary, fontSize: 14),
        labelStyle: const TextStyle(color: textSecondary, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: absent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: absent, width: 1.5),
        ),
      ),

      // ========================================
      // PRIMARY BUTTONS
      // ========================================
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // ========================================
      // SECONDARY BUTTONS
      // ========================================
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(0, 48),
          side: const BorderSide(color: primary),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),

      // ========================================
      // TEXT BUTTONS
      // ========================================
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),

      // ========================================
      // DIVIDERS
      // ========================================
      dividerTheme: const DividerThemeData(
        color: divider,
        thickness: 1,
        space: 1,
      ),

      // ========================================
      // SNACKBARS
      // ========================================
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: midnightRoyalBlue,
        contentTextStyle: TextStyle(color: Colors.white, fontSize: 14),
      ),

      // ========================================
      // BOTTOM NAVIGATION
      // ========================================
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
