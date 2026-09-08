import 'package:flutter/material.dart';

class AppTheme {
  // ─── DARK PALETTE ─────────────────────────────────────────────────────────
  static const Color background = Color(0xFF0F172A);
  static const Color surface = Color(0xFF1E293B);
  static const Color surfaceLight = Color(0xFF334155);

  // ─── LIGHT PALETTE ────────────────────────────────────────────────────────
  static const Color backgroundLight = Color(0xFFF0F4FF);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceLightCard = Color(0xFFE8EEF8);

  // ─── ACCENT COLORS (shared) ───────────────────────────────────────────────
  static const Color primaryCyan = Color(0xFF0284C7);
  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color emeraldGreen = Color(0xFF059669);
  static const Color amberGold = Color(0xFFD97706);
  static const Color roseRed = Color(0xFFE11D48);

  // ─── DARK GRADIENTS ───────────────────────────────────────────────────────
  static const LinearGradient heroCardGradient = LinearGradient(
    colors: [Color(0xFF0284C7), Color(0xFF06B6D4), Color(0xFF0D9488)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient activeBadgeGradient = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF10B981)],
  );

  static const LinearGradient glassCardGradient = LinearGradient(
    colors: [Color(0x1F2563EB), Color(0x0A06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── DARK THEME ──────────────────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: background,
      primaryColor: primaryCyan,
      colorScheme: const ColorScheme.dark(
        primary: primaryCyan,
        secondary: primaryBlue,
        surface: surface,
        error: roseRed,
        onSurface: Colors.white,
        onPrimary: Colors.white,
      ),
      textTheme: Typography.material2021().white.copyWith(
        displayLarge: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        titleLarge: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        bodyLarge: const TextStyle(color: Color(0xFFE2E8F0)),
        bodyMedium: const TextStyle(color: Color(0xFF94A3B8)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0B1120),
        selectedItemColor: primaryCyan,
        unselectedItemColor: Color(0xFF64748B),
        type: BottomNavigationBarType.fixed,
        elevation: 12,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0x1AFFFFFF), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.black.withValues(alpha: 0.3),
        hintStyle: const TextStyle(color: Colors.white30),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryCyan, width: 1.5),
        ),
      ),
      dividerColor: Colors.white10,
      sliderTheme: const SliderThemeData(
        activeTrackColor: primaryCyan,
        thumbColor: primaryCyan,
        inactiveTrackColor: Colors.white12,
      ),
    );
  }

  // ─── LIGHT THEME ─────────────────────────────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: backgroundLight,
      primaryColor: primaryCyan,
      colorScheme: const ColorScheme.light(
        primary: primaryCyan,
        secondary: primaryBlue,
        surface: surfaceWhite,
        error: roseRed,
        onSurface: Color(0xFF0F172A),
        onPrimary: Colors.white,
      ),
      textTheme: Typography.material2021().black.copyWith(
        displayLarge: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        titleLarge: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
        bodyLarge: const TextStyle(color: Color(0xFF1E293B)),
        bodyMedium: const TextStyle(color: Color(0xFF64748B)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceWhite,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: Color(0xFF0F172A)),
        titleTextStyle: TextStyle(
          color: Color(0xFF0F172A),
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        surfaceTintColor: Colors.transparent,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surfaceWhite,
        selectedItemColor: primaryCyan,
        unselectedItemColor: Color(0xFF94A3B8),
        type: BottomNavigationBarType.fixed,
        elevation: 12,
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 2,
        shadowColor: const Color(0x1A0284C7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF1F5F9),
        hintStyle: const TextStyle(color: Color(0xFFB0BEC5)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryCyan, width: 1.5),
        ),
      ),
      dividerColor: const Color(0xFFE2E8F0),
      sliderTheme: const SliderThemeData(
        activeTrackColor: primaryCyan,
        thumbColor: primaryCyan,
        inactiveTrackColor: Color(0xFFCBD5E1),
      ),
    );
  }

  // ─── HELPERS ADAPTATIVOS ──────────────────────────────────────────────────

  /// Color de texto principal adaptado al tema actual
  static Color textPrimary(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.white : const Color(0xFF0F172A);
  }

  /// Color de texto secundario adaptado al tema actual
  static Color textSecondary(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.white54 : const Color(0xFF64748B);
  }

  /// Color de superficie de tarjeta adaptado al tema actual
  static Color cardColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? surface : surfaceWhite;
  }

  /// Color de fondo de página adaptado al tema actual
  static Color bgColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? background : backgroundLight;
  }

  /// Color de borde suave adaptado al tema actual
  static Color borderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.white12 : const Color(0xFFE2E8F0);
  }

  /// Color del drag handle del bottom sheet
  static Color dragHandle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.white24 : const Color(0xFFCBD5E1);
  }

  // ─── HELPER GLASS BOX DECORATION ──────────────────────────────────────────
  static BoxDecoration glassBoxDecoration({
    Color borderColor = const Color(0x290284C7),
    double borderRadius = 16,
    List<Color>? gradientColors,
  }) {
    return BoxDecoration(
      color: const Color(0xFF1E293B).withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: borderColor, width: 1.2),
      gradient: gradientColors != null
          ? LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : null,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  /// Glass box decoration adaptada al tema (oscuro o claro)
  static BoxDecoration adaptiveGlassDecoration(
    BuildContext context, {
    double borderRadius = 16,
    List<Color>? gradientColors,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return glassBoxDecoration(borderRadius: borderRadius, gradientColors: gradientColors);
    }
    return BoxDecoration(
      color: surfaceWhite,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0284C7).withValues(alpha: 0.08),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}
