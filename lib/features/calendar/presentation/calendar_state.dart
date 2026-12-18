// SPDX-License-Identifier: EUPL-1.2

import 'package:material_ui/material_ui.dart';

/// The 5 selectable Calendar views (`05-SPEC-CALENDRIER.md` section 1.2).
enum CalendarViewMode { year, month, week, day, agenda }

/// Vertical sizing state of the Month view grid and bottom day drawer.
enum MonthDrawerMode {
  /// Grid collapses to a single week row so the day list expands.
  collapsed,

  /// Default Honor layout: 6-week compact grid with dots + day list below.
  normal,

  /// Expanded 6-week grid showing inline mini event title pills per cell.
  expanded,
}

/// Immutable value-equal range key for streaming [CalendarItem]s via Riverpod.
@immutable
final class CalendarDateRange {
  const CalendarDateRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CalendarDateRange && other.start == start && other.end == end;
  }

  @override
  int get hashCode => Object.hash(start, end);
}

/// Session state for `/calendar` preserved across tab switches.
@immutable
final class CalendarUiState {
  const CalendarUiState({
    this.viewMode = CalendarViewMode.month,
    required this.selectedDate,
    required this.focusedMonth,
    this.monthDrawerMode = MonthDrawerMode.normal,
    this.agendaMonthsBefore = 6,
    this.agendaMonthsAfter = 24,
    this.hasSeenWeekRotationTip = false,
    this.isSyncing = false,
  });

  final CalendarViewMode viewMode;
  final DateTime selectedDate;
  final DateTime focusedMonth;
  final MonthDrawerMode monthDrawerMode;
  final int agendaMonthsBefore;
  final int agendaMonthsAfter;
  final bool hasSeenWeekRotationTip;
  final bool isSyncing;

  CalendarUiState copyWith({
    CalendarViewMode? viewMode,
    DateTime? selectedDate,
    DateTime? focusedMonth,
    MonthDrawerMode? monthDrawerMode,
    int? agendaMonthsBefore,
    int? agendaMonthsAfter,
    bool? hasSeenWeekRotationTip,
    bool? isSyncing,
  }) {
    return CalendarUiState(
      viewMode: viewMode ?? this.viewMode,
      selectedDate: selectedDate ?? this.selectedDate,
      focusedMonth: focusedMonth ?? this.focusedMonth,
      monthDrawerMode: monthDrawerMode ?? this.monthDrawerMode,
      agendaMonthsBefore: agendaMonthsBefore ?? this.agendaMonthsBefore,
      agendaMonthsAfter: agendaMonthsAfter ?? this.agendaMonthsAfter,
      hasSeenWeekRotationTip:
          hasSeenWeekRotationTip ?? this.hasSeenWeekRotationTip,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CalendarUiState &&
            other.viewMode == viewMode &&
            other.selectedDate == selectedDate &&
            other.focusedMonth == focusedMonth &&
            other.monthDrawerMode == monthDrawerMode &&
            other.agendaMonthsBefore == agendaMonthsBefore &&
            other.agendaMonthsAfter == agendaMonthsAfter &&
            other.hasSeenWeekRotationTip == hasSeenWeekRotationTip &&
            other.isSyncing == isSyncing;
  }

  @override
  int get hashCode => Object.hash(
    viewMode,
    selectedDate,
    focusedMonth,
    monthDrawerMode,
    agendaMonthsBefore,
    agendaMonthsAfter,
    hasSeenWeekRotationTip,
    isSyncing,
  );
}
