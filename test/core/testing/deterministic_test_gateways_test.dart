// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/storage/image_picker_gateway.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';
import 'package:ok_agenda/features/my_day/data/open_meteo_service.dart';
import 'package:ok_agenda/features/my_day/domain/weather_models.dart';

void main() {
  group('Deterministic test gateways', () {
    test(
      'FakeNativeCalendarGateway supports CRUD and permission gating',
      () async {
        final gateway = FakeNativeCalendarGateway(
          calendars: const <NativeCalendarInfo>[
            NativeCalendarInfo(
              nativeCalendarId: 'cal-1',
              name: 'Work',
              colorHex: 0xFF0A59F7,
            ),
          ],
        );

        expect(await gateway.hasPermissions(), isTrue);
        expect(await gateway.requestPermissions(), isTrue);
        expect((await gateway.listCalendars()).length, 1);

        final id = await gateway.createEvent(
          NativeEventUpsertInput(
            nativeCalendarId: 'cal-1',
            title: 'Kickoff',
            startAt: DateTime.utc(2026, 12, 18, 9),
            endAt: DateTime.utc(2026, 12, 18, 10),
          ),
        );
        expect(gateway.createdInputs.length, 1);

        final fetched = await gateway.fetchEvents(
          DateTime.utc(2026, 12, 18),
          DateTime.utc(2026, 12, 19),
          calendarIds: const <String>['cal-1'],
        );
        expect(fetched.single.title, 'Kickoff');

        await gateway.updateEvent(
          id,
          NativeEventUpsertInput(
            nativeCalendarId: 'cal-1',
            title: 'Kickoff v2',
            startAt: DateTime.utc(2026, 12, 18, 9),
            endAt: DateTime.utc(2026, 12, 18, 10),
          ),
        );
        expect(gateway.updatedInputs.length, 1);
        expect(gateway.events.single.title, 'Kickoff v2');

        await gateway.deleteEvent(id);
        expect(gateway.deletedNativeEventIds, contains(id));
        expect(gateway.events, isEmpty);

        gateway.permissionGranted = false;
        await expectLater(gateway.listCalendars(), throwsStateError);
        await expectLater(
          gateway.fetchEvents(DateTime.utc(2026), DateTime.utc(2027)),
          throwsStateError,
        );
      },
    );

    test(
      'FakeContactsGateway filters participants and respects permission',
      () async {
        final gateway = FakeContactsGateway(
          birthdays: const <ContactBirthday>[
            ContactBirthday(
              contactId: 'c1',
              displayName: 'Alice',
              month: 12,
              day: 18,
            ),
          ],
          participants: const <ContactParticipant>[
            ContactParticipant(
              contactId: 'c1',
              displayName: 'Alice',
              email: 'alice@ok-agenda.org',
            ),
          ],
        );

        expect(await gateway.hasPermission(), isTrue);
        expect(await gateway.requestPermission(), isTrue);
        expect((await gateway.fetchBirthdays()).length, 1);
        expect((await gateway.searchContacts('alice')).length, 1);

        gateway.permissionGranted = false;
        expect(await gateway.fetchBirthdays(), isEmpty);
        expect(await gateway.searchContacts('alice'), isEmpty);
      },
    );

    test('FakeWeatherGateway & FakeLocationService handle online and offline modes', () async {
      final clock = FixedClock(DateTime(2026, 12, 18, 8, 30));
      final weather = FakeWeatherGateway(clock: clock);
      final location = FakeLocationService();

      final pos = await location.getCurrentPosition(requestPermission: true);
      expect(pos, isA<LocationSuccess>());
      expect(location.getCurrentPositionCalls, 1);

      final forecast = await weather.fetchForecast(
        latitude: 48.8566,
        longitude: 2.3522,
      );
      expect(forecast.currentTemperatureC, 12);
      expect(forecast.daily.length, 2);

      expect(await weather.searchCities('p'), isEmpty);
      expect((await weather.searchCities('Par')).single.name, 'Paris');

      weather.isOffline = true;
      await expectLater(
        weather.fetchForecast(latitude: 48.8566, longitude: 2.3522),
        throwsA(isA<OpenMeteoException>()),
      );
      await expectLater(
        weather.searchCities('Lyon'),
        throwsA(isA<OpenMeteoException>()),
      );
    });

    test(
      'FakeNotificationService, FakePermissionGateway & FakeImagePickerGateway',
      () async {
        final notif = FakeNotificationService();
        NotificationPayload? tapped;
        await notif.initialize(onNotificationTapped: (p) => tapped = p);
        expect(notif.initialized, isTrue);
        expect(await notif.requestPermissions(), isTrue);

        final req = ScheduledNotificationRequest(
          id: 42,
          channel: NotificationChannelType.events,
          title: 'Test',
          body: 'Body',
          scheduledAt: DateTime.utc(2026, 12, 18, 9),
          timezoneId: 'Europe/Paris',
          payload: const NotificationPayload(
            type: NotificationTargetType.event,
            id: 'e1',
          ),
        );
        await notif.schedule(req);
        expect(await notif.getPendingNotificationIds(), <int>[42]);
        notif.simulateTap(req.payload);
        expect(tapped?.id, 'e1');

        await notif.cancel(42);
        expect(notif.canceledIds, <int>[42]);
        await notif.cancelAll();
        expect(notif.cancelAllCount, 1);

        final perms = FakePermissionGateway(
          statuses: <AppPermissionType, AppPermissionStatus>{
            AppPermissionType.location: AppPermissionStatus.denied,
          },
        );
        expect(
          await perms.checkStatus(AppPermissionType.location),
          AppPermissionStatus.denied,
        );
        expect(
          await perms.request(AppPermissionType.calendar),
          AppPermissionStatus.granted,
        );
        expect(await perms.openAppSettings(), isTrue);
        expect(perms.openAppSettingsCalls, 1);

        final picker = FakeImagePickerGateway(nextImagePath: '/tmp/photo.png');
        expect(
          await picker.pickImage(MediaPickSource.gallery),
          '/tmp/photo.png',
        );
        expect(picker.requestedSources, <MediaPickSource>[
          MediaPickSource.gallery,
        ]);
      },
    );
  });
}
