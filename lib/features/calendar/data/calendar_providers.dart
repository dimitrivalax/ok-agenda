// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_repository_impl.dart';
import 'package:ok_agenda/features/calendar/data/device_calendar_native_gateway.dart';
import 'package:ok_agenda/features/calendar/data/flutter_contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/data/flutter_device_timezone_provider.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_repository.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/holiday_service.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'calendar_providers.g.dart';

@Riverpod(keepAlive: true)
TimezoneService timezoneService(Ref ref) => TimezoneService();

@Riverpod(keepAlive: true)
DeviceTimezoneProvider deviceTimezoneProvider(Ref ref) =>
    const FlutterDeviceTimezoneProvider();

@Riverpod(keepAlive: true)
RruleEngine rruleEngine(Ref ref) {
  final timezoneService = ref.watch(timezoneServiceProvider);
  return RruleEngine(timezoneService: timezoneService);
}

@Riverpod(keepAlive: true)
HolidayService holidayService(Ref ref) => HolidayService();

@Riverpod(keepAlive: true)
NativeCalendarGateway nativeCalendarGateway(Ref ref) =>
    DeviceCalendarNativeGateway();

@Riverpod(keepAlive: true)
ContactsGateway contactsGateway(Ref ref) => const FlutterContactsGateway();

@Riverpod(keepAlive: true)
CalendarRepository calendarRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  final clock = ref.watch(clockProvider);
  final nativeGateway = ref.watch(nativeCalendarGatewayProvider);
  final contactsGateway = ref.watch(contactsGatewayProvider);
  final rruleEngine = ref.watch(rruleEngineProvider);
  final holidayService = ref.watch(holidayServiceProvider);
  final notificationService = ref.watch(localNotificationServiceProvider);
  final settingsRepository = ref.watch(settingsRepositoryProvider);
  final mediaStorage = ref.watch(localMediaStorageProvider);

  return CalendarRepositoryImpl(
    calendarDao: db.calendarDao,
    taskDao: db.taskDao,
    noteDao: db.noteDao,
    nativeCalendarGateway: nativeGateway,
    contactsGateway: contactsGateway,
    rruleEngine: rruleEngine,
    holidayService: holidayService,
    clock: clock,
    orphanedAttachmentCleaner: (imagePath) async {
      await mediaStorage.deleteImage(imagePath);
    },
    onCancelNotifications: notificationService.cancelNotifications,
    onScheduleChanged: () async {
      final settings = await settingsRepository.getSettings();
      await notificationService.rescheduleFromDatabase(
        calendarDao: db.calendarDao,
        taskDao: db.taskDao,
        noteDao: db.noteDao,
        notificationsEnabled: settings.notificationsEnabled,
        allDayReminderMinutes: settings.allDayReminderMinutes,
      );
    },
  );
}
