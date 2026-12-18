// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for Ok-Agenda (Honor MagicOS Light & Dark, `03-DESIGN-SYSTEM.md`).
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.brandPrimary,
    required this.brandPrimaryContainer,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.surfaceSelectedPill,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.divider,
    required this.weatherGradientStart,
    required this.weatherGradientEnd,
    required this.success,
    required this.warning,
    required this.danger,
  });

  /// Light mode Honor MagicOS palette.
  static const AppColors light = AppColors(
    brandPrimary: Color(0xFFF2542D),
    brandPrimaryContainer: Color(0xFFFFEAE4),
    background: Color(0xFFF5F6F8),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFECEDF0),
    surfaceSelectedPill: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF1A1A1A),
    textSecondary: Color(0xFF757880),
    textTertiary: Color(0xFFB0B4BC),
    divider: Color(0xFFECEEF2),
    weatherGradientStart: Color(0xFF3568C9),
    weatherGradientEnd: Color(0xFF6994DB),
    success: Color(0xFF2EAD6B),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFE53935),
  );

  /// Dark mode adaptive palette.
  static const AppColors dark = AppColors(
    brandPrimary: Color(0xFFFF6E4A),
    brandPrimaryContainer: Color(0xFF3D1F17),
    background: Color(0xFF0F1115),
    surface: Color(0xFF1A1D24),
    surfaceVariant: Color(0xFF252A34),
    surfaceSelectedPill: Color(0xFF323846),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFF9CA3AF),
    textTertiary: Color(0xFF6B7280),
    divider: Color(0xFF2B303B),
    weatherGradientStart: Color(0xFF244894),
    weatherGradientEnd: Color(0xFF3A61A8),
    success: Color(0xFF3ECF82),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFEF5350),
  );

  /// Predefined 8 harmonized palette colors for calendars, task lists, and note tags.
  static const List<Color> categoryPalette = <Color>[
    Color(0xFFF2542D), // Coral
    Color(0xFF2F7CF6), // Blue
    Color(0xFF7E7DF0), // Violet
    Color(0xFF2EAD6B), // Green
    Color(0xFFF59E0B), // Amber
    Color(0xFFEC4899), // Rose
    Color(0xFF06B6D4), // Cyan
    Color(0xFF64748B), // Slate
  ];

  final Color brandPrimary;
  final Color brandPrimaryContainer;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color surfaceSelectedPill;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color divider;
  final Color weatherGradientStart;
  final Color weatherGradientEnd;
  final Color success;
  final Color warning;
  final Color danger;

  @override
  AppColors copyWith({
    Color? brandPrimary,
    Color? brandPrimaryContainer,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? surfaceSelectedPill,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? divider,
    Color? weatherGradientStart,
    Color? weatherGradientEnd,
    Color? success,
    Color? warning,
    Color? danger,
  }) {
    return AppColors(
      brandPrimary: brandPrimary ?? this.brandPrimary,
      brandPrimaryContainer:
          brandPrimaryContainer ?? this.brandPrimaryContainer,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      surfaceSelectedPill: surfaceSelectedPill ?? this.surfaceSelectedPill,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      divider: divider ?? this.divider,
      weatherGradientStart: weatherGradientStart ?? this.weatherGradientStart,
      weatherGradientEnd: weatherGradientEnd ?? this.weatherGradientEnd,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      brandPrimary: Color.lerp(brandPrimary, other.brandPrimary, t)!,
      brandPrimaryContainer: Color.lerp(
        brandPrimaryContainer,
        other.brandPrimaryContainer,
        t,
      )!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      surfaceSelectedPill: Color.lerp(
        surfaceSelectedPill,
        other.surfaceSelectedPill,
        t,
      )!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      weatherGradientStart: Color.lerp(
        weatherGradientStart,
        other.weatherGradientStart,
        t,
      )!,
      weatherGradientEnd: Color.lerp(
        weatherGradientEnd,
        other.weatherGradientEnd,
        t,
      )!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

/// Theme convenience accessors on [BuildContext].
extension OkColorsContextX on BuildContext {
  AppColors get okColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
