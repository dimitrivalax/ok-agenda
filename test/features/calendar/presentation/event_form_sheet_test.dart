// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/app.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/permissions/permission_providers.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart'
    show FakePermissionGateway;
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/settings/domain/app_settings.dart';
import 'package:ok_agenda/features/settings/presentation/settings_providers.dart';
import 'package:path/path.dart' as p;

import '../calendar_fakes.dart';

/// Minimal valid 1x1 transparent PNG bytes so `Image.file` decodes in widget tests.
const List<int> _kSamplePngBytes = <int>[
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0A,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0x00,
  0x01,
  0x00,
  0x00,
  0x05,
  0x00,
  0x01,
  0x0D,
  0x0A,
  0x2D,
  0xB4,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
];

Future<
  ({
    AppDatabase db,
    FixedClock clock,
    ProviderContainer container,
    Directory tempDir,
    FakeImagePickerGateway imagePicker,
  })
>
_pumpApp(
  WidgetTester tester, {
  List<ContactParticipant> contacts = const <ContactParticipant>[],
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final tempDir = Directory.systemTemp.createTempSync('ok_agenda_form_ui_');
  addTearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  final clock = FixedClock(DateTime(2026, 12, 18, 8, 26));
  final db = AppDatabase.memory(seedDefaultTaskLists: false, clock: clock);
  addTearDown(db.close);

  final mediaStorage = FakeLocalMediaStorage(tempDir);
  final imagePicker = FakeImagePickerGateway();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(clock),
        appDatabaseProvider.overrideWithValue(db),
        nativeCalendarGatewayProvider.overrideWithValue(
          FakeNativeCalendarGateway(),
        ),
        contactsGatewayProvider.overrideWithValue(
          FakeContactsGateway(participants: contacts),
        ),
        notificationPlatformAdapterProvider.overrideWithValue(
          FakeNotificationPlatformAdapter(),
        ),
        deviceTimezoneProviderProvider.overrideWithValue(
          FixedDeviceTimezoneProvider('Europe/Paris'),
        ),
        localMediaStorageProvider.overrideWithValue(mediaStorage),
        imagePickerGatewayProvider.overrideWithValue(imagePicker),
        permissionGatewayProvider.overrideWithValue(FakePermissionGateway()),
      ],
      child: const OkAgendaApp(),
    ),
  );
  await tester.pumpAndSettle();

  final container = ProviderScope.containerOf(
    tester.element(find.byType(OkAgendaApp)),
  );
  return (
    db: db,
    clock: clock,
    container: container,
    tempDir: tempDir,
    imagePicker: imagePicker,
  );
}

