import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ─────────────────────────────────────────────
//  COLOR TOKENS
// ─────────────────────────────────────────────
class AppColors {
  AppColors._();

  // Background layers
  static const bgDeep = Color(0xFF0F1420);
  static const bgSurface = Color(0xFF1A2235);
  static const bgCard = Color(0xFF1E2A3A);

  // Accent – Blue (Primary)
  static const accentBlue = Color(0xFF1691D5);
  static const accentBlueDark = Color(0xFF0E6FA8);
  static const accentBlueLight = Color(0xFF38BDF8);

  // Accent – Green (Success / Online)
  static const accentGreen = Color(0xFF10B981);
  static const accentGreenDark = Color(0xFF059669);

  // Accent – Amber (Warning)
  static const accentAmber = Color(0xFFF59E0B);
  static const accentAmberDark = Color(0xFFD97706);

  // Accent – Red (Error / Danger)
  static const accentRed = Color(0xFFEF4444);
  static const accentRedDark = Color(0xFFDC2626);

  // Text
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF94A3B8);
  static const textMuted = Color(0xFF64748B);

  // Dynamic (use withValues)
  static Color get border => Colors.white.withValues(alpha: 0.08);
  static Color get borderFocus => accentBlue.withValues(alpha: 0.6);
  static Color get glass => Colors.white.withValues(alpha: 0.05);
  static Color get glassBright => Colors.white.withValues(alpha: 0.08);
}

// ─────────────────────────────────────────────
//  GRADIENTS
// ─────────────────────────────────────────────
class AppGradients {
  AppGradients._();

