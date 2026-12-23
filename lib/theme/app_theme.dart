import 'package:flutter/material.dart';

class AppColors {
  // Core brand — Deep Architectural Emerald + Midnight Teal
  static const primary = Color(0xFF0E4D3E);
  static const primaryLight = Color(0xFF166B56);
  static const primaryDark = Color(0xFF09342A);
  static const primaryContainer = Color(0xFFD5EFE6);
  static const onPrimaryContainer = Color(0xFF072B22);

  static const accentMint = Color(0xFF6EE7B7);
  static const secondary = Color(0xFF1D4ED8);
  static const secondaryContainer = Color(0xFFE0ECFF);

  // Neutral layered porcelain surfaces (no muddy borders)
  static const background = Color(0xFFF3F5F7);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFECEFF3);
  static const border = Color(0xFFE4E8EE);

  static const textPrimary = Color(0xFF101828);
  static const textSecondary = Color(0xFF525F73);
  static const textMuted = Color(0xFF8A94A6);

  // Priority semantic tokens
  static const highText = Color(0xFFC02626);
  static const highSolid = Color(0xFFDC2626);
  static const highBg = Color(0xFFFEEFEF);
  static const highBorder = Color(0xFFF9CECE);

  static const mediumText = Color(0xFFB45309);
  static const mediumSolid = Color(0xFFD97706);
  static const mediumBg = Color(0xFFFFF6E5);
  static const mediumBorder = Color(0xFFFADFA8);

  static const lowText = Color(0xFF157347);
  static const lowSolid = Color(0xFF16A34A);
  static const lowBg = Color(0xFFEAF7EF);
  static const lowBorder = Color(0xFFBCE6CB);

  // Hero gradient
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B3A2F), Color(0xFF125A49), Color(0xFF164761)],
  );

  // Subtle ambient shadow for premium floating cards
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF101828).withValues(alpha: 0.045),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: const Color(0xFF101828).withValues(alpha: 0.02),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: const Color(0xFF101828).withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get primaryGlow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.28),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  /// Cohesive per-subject accent palette so courses scan instantly.
  static Color subjectColor(String subject) {
    final lower = subject.toLowerCase();
    if (lower.contains('data structure')) return const Color(0xFF0F766E);
    if (lower.contains('database') || lower.contains('dbms')) {
      return const Color(0xFF2563EB);
    }
    if (lower.contains('operating')) return const Color(0xFF4F46E5);
    if (lower.contains('network')) return const Color(0xFFB45309);
    if (lower.contains('software')) return const Color(0xFF7C3AED);
    if (lower.contains('mobile') || lower.contains('flutter')) {
      return const Color(0xFF0E4D3E);
    }
    return const Color(0xFF475569);
  }

  static Color subjectTint(String subject) {
    return subjectColor(subject).withValues(alpha: 0.11);
  }
}

class AppTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primaryContainer,
      onPrimaryContainer: AppColors.onPrimaryContainer,
      secondary: AppColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.secondaryContainer,
      onSecondaryContainer: const Color(0xFF102A66),
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: const Color(0xFFD0D5DD),
      outlineVariant: AppColors.border,
      error: AppColors.highText,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.highSolid, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.highSolid, width: 1.6),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
