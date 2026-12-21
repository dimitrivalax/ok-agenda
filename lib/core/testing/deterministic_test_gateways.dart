// SPDX-License-Identifier: EUPL-1.2

import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/core/notifications/notification_platform_adapter.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/permissions/permission_providers.dart';
import 'package:ok_agenda/core/storage/image_picker_gateway.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/my_day/data/my_day_providers.dart';
import 'package:ok_agenda/features/my_day/data/open_meteo_service.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';

export 'package:ok_agenda/core/clock/clock.dart' show FixedClock;

/// Deterministic in-memory [NativeCalendarGateway] for E2E tests and `main_test.dart`.
final class FakeNativeCalendarGateway implements NativeCalendarGateway {
  FakeNativeCalendarGateway({
    this.permissionGranted = true,
    List<NativeCalendarInfo>? calendars,
    List<NativeCalendarEventData>? events,
  }) : calendars = List<NativeCalendarInfo>.of(
         calendars ?? const <NativeCalendarInfo>[],
       ),
       events = List<NativeCalendarEventData>.of(
         events ?? const <NativeCalendarEventData>[],
       );

  bool permissionGranted;
  final List<NativeCalendarInfo> calendars;
  final List<NativeCalendarEventData> events;

  int _nextId = 1;
  final List<String> deletedNativeEventIds = <String>[];
  final List<NativeEventUpsertInput> createdInputs = <NativeEventUpsertInput>[];
  final List<NativeEventUpsertInput> updatedInputs = <NativeEventUpsertInput>[];

  @override
  Future<bool> hasPermissions() async => permissionGranted;

  @override
  Future<bool> requestPermissions() async => permissionGranted;

  @override
  Future<List<NativeCalendarInfo>> listCalendars() async {
    if (!permissionGranted) {
      throw StateError('Calendar permission denied');
    }
    return List<NativeCalendarInfo>.of(calendars);
  }

  @override
  Future<List<NativeCalendarEventData>> fetchEvents(
    DateTime rangeStart,
    DateTime rangeEnd, {
    List<String>? calendarIds,
  }) async {
    if (!permissionGranted) {
      throw StateError('Calendar permission denied');
    }
    final allowedCalendars = calendarIds?.toSet();
    final startUtc = rangeStart.toUtc();
    final endUtc = rangeEnd.toUtc();
    return events.where((event) {
      if (allowedCalendars != null &&
          allowedCalendars.isNotEmpty &&
          !allowedCalendars.contains(event.nativeCalendarId)) {
        return false;
      }
      final overlaps =
          !event.startAt.toUtc().isAfter(endUtc) &&
          !event.endAt.toUtc().isBefore(startUtc);
      final recurringCandidate =
          event.rrule != null && !event.startAt.toUtc().isAfter(endUtc);
      return overlaps || recurringCandidate;
    }).toList();
  }

  @override
  Future<String> createEvent(NativeEventUpsertInput input) async {
    createdInputs.add(input);
    final newId = 'native-evt-${_nextId++}';
    events.add(
      NativeCalendarEventData(
        nativeEventId: newId,
        nativeCalendarId: input.nativeCalendarId,
        title: input.title,
        startAt: input.startAt,
        endAt: input.endAt,
        isAllDay: input.isAllDay,
        description: input.description,
        location: input.location,
        timezoneId: input.timezoneId ?? 'UTC',
        rrule: input.rrule,
        reminderMinutes: input.reminderMinutes,
      ),
    );
    return newId;
  }

  @override
  Future<void> updateEvent(
    String nativeEventId,
    NativeEventUpsertInput input, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  }) async {
    updatedInputs.add(input);
    final index = events.indexWhere((e) => e.nativeEventId == nativeEventId);
    if (index >= 0) {
      events[index] = NativeCalendarEventData(
        nativeEventId: nativeEventId,
        nativeCalendarId: input.nativeCalendarId,
        title: input.title,
        startAt: input.startAt,
        endAt: input.endAt,
        isAllDay: input.isAllDay,
        description: input.description,
        location: input.location,
        timezoneId: input.timezoneId ?? 'UTC',
        rrule: input.rrule,
        reminderMinutes: input.reminderMinutes,
      );
    }
  }

  @override
  Future<void> deleteEvent(
    String nativeEventId, {
    RecurrenceEditScope scope = RecurrenceEditScope.allEvents,
    DateTime? occurrenceStart,
  }) async {
    deletedNativeEventIds.add(nativeEventId);
    if (scope == RecurrenceEditScope.allEvents) {
      events.removeWhere((e) => e.nativeEventId == nativeEventId);
    }
  }
}