void main() {
  group('EventFormSheet — create, validate, Honor types & edit', () {
    testWidgets(
      'opens from FAB, disables save when title empty, and creates a complete event',
      (tester) async {
        final env = await _pumpApp(
          tester,
          contacts: const <ContactParticipant>[
            ContactParticipant(
              contactId: 'c1',
              displayName: 'Alice Martin',
              email: 'alice@example.com',
            ),
          ],
        );

        final sampleImg = File(p.join(env.tempDir.path, 'photo.png'))
          ..writeAsBytesSync(_kSamplePngBytes);
        env.imagePicker.nextImagePath = sampleImg.path;

        // Open form via FAB +
        await tester.tap(find.byKey(const ValueKey<String>('fab_add')));
        await tester.pumpAndSettle();

        // All contractual ValueKeys are mounted.
        expect(
          find.byKey(const ValueKey<String>('event_type_default')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('event_type_birthday')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('event_type_important')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('event_type_task')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('event_title_input')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('event_all_day_switch')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('event_save_button')),
          findsOneWidget,
        );

        // Save button is disabled while title is empty.
        final saveBtnBefore = tester.widget<IconButton>(
          find.byKey(const ValueKey<String>('event_save_button')),
        );
        expect(saveBtnBefore.onPressed, isNull);

        // Select "Jours importants" + emoji + title
        await tester.tap(
          find.byKey(const ValueKey<String>('event_type_important')),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('event_emoji_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey<String>('emoji_option_2')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('event_title_input')),
          'Lancement v1.0',
        );
        await tester.pumpAndSettle();

        // Save button is now enabled.
        final saveBtnAfter = tester.widget<IconButton>(
          find.byKey(const ValueKey<String>('event_save_button')),
        );
        expect(saveBtnAfter.onPressed, isNotNull);

        final formScroll = find
            .descendant(
              of: find.byKey(const ValueKey<String>('event_form_scroll')),
              matching: find.byType(Scrollable),
            )
            .first;

        // Add a second reminder (30 min) and remove the default 10 min reminder.
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('event_add_reminder_button')),
          200,
          scrollable: formScroll,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('event_add_reminder_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('reminder_preset_30')),
        );
        await tester.pumpAndSettle();
        expect(find.text('30 minutes avant'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey<String>('event_reminder_remove_10')),
        );
        await tester.pumpAndSettle();
        expect(find.text('10 minutes avant'), findsNothing);

        // Enter location & select High priority
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('event_location_input')),
          200,
          scrollable: formScroll,
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('event_location_input')),
          'Lyon Part-Dieu',
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('event_priority_high')),
          200,
          scrollable: formScroll,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('event_priority_high')),
        );
        await tester.pumpAndSettle();

        // Add attendee from Contacts
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('event_add_attendee_button')),
          200,
          scrollable: formScroll,
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('event_add_attendee_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('attendee_contact_c1')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Alice Martin'), findsOneWidget);

        // Add description + image from gallery
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey<String>('event_add_image_button')),
          200,
          scrollable: formScroll,
        );
        await tester.enterText(
          find.byKey(const ValueKey<String>('event_description_input')),
          'Checklist de mise en prod',
        );
        await tester.tap(
          find.byKey(const ValueKey<String>('event_add_image_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('media_source_gallery')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey<String>('event_form_image_preview')),
          findsOneWidget,
        );

        // Save event!
        await tester.tap(
          find.byKey(const ValueKey<String>('event_save_button')),
        );
        await tester.pumpAndSettle();

        // Back on Calendar Month view showing the newly created event!
        expect(find.text('⭐ Lancement v1.0'), findsOneWidget);

        // Verify persisted values in Drift.
        final rows = await env.db.calendarDao.getEventsForCalendar(
          DatabaseDefaults.defaultCalendarId,
        );
        expect(rows.length, 1);
        final saved = await env.container
            .read(calendarRepositoryProvider)
            .getEventById(rows.single.id);
        expect(saved, isNotNull);
        expect(saved!.eventType, CalendarEventType.importantDay);
        expect(saved.emoji, '⭐');
        expect(saved.location, 'Lyon Part-Dieu');
        expect(saved.priority, EventPriority.high);
        expect(saved.reminders.map((r) => r.minutesBefore), <int>[30]);
        expect(saved.attendees.length, 1);
        expect(saved.attendees.single.email, 'alice@example.com');
        expect(saved.description, 'Checklist de mise en prod');
        expect(saved.imagePath, isNotNull);
      },
    );

    testWidgets(
      'Birthday mode toggles all-day and sets yearly recurrence; Task mode saves to tasks table',
      (tester) async {
        final env = await _pumpApp(tester);

        await tester.tap(find.byKey(const ValueKey<String>('fab_add')));
        await tester.pumpAndSettle();

        // Tap Birthday type -> All-day ON, Tous les ans displayed, time chips hidden.
        await tester.tap(
          find.byKey(const ValueKey<String>('event_type_birthday')),
        );
        await tester.pumpAndSettle();

        final allDaySwitch = tester.widget<Switch>(
          find.byKey(const ValueKey<String>('event_all_day_switch')),
        );
        expect(allDaySwitch.value, isTrue);
        expect(find.text('Tous les ans'), findsOneWidget);
        expect(
          find.byKey(const ValueKey<String>('event_start_time_chip')),
          findsNothing,
        );

        // Switch to Task shortcut and create a task.
        await tester.tap(find.byKey(const ValueKey<String>('event_type_task')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey<String>('event_title_input')),
          'Préparer la démo',
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('event_save_button')),
        );
        await tester.pumpAndSettle();

        final tasks = await env.db.select(env.db.tasks).get();
        expect(tasks.length, 1);
        expect(tasks.single.title, 'Préparer la démo');
      },
    );

    testWidgets('edits an existing event and renders cleanly in dark mode', (
      tester,
    ) async {
      final env = await _pumpApp(tester);
      await env.container
          .read(settingsRepositoryProvider)
          .updateSettings((s) => s.copyWith(themeMode: AppThemeMode.dark));
      await tester.pumpAndSettle();

      final repo = env.container.read(calendarRepositoryProvider);
      await repo.saveEvent(
        CalendarEvent(
          id: 'evt-edit-1',
          calendarId: DatabaseDefaults.defaultCalendarId,
          title: 'Ancien titre',
          location: 'Paris',
          startAt: DateTime.utc(2026, 12, 18, 14, 0),
          endAt: DateTime.utc(2026, 12, 18, 15, 0),
          timezoneId: 'Europe/Paris',
          updatedAt: env.clock.now().toUtc(),
        ),
      );
      await tester.pumpAndSettle();

      // Open event detail -> tap Edit -> modify title -> Save.
      await tester.tap(find.text('Ancien titre'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const ValueKey<String>('event_detail_edit_button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ancien titre'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey<String>('event_title_input')),
        'Nouveau titre',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey<String>('event_save_button')));
      await tester.pumpAndSettle();

      final updated = await repo.getEventById('evt-edit-1');
      expect(updated, isNotNull);
      expect(updated!.title, 'Nouveau titre');
      expect(find.text('Nouveau titre'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
