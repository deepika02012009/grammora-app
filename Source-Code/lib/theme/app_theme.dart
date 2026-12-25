import 'package:flutter/material.dart';

/// Semantic colors beyond the standard Material 3 ColorScheme.
@immutable
class GrammoraSemanticColors extends ThemeExtension<GrammoraSemanticColors> {
  const GrammoraSemanticColors({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.heroStart,
    required this.heroEnd,
  });

  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color heroStart;
  final Color heroEnd;

  static const light = GrammoraSemanticColors(
    success: Color(0xFF0F766E),
    successContainer: Color(0xFFCCFBF1),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
    heroStart: Color(0xFF254EDB),
    heroEnd: Color(0xFF0F766E),
  );

  static const dark = GrammoraSemanticColors(
    success: Color(0xFF5EEAD4),
    successContainer: Color(0xFF134E4A),
    warning: Color(0xFFFCD34D),
    warningContainer: Color(0xFF78350F),
    heroStart: Color(0xFF1E3A8A),
    heroEnd: Color(0xFF115E59),
  );

  @override
  GrammoraSemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? heroStart,
    Color? heroEnd,
  }) {
    return GrammoraSemanticColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      heroStart: heroStart ?? this.heroStart,
      heroEnd: heroEnd ?? this.heroEnd,
    );
  }

  @override
  GrammoraSemanticColors lerp(
    ThemeExtension<GrammoraSemanticColors>? other,
    double t,
  ) {
    if (other is! GrammoraSemanticColors) return this;
    return GrammoraSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      heroStart: Color.lerp(heroStart, other.heroStart, t)!,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t)!,
    );
  }
}

/// Centralized Material 3 light and dark theme configuration for Grammora.
class AppTheme {
  AppTheme._();

  static const _primarySeed = Color(0xFF2D5BFF);
  static const _secondarySeed = Color(0xFF0F766E);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _primarySeed,
      secondary: _secondarySeed,
      brightness: Brightness.light,
      surface: const Color(0xFFF8FAFC),
    );
    return _baseTheme(scheme, GrammoraSemanticColors.light);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: _primarySeed,
      secondary: _secondarySeed,
      brightness: Brightness.dark,
      surface: const Color(0xFF0B1220),
    );
    return _baseTheme(scheme, GrammoraSemanticColors.dark);
  }

  static ThemeData _baseTheme(
    ColorScheme scheme,
    GrammoraSemanticColors semantic,
  ) {
    final isDark = scheme.brightness == Brightness.dark;
    final cardBackground =
        isDark ? const Color(0xFF131C31) : const Color(0xFFFFFFFF);
    final outlineColor =
        isDark ? const Color(0xFF26334D) : const Color(0xFFE2E8F0);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [semantic],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: outlineColor),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardBackground,
        elevation: 0,
        height: 72,
        indicatorColor:
            isDark ? const Color(0xFF1E3A8A) : const Color(0xFFE0E7FF),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: TextStyle(
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(
          height: 1.45,
        ),
      ),
    );
  }
}
