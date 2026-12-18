// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_date_utils.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_state.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'calendar_controller.g.dart';

/// Session-persistent controller managing the active Calendar view, date selection,
/// Month drawer state, Agenda pagination window, and inline calendar actions.
@Riverpod(keepAlive: true)
class CalendarController extends _$CalendarController {
  @override
  CalendarUiState build() {
    final today = CalendarDateUtils.stripTime(ref.read(clockProvider).now());
    return CalendarUiState(
      selectedDate: today,
      focusedMonth: DateTime(today.year, today.month, 1),
    );
  }

  /// Switches between the 5 Calendar views (`Année`, `Mois`, `Semaine`, `Jour`, `Événements`).
  void setViewMode(CalendarViewMode mode) {
    if (state.viewMode == mode) {
      return;
    }
    state = state.copyWith(viewMode: mode);
  }

  /// Selects a specific calendar day and aligns [focusedMonth] with it.
  void selectDate(DateTime date) {
    final normalized = CalendarDateUtils.stripTime(date);
    state = state.copyWith(
      selectedDate: normalized,
      focusedMonth: DateTime(normalized.year, normalized.month, 1),
    );
  }

  /// Updates the visible month (e.g. from horizontal Month PageView swipe)
  /// without forcing a view mode change.
  void setFocusedMonth(int year, int month) {
    final nextMonth = DateTime(year, month, 1);
    if (state.focusedMonth == nextMonth) {
      return;
    }
    final today = CalendarDateUtils.stripTime(ref.read(clockProvider).now());
    final nextSelected = (today.year == year && today.month == month)
        ? today
        : nextMonth;
    state = state.copyWith(focusedMonth: nextMonth, selectedDate: nextSelected);
  }

  /// Updates the focused year while staying in Year view.
  void setFocusedYear(int year) {
    final nextMonth = DateTime(year, state.focusedMonth.month, 1);
    if (state.focusedMonth.year == year) {
      return;
    }
    final today = CalendarDateUtils.stripTime(ref.read(clockProvider).now());
    final nextSelected = today.year == year
        ? today
        : DateTime(year, state.focusedMonth.month, 1);
    state = state.copyWith(focusedMonth: nextMonth, selectedDate: nextSelected);
  }

  /// Opens Month view positioned on the tapped month from Year view or picker.
  void openMonth(int year, int month) {
    final today = CalendarDateUtils.stripTime(ref.read(clockProvider).now());
    final targetDate = (today.year == year && today.month == month)
        ? today
        : DateTime(year, month, 1);
    state = state.copyWith(
      viewMode: CalendarViewMode.month,
      focusedMonth: DateTime(year, month, 1),
      selectedDate: targetDate,
    );
  }

  /// Recenters the active view on today's date.
  void goToToday() {
    final today = CalendarDateUtils.stripTime(ref.read(clockProvider).now());
    state = state.copyWith(
      selectedDate: today,
      focusedMonth: DateTime(today.year, today.month, 1),
    );
  }

  /// Changes the Month view bottom drawer sizing mode.
  void setMonthDrawerMode(MonthDrawerMode mode) {
    if (state.monthDrawerMode == mode) {
      return;
    }
    state = state.copyWith(monthDrawerMode: mode);
  }

  /// Advances the Agenda view future window by 24 months (+2 years).
  void loadMoreAgenda() {
    state = state.copyWith(agendaMonthsAfter: state.agendaMonthsAfter + 24);
  }

  /// Marks the one-time Week view landscape rotation tip as seen.
  void markWeekRotationTipSeen() {
    if (state.hasSeenWeekRotationTip) {
      return;
    }
    state = state.copyWith(hasSeenWeekRotationTip: true);
  }

  /// Toggles visibility of a local or native calendar in Drift.
  Future<void> setCalendarVisibility(
    String calendarId, {
    required bool isVisible,
  }) async {
    await ref
        .read(calendarRepositoryProvider)
        .setCalendarVisibility(calendarId, isVisible: isVisible);
  }

  /// Toggles completion of a [TaskCalendarItem] directly from Calendar views.
  Future<void> toggleTaskCompleted(TaskCalendarItem task) async {
    final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
    final nextCompleted = !task.isCompleted;
    await ref
        .read(appDatabaseProvider)
        .taskDao
        .setTaskCompleted(
          task.taskId,
          isCompleted: nextCompleted,
          updatedAtMs: nowMs,
          completedAtMs: nextCompleted ? nowMs : null,
        );
  }

  /// Triggers an on-demand hybrid synchronization with OS native calendars.
  Future<NativeSyncResult> syncNativeCalendars() async {
    if (state.isSyncing) {
      return const NativeSyncResult(status: NativeSyncStatus.synced);
    }
    state = state.copyWith(isSyncing: true);
    try {
      final anchor = state.selectedDate;
      final rangeStart = DateTime.utc(anchor.year - 1, anchor.month, 1);
      final rangeEnd = DateTime.utc(anchor.year + 2, anchor.month, 1);
      return await ref
          .read(calendarRepositoryProvider)
          .syncNativeCalendars(rangeStart, rangeEnd);
    } finally {
      state = state.copyWith(isSyncing: false);
    }
  }
}

/// Reactive stream of all local and native [CalendarAccount]s.
@riverpod
Stream<List<CalendarAccount>> calendarAccounts(Ref ref) {
  return ref.watch(calendarRepositoryProvider).watchCalendars();
}

/// Active [CalendarItemsFilter] derived from persisted [AppSettings].
@riverpod
CalendarItemsFilter calendarItemsFilter(Ref ref) {
  final settings =
      ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
  return CalendarItemsFilter(
    showIgnoredEvents: settings.showIgnoredEvents,
    showTasks: settings.showTasksInCalendar,
    showNotes: settings.showNotesInCalendar,
    showHolidays: settings.holidaysEnabled,
    holidayCountryCode: settings.holidayCountryCode,
    showContactBirthdays: settings.contactsSyncEnabled,
  );
}

/// Reactive stream of unified [CalendarItem]s for a given [CalendarDateRange].
@riverpod
Stream<List<CalendarItem>> calendarItemsForRange(
  Ref ref,
  CalendarDateRange range,
) {
  final repository = ref.watch(calendarRepositoryProvider);
  final filter = ref.watch(calendarItemsFilterProvider);
  return repository.watchCalendarItems(range.start, range.end, filter: filter);
}

/// Device IANA timezone identifier resolved asynchronously for locked-timezone display.
@Riverpod(keepAlive: true)
Future<String> deviceTimezoneId(Ref ref) async {
  try {
    return await ref.watch(deviceTimezoneProviderProvider).getLocalTimezoneId();
  } catch (_) {
    return 'UTC';
  }
}
