// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/theme/app_colors.dart';

/// Typography styles matching `03-DESIGN-SYSTEM.md` section 2.1.
abstract final class AppTypography {
  static TextStyle pageTitle(AppColors colors) => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: colors.textPrimary,
    letterSpacing: -0.2,
  );

  static TextStyle sectionHeader(AppColors colors) => TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: colors.textSecondary,
    letterSpacing: 0.4,
  );

  static TextStyle cardTitle(AppColors colors) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: colors.textPrimary,
  );

  static TextStyle body(AppColors colors) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: colors.textPrimary,
  );

  static TextStyle caption(AppColors colors) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: colors.textSecondary,
  );

  static TextStyle calendarDay(AppColors colors) => TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    color: colors.textPrimary,
  );

  static TextStyle yearMiniDay(AppColors colors) => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: colors.textPrimary,
    height: 1.2,
  );
}