/// Deterministic in-memory [ContactsGateway] for E2E tests and `main_test.dart`.
final class FakeContactsGateway implements ContactsGateway {
  FakeContactsGateway({
    this.permissionGranted = true,
    this.birthdays = const <ContactBirthday>[],
    this.participants = const <ContactParticipant>[],
  });

  bool permissionGranted;
  List<ContactBirthday> birthdays;
  List<ContactParticipant> participants;

  @override
  Future<bool> hasPermission() async => permissionGranted;

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<List<ContactBirthday>> fetchBirthdays() async {
    if (!permissionGranted) {
      return const <ContactBirthday>[];
    }
    return birthdays;
  }

  @override
  Future<List<ContactParticipant>> searchContacts(String query) async {
    if (!permissionGranted) {
      return const <ContactParticipant>[];
    }
    final q = query.trim().toLowerCase();
    return participants
        .where(
          (p) =>
              p.displayName.toLowerCase().contains(q) ||
              p.email.toLowerCase().contains(q),
        )
        .toList();
  }
}

/// Deterministic offline [OpenMeteoService] gateway for E2E tests and `main_test.dart`.
final class FakeWeatherGateway implements OpenMeteoService {
  FakeWeatherGateway({
    required this.clock,
    this.isOffline = false,
    this.currentTemperatureC = 12,
    this.apparentTemperatureC = 10,
    this.currentWeatherCode = 2,
    this.todayTempMinC = 7,
    this.todayTempMaxC = 14,
    this.tomorrowWeatherCode = 61,
    this.tomorrowTempMinC = 6,
    this.tomorrowTempMaxC = 13,
    this.timezone = 'Europe/Paris',
    List<GeocodingCity>? cities,
  }) : cities = cities ?? defaultCities;

  static const List<GeocodingCity> defaultCities = <GeocodingCity>[
    GeocodingCity(
      name: 'Paris',
      latitude: 48.8566,
      longitude: 2.3522,
      country: 'France',
      countryCode: 'FR',
      admin1: 'Île-de-France',
    ),
    GeocodingCity(
      name: 'Lyon',
      latitude: 45.7640,
      longitude: 4.8357,
      country: 'France',
      countryCode: 'FR',
      admin1: 'Auvergne-Rhône-Alpes',
    ),
    GeocodingCity(
      name: 'Marseille',
      latitude: 43.2965,
      longitude: 5.3698,
      country: 'France',
      countryCode: 'FR',
      admin1: 'Provence-Alpes-Côte d’Azur',
    ),
    GeocodingCity(
      name: 'Strasbourg',
      latitude: 48.5734,
      longitude: 7.7521,
      country: 'France',
      countryCode: 'FR',
      admin1: 'Grand Est',
    ),
  ];

  final Clock clock;
  bool isOffline;
  double currentTemperatureC;
  double apparentTemperatureC;
  int currentWeatherCode;
  double todayTempMinC;
  double todayTempMaxC;
  int tomorrowWeatherCode;
  double tomorrowTempMinC;
  double tomorrowTempMaxC;
  String timezone;
  final List<GeocodingCity> cities;

  int fetchForecastCalls = 0;
  int searchCitiesCalls = 0;

