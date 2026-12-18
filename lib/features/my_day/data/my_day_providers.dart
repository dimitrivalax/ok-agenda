// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/my_day/data/geolocator_location_gateway.dart';
import 'package:ok_agenda/features/my_day/data/open_meteo_service.dart';
import 'package:ok_agenda/features/my_day/data/weather_repository_impl.dart';
import 'package:ok_agenda/features/my_day/domain/my_day_agenda_use_case.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';
import 'package:ok_agenda/features/tasks/data/task_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'my_day_providers.g.dart';

/// Provides the Open-Meteo HTTP client (overridable in tests).
@Riverpod(keepAlive: true)
OpenMeteoService openMeteoService(Ref ref) {
  return OpenMeteoService();
}

/// Provides the platform GPS [LocationGateway] (overridable in tests & E2E).
@Riverpod(keepAlive: true)
LocationGateway locationGateway(Ref ref) {
  return const GeolocatorLocationGateway();
}

/// Provides the Drift-cached [WeatherRepository].
@Riverpod(keepAlive: true)
WeatherRepository weatherRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final service = ref.watch(openMeteoServiceProvider);
  final locationGateway = ref.watch(locationGatewayProvider);
  final clock = ref.watch(clockProvider);
  return WeatherRepositoryImpl(
    openMeteoService: service,
    cacheDao: db.cacheDao,
    locationGateway: locationGateway,
    clock: clock,
  );
}

/// Provides the [MyDayAgendaUseCase] combining calendar items and overdue tasks.
@Riverpod(keepAlive: true)
MyDayAgendaUseCase myDayAgendaUseCase(Ref ref) {
  final calendarRepository = ref.watch(calendarRepositoryProvider);
  final taskRepository = ref.watch(taskRepositoryProvider);
  final clock = ref.watch(clockProvider);
  final timezoneService = ref.watch(timezoneServiceProvider);
  return MyDayAgendaUseCase(
    calendarRepository: calendarRepository,
    taskRepository: taskRepository,
    clock: clock,
    timezoneService: timezoneService,
  );
}
