// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/my_day/data/my_day_providers.dart';
import 'package:ok_agenda/features/my_day/domain/my_day_agenda_use_case.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:ok_agenda/features/tasks/data/task_providers.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'my_day_controller.g.dart';

/// UI state for the `/my-day` tab (`0` = today, `1` = tomorrow).
final class MyDayUiState {
  const MyDayUiState({this.showingTomorrow = false, this.isSyncing = false});

  final bool showingTomorrow;
  final bool isSyncing;

  int get dayOffset => showingTomorrow ? 1 : 0;

  MyDayUiState copyWith({bool? showingTomorrow, bool? isSyncing}) {
    return MyDayUiState(
      showingTomorrow: showingTomorrow ?? this.showingTomorrow,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }
}

/// Controller for `/my-day` day switching (Today ↔ Tomorrow) and inline task actions.
@Riverpod(keepAlive: true)
class MyDayController extends _$MyDayController {
  @override
  MyDayUiState build() => const MyDayUiState();

  /// Switches to the Tomorrow view (`dayOffset = 1`).
  void showTomorrow() {
    if (state.showingTomorrow) {
      return;
    }
    state = state.copyWith(showingTomorrow: true);
  }

  /// Switches back to Today (`dayOffset = 0`).
  void showToday() {
    if (!state.showingTomorrow) {
      return;
    }
    state = state.copyWith(showingTomorrow: false);
  }

  /// Sets the displayed page index (`0` = Today, `1` = Tomorrow).
  void setPageIndex(int index) {
    final tomorrow = index == 1;
    if (state.showingTomorrow == tomorrow) {
      return;
    }
    state = state.copyWith(showingTomorrow: tomorrow);
  }

  /// Toggles completion of a [TaskCalendarItem] inline, returning the completion
  /// result so the UI can show an Undo SnackBar.
  Future<TaskCompletionResult?> toggleTaskCompleted(TaskCalendarItem task) {
    return ref
        .read(taskRepositoryProvider)
        .toggleTaskCompleted(task.taskId, forceCompleted: !task.isCompleted);
  }

  /// Reverts a previous inline task completion toggle.
  Future<void> undoTaskCompletion(TaskCompletionResult result) {
    return ref.read(taskRepositoryProvider).undoTaskCompletion(result);
  }

  /// Postpones all overdue tasks to today.
  Future<int> postponeAllOverdueToToday(List<TaskCalendarItem> overdueTasks) {
    return ref
        .read(myDayAgendaUseCaseProvider)
        .postponeAllOverdueToToday(overdueTasks);
  }

  /// Triggers a hybrid native calendar sync via [CalendarController].
  Future<NativeSyncResult> syncNativeCalendars() async {
    if (state.isSyncing) {
      return const NativeSyncResult(status: NativeSyncStatus.synced);
    }
    state = state.copyWith(isSyncing: true);
    try {
      return await ref
          .read(calendarControllerProvider.notifier)
          .syncNativeCalendars();
    } finally {
      state = state.copyWith(isSyncing: false);
    }
  }
}

/// Async controller managing Open-Meteo weather loading, manual refresh,
/// GPS permission prompts, and manual city selection.
@Riverpod(keepAlive: true)
class WeatherController extends _$WeatherController {
  @override
  Future<WeatherState> build() async {
    // Only re-trigger weather resolution when weather location preferences change.
    final weatherPrefs = ref.watch(
      appSettingsProvider.select((asyncSettings) {
        final settings = asyncSettings.asData?.value;
        if (settings == null) {
          return null;
        }
        return (
          useGps: settings.weatherUseGps,
          city: settings.weatherManualCity,
          lat: settings.weatherManualLat,
          lon: settings.weatherManualLon,
        );
      }),
    );

    final settings = weatherPrefs != null
        ? AppSettings(
            weatherUseGps: weatherPrefs.useGps,
            weatherManualCity: weatherPrefs.city,
            weatherManualLat: weatherPrefs.lat,
            weatherManualLon: weatherPrefs.lon,
          )
        : await ref.read(settingsRepositoryProvider).getSettings();

    final repo = ref.watch(weatherRepositoryProvider);
    return repo.getWeather(settings: settings);
  }

  /// Forces a live Open-Meteo refresh bypassing the 30-minute cache TTL.
  Future<WeatherState> refresh({bool requestGpsPermission = false}) async {
    final settings = await ref.read(settingsRepositoryProvider).getSettings();
    final repo = ref.read(weatherRepositoryProvider);
    final result = await repo.getWeather(
      settings: settings,
      forceRefresh: true,
      requestGpsPermission: requestGpsPermission,
    );
    state = AsyncData<WeatherState>(result);
    return result;
  }

  /// Enables GPS mode if needed, requests GPS permission, and fetches weather.
  Future<WeatherState> enableGpsAndRefresh() async {
    await ref.read(settingsControllerProvider.notifier).setWeatherUseGps(true);
    return refresh(requestGpsPermission: true);
  }

  /// Persists a manually selected city and immediately loads its weather.
  Future<WeatherState> selectManualCity(GeocodingCity city) async {
    await ref
        .read(settingsControllerProvider.notifier)
        .setWeatherManualLocation(
          city: city.name,
          lat: city.latitude,
          lon: city.longitude,
        );
    final settings = await ref.read(settingsRepositoryProvider).getSettings();
    final result = await ref
        .read(weatherRepositoryProvider)
        .getWeather(settings: settings, forceRefresh: true);
    state = AsyncData<WeatherState>(result);
    return result;
  }

  /// Searches candidate cities via Open-Meteo Geocoding API.
  Future<List<GeocodingCity>> searchCities(
    String query, {
    String language = 'fr',
  }) {
    return ref
        .read(weatherRepositoryProvider)
        .searchCities(query, language: language);
  }
}

/// Reactive [MyDayAgenda] stream for `today + dayOffset` (`0` = today, `1` = tomorrow).
@riverpod
Stream<MyDayAgenda> myDayAgendaForOffset(Ref ref, int dayOffset) {
  final useCase = ref.watch(myDayAgendaUseCaseProvider);
  final clock = ref.watch(clockProvider);
  final filter = ref.watch(calendarItemsFilterProvider);
  final settings =
      ref.watch(appSettingsProvider).asData?.value ?? const AppSettings();
  final deviceTimezoneId =
      ref.watch(deviceTimezoneIdProvider).asData?.value ?? 'UTC';
  final now = clock.now();
  final targetDate = DateTime(now.year, now.month, now.day + dayOffset);

  return useCase.watchForDay(
    targetDate,
    filter: filter,
    settings: settings,
    deviceTimezoneId: deviceTimezoneId,
  );
}