  @override
  Future<OpenMeteoForecastDto> fetchForecast({
    required double latitude,
    required double longitude,
  }) async {
    fetchForecastCalls++;
    if (isOffline) {
      throw const OpenMeteoException(
        'Simulated offline mode',
        isNetworkError: true,
      );
    }
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return OpenMeteoForecastDto(
      latitude: latitude,
      longitude: longitude,
      timezone: timezone,
      currentTemperatureC: currentTemperatureC,
      apparentTemperatureC: apparentTemperatureC,
      currentWeatherCode: currentWeatherCode,
      daily: <DailyWeatherForecast>[
        DailyWeatherForecast(
          date: today,
          weatherCode: currentWeatherCode,
          tempMinC: todayTempMinC,
          tempMaxC: todayTempMaxC,
        ),
        DailyWeatherForecast(
          date: tomorrow,
          weatherCode: tomorrowWeatherCode,
          tempMinC: tomorrowTempMinC,
          tempMaxC: tomorrowTempMaxC,
        ),
      ],
    );
  }

  @override
  Future<List<GeocodingCity>> searchCities(
    String query, {
    String language = 'fr',
    int count = 5,
  }) async {
    searchCitiesCalls++;
    if (isOffline) {
      throw const OpenMeteoException(
        'Simulated offline mode',
        isNetworkError: true,
      );
    }
    final trimmed = query.trim().toLowerCase();
    if (trimmed.length < 2) {
      return const <GeocodingCity>[];
    }
    return cities
        .where((city) => city.name.toLowerCase().contains(trimmed))
        .take(count)
        .toList();
  }
}

/// Deterministic [LocationGateway] returning configured coordinates or permission states
/// without invoking GPS or OS popups.
final class FakeLocationService implements LocationGateway {
  FakeLocationService({LocationResult? result})
    : result =
          result ??
          const LocationSuccess(
            latitude: 48.8566,
            longitude: 2.3522,
            cityName: 'Paris',
          );

  LocationResult result;
  int getCurrentPositionCalls = 0;

  @override
  Future<LocationResult> getCurrentPosition({
    bool requestPermission = false,
  }) async {
    getCurrentPositionCalls++;
    return result;
  }
}

/// Deterministic [NotificationPlatformAdapter] recording scheduled and canceled alerts
/// without invoking OS notification plugins or popups.
final class FakeNotificationService implements NotificationPlatformAdapter {
  bool initialized = false;
  bool permissionGranted = true;
  NotificationPayload? launchPayload;
  void Function(NotificationPayload payload)? _tapHandler;

  final Map<int, ScheduledNotificationRequest> scheduled =
      <int, ScheduledNotificationRequest>{};
  final List<int> canceledIds = <int>[];
  int cancelAllCount = 0;

  void simulateTap(NotificationPayload payload) {
    _tapHandler?.call(payload);
  }

  @override
  Future<void> initialize({
    void Function(NotificationPayload payload)? onNotificationTapped,
  }) async {
    initialized = true;
    _tapHandler = onNotificationTapped;
  }

  @override
  Future<bool> requestPermissions() async => permissionGranted;

  @override
  Future<void> schedule(ScheduledNotificationRequest request) async {
    scheduled[request.id] = request;
  }

  @override
  Future<void> cancel(int id) async {
    canceledIds.add(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCount++;
    scheduled.clear();
  }

  @override
  Future<NotificationPayload?> getLaunchNotificationPayload() async {
    final payload = launchPayload;
    launchPayload = null;
    return payload;
  }

  @override
  Future<List<int>> getPendingNotificationIds() async {
    return scheduled.keys.toList();
  }
}

/// Deterministic [PermissionGateway] avoiding OS runtime permission dialogs in E2E tests.
final class FakePermissionGateway implements PermissionGateway {
  FakePermissionGateway({
    this.defaultStatus = AppPermissionStatus.granted,
    Map<AppPermissionType, AppPermissionStatus>? statuses,
  }) : statuses = Map<AppPermissionType, AppPermissionStatus>.of(
         statuses ?? const <AppPermissionType, AppPermissionStatus>{},
       );

  AppPermissionStatus defaultStatus;
  final Map<AppPermissionType, AppPermissionStatus> statuses;
  final List<AppPermissionType> requestedPermissions = <AppPermissionType>[];
  int openAppSettingsCalls = 0;

  @override
  Future<AppPermissionStatus> checkStatus(AppPermissionType permission) async {
    return statuses[permission] ?? defaultStatus;
  }

