import 'package:flutter/material.dart';

class AppColors {
  static const Color criticalRed = Color(0xFFB71C1C);
  static const Color criticalRedLight = Color(0xFFFFEBEE);
  static const Color urgentOrange = Color(0xFFE65100);
  static const Color urgentOrangeLight = Color(0xFFFFF3E0);
  static const Color surfaceDark = Color(0xFF1A1A2E);
  static const Color cardDark = Color(0xFF16213E);
  static const Color accentTeal = Color(0xFF00BFA5);
  static const Color offlineAmber = Color(0xFFFFB300);
  static const Color syncedGreen = Color(0xFF2E7D32);
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.surfaceDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accentTeal,
        secondary: AppColors.accentTeal,
        surface: AppColors.cardDark,
        error: AppColors.criticalRed,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0F3460),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1F4068)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accentTeal, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.criticalRed),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        labelStyle: const TextStyle(fontSize: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentTeal,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static Color priorityColor(int priority) {
    switch (priority) {
      case 1:
        return AppColors.criticalRed;
      case 2:
        return AppColors.urgentOrange;
      case 3:
        return const Color(0xFFF9A825);
      case 4:
        return const Color(0xFF43A047);
      default:
        return const Color(0xFF546E7A);
    }
  }

  static Color priorityBackground(int priority) {
    switch (priority) {
      case 1:
        return AppColors.criticalRedLight.withValues(alpha: 0.15);
      case 2:
        return AppColors.urgentOrangeLight.withValues(alpha: 0.15);
      default:
        return const Color(0xFF0F3460);
    }
  }

  static String priorityLabel(int priority) {
    switch (priority) {
      case 1:
        return 'P1 — Critical';
      case 2:
        return 'P2 — Urgent';
      case 3:
        return 'P3 — Moderate';
      case 4:
        return 'P4 — Low';
      default:
        return 'P5 — Non-Urgent';
    }
  }
}
