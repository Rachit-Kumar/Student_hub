import 'package:flutter/material.dart';

import '../models/task_item.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.isDark,
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accentMint,
    required this.secondary,
    required this.secondaryContainer,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.highText,
    required this.highSolid,
    required this.highBg,
    required this.mediumText,
    required this.mediumSolid,
    required this.mediumBg,
    required this.lowText,
    required this.lowSolid,
    required this.lowBg,
    required this.heroGradient,
  });

  final bool isDark;
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color accentMint;
  final Color secondary;
  final Color secondaryContainer;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color highText;
  final Color highSolid;
  final Color highBg;
  final Color mediumText;
  final Color mediumSolid;
  final Color mediumBg;
  final Color lowText;
  final Color lowSolid;
  final Color lowBg;
  final LinearGradient heroGradient;

  static const light = AppPalette(
    isDark: false,
    primary: Color(0xFF0E4D3E),
    primaryLight: Color(0xFF166B56),
    primaryDark: Color(0xFF09342A),
    primaryContainer: Color(0xFFD5EFE6),
    onPrimaryContainer: Color(0xFF072B22),
    accentMint: Color(0xFF6EE7B7),
    secondary: Color(0xFF1D4ED8),
    secondaryContainer: Color(0xFFE0ECFF),
    background: Color(0xFFF3F5F7),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFECEFF3),
    border: Color(0xFFE4E8EE),
    textPrimary: Color(0xFF101828),
    textSecondary: Color(0xFF525F73),
    textMuted: Color(0xFF8A94A6),
    highText: Color(0xFFC02626),
    highSolid: Color(0xFFDC2626),
    highBg: Color(0xFFFEEFEF),
    mediumText: Color(0xFFB45309),
    mediumSolid: Color(0xFFD97706),
    mediumBg: Color(0xFFFFF6E5),
    lowText: Color(0xFF157347),
    lowSolid: Color(0xFF16A34A),
    lowBg: Color(0xFFEAF7EF),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0B3A2F), Color(0xFF125A49), Color(0xFF164761)],
    ),
  );

  static const dark = AppPalette(
    isDark: true,
    primary: Color(0xFF34D399),
    primaryLight: Color(0xFF10B981),
    primaryDark: Color(0xFF047857),
    primaryContainer: Color(0xFF12362C),
    onPrimaryContainer: Color(0xFF9DF2D1),
    accentMint: Color(0xFF6EE7B7),
    secondary: Color(0xFF60A5FA),
    secondaryContainer: Color(0xFF152947),
    background: Color(0xFF0B1110),
    surface: Color(0xFF131D1B),
    surfaceMuted: Color(0xFF1C2926),
    border: Color(0xFF253531),
    textPrimary: Color(0xFFECF3F1),
    textSecondary: Color(0xFF9FB1AB),
    textMuted: Color(0xFF6F837C),
    highText: Color(0xFFFCA5A5),
    highSolid: Color(0xFFF87171),
    highBg: Color(0xFF38191A),
    mediumText: Color(0xFFFCD34D),
    mediumSolid: Color(0xFFFBBF24),
    mediumBg: Color(0xFF352811),
    lowText: Color(0xFF86EFAC),
    lowSolid: Color(0xFF4ADE80),
    lowBg: Color(0xFF122F20),
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF0E3E33), Color(0xFF115242), Color(0xFF13384D)],
    ),
  );

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ?? light;
  }

  List<BoxShadow> get cardShadow => isDark
      ? const []
      : [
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

  List<BoxShadow> get softShadow => isDark
      ? const []
      : [
          BoxShadow(
            color: const Color(0xFF101828).withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ];

  List<BoxShadow> get primaryGlow => [
        BoxShadow(
          color: (isDark ? const Color(0xFF0E4D3E) : primary)
              .withValues(alpha: isDark ? 0.45 : 0.28),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  Border? get subtleBorder =>
      isDark ? Border.all(color: border, width: 1) : null;

  Color priorityText(TaskPriority priority) => switch (priority) {
        TaskPriority.high => highText,
        TaskPriority.medium => mediumText,
        TaskPriority.low => lowText,
      };

  Color prioritySolid(TaskPriority priority) => switch (priority) {
        TaskPriority.high => highSolid,
        TaskPriority.medium => mediumSolid,
        TaskPriority.low => lowSolid,
      };

  Color priorityBg(TaskPriority priority) => switch (priority) {
        TaskPriority.high => highBg,
        TaskPriority.medium => mediumBg,
        TaskPriority.low => lowBg,
      };

  Color subjectColor(String subject) {
    final lower = subject.toLowerCase();
    if (isDark) {
      if (lower.contains('data structure')) return const Color(0xFF2DD4BF);
      if (lower.contains('database') || lower.contains('dbms')) {
        return const Color(0xFF60A5FA);
      }
      if (lower.contains('operating')) return const Color(0xFF818CF8);
      if (lower.contains('network')) return const Color(0xFFFBBF24);
      if (lower.contains('software')) return const Color(0xFFA78BFA);
      if (lower.contains('mobile') || lower.contains('flutter')) {
        return const Color(0xFF34D399);
      }
      return const Color(0xFF94A3B8);
    } else {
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
  }

  Color subjectTint(String subject) =>
      subjectColor(subject).withValues(alpha: isDark ? 0.16 : 0.11);

  @override
  AppPalette copyWith({bool? isDark}) => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other;
  }
}

class AppTheme {
  static ThemeData light() => _build(AppPalette.light, Brightness.light);
  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0E4D3E),
      brightness: brightness,
      primary: p.primary,
      onPrimary: isDark ? const Color(0xFF042219) : Colors.white,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.secondary,
      onSecondary: isDark ? const Color(0xFF071A36) : Colors.white,
      secondaryContainer: p.secondaryContainer,
      onSecondaryContainer: isDark ? const Color(0xFFBFDBFE) : const Color(0xFF102A66),
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      outline: isDark ? p.border : const Color(0xFFD0D5DD),
      outlineVariant: p.border,
      error: p.highSolid,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      extensions: [p],
      scaffoldBackgroundColor: p.background,
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: p.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: isDark ? BorderSide(color: p.border) : BorderSide.none,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: isDark ? BorderSide(color: p.border) : BorderSide.none,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isDark ? BorderSide(color: p.border) : BorderSide.none,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: TextStyle(color: p.textMuted, fontSize: 14.5),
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
          borderSide: BorderSide(color: p.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.highSolid, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.highSolid, width: 1.6),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF21312D) : const Color(0xFF101828),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