  static const primaryBlue = LinearGradient(
    colors: [AppColors.accentBlue, AppColors.accentBlueDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const primaryGreen = LinearGradient(
    colors: [AppColors.accentGreen, AppColors.accentGreenDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const primaryAmber = LinearGradient(
    colors: [AppColors.accentAmber, AppColors.accentAmberDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const primaryRed = LinearGradient(
    colors: [AppColors.accentRed, AppColors.accentRedDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const titleShader = LinearGradient(
    colors: [AppColors.accentBlue, AppColors.accentBlueLight, AppColors.accentBlue],
  );

  static const drawerHeader = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1A2A40), Color(0xFF0F1C2E)],
  );
}

// ─────────────────────────────────────────────
//  DECORATIONS
// ─────────────────────────────────────────────
class AppDecorations {
  AppDecorations._();

  static BoxDecoration glassCard({
    BorderRadius? borderRadius,
    Color? borderColor,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      color: AppColors.glass,
      border: Border.all(
        color: borderColor ?? AppColors.border,
        width: 1,
      ),
      boxShadow: boxShadow ??
          [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
    );
  }

  static BoxDecoration glassCardElevated({BorderRadius? borderRadius}) {
    return BoxDecoration(
      borderRadius: borderRadius ?? BorderRadius.circular(20),
      color: AppColors.bgSurface,
      border: Border.all(color: AppColors.border, width: 1),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          blurRadius: 40,
          offset: const Offset(0, 16),
        ),
      ],
    );
  }

  static InputDecoration inputDecoration({
    required String label,
    IconData? prefixIcon,
    Widget? suffixIcon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.18), fontSize: 13),
      labelStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: AppColors.accentBlue, size: 20)
          : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.accentRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.accentRed, width: 1.5),
      ),
      errorStyle: const TextStyle(color: AppColors.accentRed, fontSize: 11),
    );
  }

  static BoxDecoration gradientButton({
    Color glowColor = AppColors.accentBlue,
    BorderRadius? borderRadius,
  }) {
    return BoxDecoration(
      borderRadius: borderRadius ?? BorderRadius.circular(14),
      gradient: AppGradients.primaryBlue,
      boxShadow: [
        BoxShadow(
          color: glowColor.withValues(alpha: 0.38),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  static BoxDecoration chip({Color? color}) {
    final c = color ?? AppColors.accentBlue;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: c.withValues(alpha: 0.12),
      border: Border.all(color: c.withValues(alpha: 0.3), width: 1),
    );
  }

  static BoxDecoration iconCircle(Color color, {double opacity = 0.15}) {
    return BoxDecoration(
      shape: BoxShape.circle,
      color: color.withValues(alpha: opacity),
      border: Border.all(
        color: color.withValues(alpha: opacity * 2.5),
        width: 1,
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  TEXT STYLES
// ─────────────────────────────────────────────
class AppTextStyles {
  AppTextStyles._();

  static const headingLarge = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    letterSpacing: 0.5,
  );

  static const headingMedium = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );

  static const headingSmall = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );

  static const bodyLarge = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15,
  );

  static const bodyMedium = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 13,
  );

  static const bodySmall = TextStyle(
    color: AppColors.textMuted,
    fontSize: 11,
    letterSpacing: 0.2,
  );

  static const label = TextStyle(
    color: AppColors.textMuted,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  static const buttonText = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.bold,
    letterSpacing: 1.2,
  );
}

// ─────────────────────────────────────────────
//  THEME DATA
// ─────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: AppColors.accentBlue,
      scaffoldBackgroundColor: const Color(0xFFF1F5F9), // Slate-100
      cardColor: Colors.white,
      dividerColor: const Color(0xFFE2E8F0),  // Slate-200
      colorScheme: ColorScheme.light(
        primary: AppColors.accentBlue,
        secondary: AppColors.accentGreen,
        surface: Colors.white,
        surfaceContainerHighest: const Color(0xFFE2E8F0), // shimmer skeleton
        surfaceContainerHigh: const Color(0xFFEFF2F6),    // shimmer skeleton alt
        error: AppColors.accentRed,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: const Color(0xFF1E293B), // Dark text on light surface
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          color: Color(0xFF0F172A),
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: Color(0xFF0F172A)),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
          textStyle: AppTextStyles.buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accentBlue,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        labelStyle: const TextStyle(color: Color(0xFF64748B)),
        hintStyle: const TextStyle(color: Color(0xFFCBD5E1)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accentRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accentRed, width: 1.5),
        ),
        errorStyle: const TextStyle(color: AppColors.accentRed, fontSize: 11),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE2E8F0),
        thickness: 1,
        space: 1,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: Color(0xFFF8FAFC),
        elevation: 0,
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: AppColors.accentBlue,
        unselectedLabelColor: Color(0xFF64748B),
        indicatorColor: AppColors.accentBlue,
        dividerColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        elevation: 10,
        titleTextStyle: const TextStyle(
          color: Color(0xFF0F172A),
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(
          color: Color(0xFF475569),
          fontSize: 13,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFF1F5F9),
        labelStyle: const TextStyle(
          color: Color(0xFF475569),
          fontSize: 11,
          letterSpacing: 0.2,
        ),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: Colors.white,
        contentTextStyle: const TextStyle(
          color: Color(0xFF475569),
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE2E8F0))
        ),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accentBlue,
      ),
      iconTheme: const IconThemeData(
        color: Color(0xFF64748B),
        size: 22,
      ),
      listTileTheme: const ListTileThemeData(
        textColor: Color(0xFF0F172A),
        iconColor: Color(0xFF64748B),
        tileColor: Colors.transparent,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Color(0xFF0F172A)),
        bodyMedium: TextStyle(color: Color(0xFF334155)),
        bodySmall: TextStyle(color: Color(0xFF64748B)),
      ),
      useMaterial3: true,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: AppColors.accentBlue,
      scaffoldBackgroundColor: AppColors.bgDeep,
      cardColor: AppColors.bgSurface,
      dividerColor: Colors.white.withValues(alpha: 0.08),
      colorScheme: ColorScheme.dark(
        primary: AppColors.accentBlue,
        secondary: AppColors.accentGreen,
        surface: AppColors.bgSurface,
        surfaceContainerHighest: const Color(0xFF243044), // shimmer skeleton
        surfaceContainerHigh: const Color(0xFF1E2D42),    // shimmer skeleton alt
        error: AppColors.accentRed,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textPrimary,
        onError: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        titleTextStyle: AppTextStyles.headingSmall,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.border),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentBlue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
          textStyle: AppTextStyles.buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accentBlue,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.05),
        labelStyle: const TextStyle(color: AppColors.textMuted),
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accentRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accentRed, width: 1.5),
        ),
        errorStyle: const TextStyle(color: AppColors.accentRed, fontSize: 11),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.bgDeep,
        elevation: 0,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.accentBlue,
        unselectedLabelColor: AppColors.textMuted,
        indicatorColor: AppColors.accentBlue,
        dividerColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.border),
        ),
        elevation: 0,
        titleTextStyle: AppTextStyles.headingSmall,
        contentTextStyle: AppTextStyles.bodyMedium,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.glass,
        labelStyle: AppTextStyles.bodySmall,
        side: BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.bgSurface,
        contentTextStyle: AppTextStyles.bodyMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.accentBlue,
      ),
      iconTheme: const IconThemeData(
        color: AppColors.textSecondary,
        size: 22,
      ),
      listTileTheme: const ListTileThemeData(
        textColor: AppColors.textPrimary,
        iconColor: AppColors.textSecondary,
        tileColor: Colors.transparent,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: AppColors.textSecondary),
        bodySmall: TextStyle(color: AppColors.textMuted),
      ),
      useMaterial3: true,
    );
  }
}