  @override
  Future<AppPermissionStatus> request(AppPermissionType permission) async {
    requestedPermissions.add(permission);
    return statuses[permission] ?? defaultStatus;
  }

  @override
  Future<bool> openAppSettings() async {
    openAppSettingsCalls++;
    return true;
  }
}

/// Deterministic [ImagePickerGateway] avoiding OS photo/camera pickers in E2E tests.
final class FakeImagePickerGateway implements ImagePickerGateway {
  FakeImagePickerGateway({this.nextImagePath});

  String? nextImagePath;
  final List<MediaPickSource> requestedSources = <MediaPickSource>[];

  @override
  Future<String?> pickImage(MediaPickSource source) async {
    requestedSources.add(source);
    return nextImagePath;
  }
}

/// Complete deterministic test environment bundling an isolated in-memory Drift
/// database and all fake platform gateways for `lib/main_test.dart` and E2E tests.
final class TestAppEnvironment {
  TestAppEnvironment({
    DateTime? initialNow,
    String timezoneId = 'Europe/Paris',
    bool seedDefaultTaskLists = false,
    FakeNativeCalendarGateway? nativeCalendarGateway,
    FakeContactsGateway? contactsGateway,
    FakeWeatherGateway? weatherGateway,
    FakeLocationService? locationService,
    FakeNotificationService? notificationService,
    FakePermissionGateway? permissionGateway,
    FakeImagePickerGateway? imagePickerGateway,
  }) : clock = FixedClock(initialNow ?? DateTime(2026, 12, 18, 8, 30)),
       deviceTimezoneProvider = FixedDeviceTimezoneProvider(timezoneId),
       nativeCalendarGateway =
           nativeCalendarGateway ?? FakeNativeCalendarGateway(),
       contactsGateway = contactsGateway ?? FakeContactsGateway(),
       locationService = locationService ?? FakeLocationService(),
       notificationService = notificationService ?? FakeNotificationService(),
       permissionGateway = permissionGateway ?? FakePermissionGateway(),
       imagePickerGateway = imagePickerGateway ?? FakeImagePickerGateway() {
    this.weatherGateway = weatherGateway ?? FakeWeatherGateway(clock: clock);
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    database = AppDatabase.memory(
      seedDefaultTaskLists: seedDefaultTaskLists,
      clock: clock,
    );
  }

  final FixedClock clock;
  final FixedDeviceTimezoneProvider deviceTimezoneProvider;
  final FakeNativeCalendarGateway nativeCalendarGateway;
  final FakeContactsGateway contactsGateway;
  late final FakeWeatherGateway weatherGateway;
  final FakeLocationService locationService;
  final FakeNotificationService notificationService;
  final FakePermissionGateway permissionGateway;
  final FakeImagePickerGateway imagePickerGateway;
  late final AppDatabase database;

  /// Wraps [child] in a [ProviderScope] wired with all deterministic fakes.
  ProviderScope createScope({
    required Widget child,
    bool closeDatabaseOnDispose = true,
  }) {
    return ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock),
        deviceTimezoneProviderProvider.overrideWithValue(
          deviceTimezoneProvider,
        ),
        appDatabaseProvider.overrideWith((ref) {
          if (closeDatabaseOnDispose) {
            ref.onDispose(() {
              unawaited(database.close());
            });
          }
          return database;
        }),
        nativeCalendarGatewayProvider.overrideWithValue(nativeCalendarGateway),
        contactsGatewayProvider.overrideWithValue(contactsGateway),
        openMeteoServiceProvider.overrideWithValue(weatherGateway),
        locationGatewayProvider.overrideWithValue(locationService),
        notificationPlatformAdapterProvider.overrideWithValue(
          notificationService,
        ),
        permissionGatewayProvider.overrideWithValue(permissionGateway),
        imagePickerGatewayProvider.overrideWithValue(imagePickerGateway),
      ],
      child: child,
    );
  }

  /// Explicitly closes the isolated in-memory Drift database.
  Future<void> dispose() => database.close();
}
