import 'package:flutter/material.dart';

import '../domain/models/adherence.dart';

/// A dark, low-glare palette. A sleep app is most often opened in a dark room
/// at the two moments of the day when bright white is least welcome, so the
/// app commits to one carefully built night theme rather than two mediocre ones.
///
/// Surfaces are flat and opaque and separate by tone alone, the way Material 3
/// layers its surface containers. No gradients, no shadows: in a dark room a
/// gradient reads as a smudge, and a shadow reads as nothing at all.
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFF0F1319);
  static const Color surface = Color(0xFF171B22);
  static const Color surfaceHigh = Color(0xFF1E232B);
  static const Color outline = Color(0xFF262B33);

  static const Color textPrimary = Color(0xFFEDF0FB);
  static const Color textSecondary = Color(0xFF9AA5C9);
  static const Color textTertiary = Color(0xFF6B769B);

  static const Color accent = Color(0xFF9BAEFF);
  static const Color accentSoft = Color(0xFF5C6BB8);

  /// Band colours never reach alarm red. Framing a short night as a failure
  /// creates anxiety about sleep, which is precisely what makes sleep worse.
  static const Color onTrack = Color(0xFF7BDCA9);
  static const Color close = Color(0xFF9BAEFF);
  static const Color drifting = Color(0xFFE9C07A);
  static const Color offTrack = Color(0xFFD98F72);

  static Color forBand(AdherenceBand band) => switch (band) {
        AdherenceBand.onTrack => onTrack,
        AdherenceBand.close => close,
        AdherenceBand.drifting => drifting,
        AdherenceBand.offTrack => offTrack,
      };
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme.dark(
    primary: AppColors.accent,
    onPrimary: Color(0xFF10152B),
    secondary: AppColors.onTrack,
    onSecondary: Color(0xFF10152B),
    surface: AppColors.background,
    onSurface: AppColors.textPrimary,
    surfaceContainer: AppColors.surface,
    surfaceContainerHigh: AppColors.surfaceHigh,
    outline: AppColors.outline,
    error: AppColors.offTrack,
  );

  final base = ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    ).copyWith(
      displayLarge: const TextStyle(
        fontSize: 44,
        fontWeight: FontWeight.w400,
        letterSpacing: -1.5,
        color: AppColors.textPrimary,
      ),
      headlineSmall: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: AppColors.textPrimary,
      ),
      titleMedium: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      bodyMedium: const TextStyle(
        fontSize: 14,
        height: 1.45,
        color: AppColors.textSecondary,
      ),
      labelLarge: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelSmall: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: AppColors.textTertiary,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.outline),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    // The bar sits flush with the page rather than floating above it as a
    // lighter slab; the divider above it is the only separation it needs.
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.accent.withValues(alpha: 0.18),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.textTertiary,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.outline, space: 1),
  );
}
