// SPDX-License-Identifier: EUPL-1.2

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/core/clock/clock.dart';
import 'package:ok_agenda/core/database/app_database.dart';
import 'package:ok_agenda/core/database/database_defaults.dart';
import 'package:ok_agenda/core/database/database_provider.dart';
import 'package:ok_agenda/core/notifications/notification_providers.dart';
import 'package:ok_agenda/core/storage/image_picker_gateway.dart';
import 'package:ok_agenda/core/storage/local_media_storage.dart';
import 'package:ok_agenda/core/storage/storage_providers.dart';
import 'package:ok_agenda/features/calendar/data/calendar_providers.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_event.dart';
import 'package:ok_agenda/features/calendar/domain/timezone_service.dart';
import 'package:ok_agenda/features/calendar/presentation/calendar_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_controller.dart';
import 'package:ok_agenda/features/calendar/presentation/event_form_state.dart';
import 'package:path/path.dart' as p;

import '../calendar_fakes.dart';

void main() {
  late Directory tempDir;
  late FileLocalMediaStorage mediaStorage;
  late FakeImagePickerGateway imagePicker;
  late FixedClock clock;
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ok_agenda_form_ctrl_');
    mediaStorage = FileLocalMediaStorage(
      rootDirectoryProvider: () async => tempDir,
    );
    imagePicker = FakeImagePickerGateway();
    clock = FixedClock(DateTime(2026, 12, 18, 8, 26));
    db = AppDatabase.memory(seedDefaultTaskLists: false, clock: clock);

    container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(clock),
        appDatabaseProvider.overrideWithValue(db),
        nativeCalendarGatewayProvider.overrideWithValue(
          FakeNativeCalendarGateway(),
        ),
        contactsGatewayProvider.overrideWithValue(FakeContactsGateway()),
        notificationPlatformAdapterProvider.overrideWithValue(
          FakeNotificationPlatformAdapter(),
        ),
        deviceTimezoneProviderProvider.overrideWithValue(
          FixedDeviceTimezoneProvider('Europe/Paris'),
        ),
        localMediaStorageProvider.overrideWithValue(mediaStorage),
        imagePickerGatewayProvider.overrideWithValue(imagePicker),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('EventFormController — initialization & validation', () {
    test('initializes defaults with 10-min reminder, default calendar, and disabled save', () async {
      const args = EventFormArgs();
      final sub = container.listen(
        eventFormControllerProvider(args),
        (_, _) {},
      );
      addTearDown(sub.close);

      // Allow async device timezone hydration to settle.
      await container.read(deviceTimezoneIdProvider.future);
      await Future<void>.delayed(Duration.zero);

      final state = container.read(eventFormControllerProvider(args));
      expect(state.isEditing, isFalse);
      expect(state.canSave, isFalse);
      expect(state.calendarId, DatabaseDefaults.defaultCalendarId);
      expect(state.reminderMinutes, <int>[10]);
      expect(state.timezoneId, 'Europe/Paris');
      expect(
        state.endLocal.difference(state.startLocal),
        const Duration(hours: 1),
      );

      // Rejects saving blank title.
      final notifier = container.read(
        eventFormControllerProvider(args).notifier,
      );
      notifier.setTitle('   ');
      expect(
        container.read(eventFormControllerProvider(args)).canSave,
        isFalse,
      );
      final failed = await notifier.save();
      expect(failed, isA<EventSaveFailedOutcome>());

      notifier.setTitle('Réunion produit');
      expect(container.read(eventFormControllerProvider(args)).canSave, isTrue);
    });

    test(
      'maintains end >= start invariant when moving start or end dates/times',
      () {
        final args = EventFormArgs(
          initialStart: DateTime(2026, 12, 18, 10, 0),
          initialEnd: DateTime(2026, 12, 18, 11, 30),
        );
        final sub = container.listen(
          eventFormControllerProvider(args),
          (_, _) {},
        );
        addTearDown(sub.close);

        final notifier = container.read(
          eventFormControllerProvider(args).notifier,
        );

        // Moving start after end preserves the 1h30 duration.
        notifier.setStartTime(14, 0);
        var state = container.read(eventFormControllerProvider(args));
        expect(state.startLocal, DateTime(2026, 12, 18, 14, 0));
        expect(state.endLocal, DateTime(2026, 12, 18, 15, 30));

        // Moving end before start clamps end to start.
        notifier.setEndTime(12, 0);
        state = container.read(eventFormControllerProvider(args));
        expect(state.endLocal, DateTime(2026, 12, 18, 14, 0));

        // Moving start date forward preserves duration.
        notifier.setEndTime(16, 0);
        notifier.setStartDate(DateTime(2026, 12, 20));
        state = container.read(eventFormControllerProvider(args));
        expect(state.startLocal, DateTime(2026, 12, 20, 14, 0));
        expect(state.endLocal, DateTime(2026, 12, 20, 16, 0));

        // Moving end date before start clamps end to start.
        notifier.setEndDate(DateTime(2026, 12, 19));
        state = container.read(eventFormControllerProvider(args));
        expect(state.endLocal, DateTime(2026, 12, 20, 14, 0));
      },
    );

    test('Honor Birthday mode pre-configures all-day, yearly recurrence, and same-day reminder', () {
      const args = EventFormArgs();
      final sub = container.listen(
        eventFormControllerProvider(args),
        (_, _) {},
      );
      addTearDown(sub.close);

      final notifier = container.read(
        eventFormControllerProvider(args).notifier,
      );
      notifier.setMode(EventFormMode.birthday);

      final state = container.read(eventFormControllerProvider(args));
      expect(state.eventType, CalendarEventType.birthday);
      expect(state.isAllDay, isTrue);
      expect(state.rrule, 'FREQ=YEARLY');
      expect(state.reminderMinutes, <int>[0]);
      expect(state.startLocal, state.endLocal);
    });
  });

  group('EventFormController — reminders, attendees, media & persistence', () {
    test(
      'supports up to 5 deduplicated sorted reminders and attendee validation',
      () {
        const args = EventFormArgs();
        final sub = container.listen(
          eventFormControllerProvider(args),
          (_, _) {},
        );
        addTearDown(sub.close);

        final notifier = container.read(
          eventFormControllerProvider(args).notifier,
        );
        // Initial default reminder is [10].
        expect(notifier.addReminder(10), isFalse); // duplicate
        expect(notifier.addReminder(5), isTrue);
        expect(notifier.addReminder(30), isTrue);
        expect(notifier.addReminder(60), isTrue);
        expect(notifier.addReminder(1440), isTrue);
        expect(notifier.addReminder(0), isFalse); // exceeds max 5

        var state = container.read(eventFormControllerProvider(args));
        expect(state.reminderMinutes, <int>[5, 10, 30, 60, 1440]);
        expect(state.canAddReminder, isFalse);

        notifier.removeReminder(30);
        state = container.read(eventFormControllerProvider(args));
        expect(state.reminderMinutes, <int>[5, 10, 60, 1440]);
        expect(state.canAddReminder, isTrue);

        // Attendees validation & deduplication.
        expect(notifier.addAttendeeEmail('not-an-email'), isFalse);
        expect(
          notifier.addAttendeeEmail('alice@example.com', name: 'Alice'),
          isTrue,
        );
        expect(notifier.addAttendeeEmail('ALICE@EXAMPLE.COM'), isFalse);
        expect(
          container.read(eventFormControllerProvider(args)).attendees.length,
          1,
        );

        notifier.removeAttendee(
          const EventAttendee(email: 'alice@example.com'),
        );
        expect(
          container.read(eventFormControllerProvider(args)).attendees,
          isEmpty,
        );
      },
    );

    test('copies attached image via LocalMediaStorage and cleans up on discard or replacement', () async {
      final sample1 = File(p.join(tempDir.path, 'src1.jpg'))
        ..writeAsBytesSync(<int>[1, 2, 3]);
      final sample2 = File(p.join(tempDir.path, 'src2.png'))
        ..writeAsBytesSync(<int>[4, 5, 6]);

      // Discard scenario: imported file is deleted when form is cancelled.
      const cancelArgs = EventFormArgs();
      final cancelSub = container.listen(
        eventFormControllerProvider(cancelArgs),
        (_, _) {},
      );
      addTearDown(cancelSub.close);

      imagePicker.nextImagePath = sample1.path;
      final cancelNotifier = container.read(
        eventFormControllerProvider(cancelArgs).notifier,
      );
      expect(
        await cancelNotifier.attachImageFromSource(MediaPickSource.gallery),
        isTrue,
      );
      final importedOnCancel = container
          .read(eventFormControllerProvider(cancelArgs))
          .imagePath!;
      expect(await mediaStorage.exists(importedOnCancel), isTrue);

      await cancelNotifier.discardChanges();
      expect(await mediaStorage.exists(importedOnCancel), isFalse);

      // Replace & save scenario: intermediate file is cleaned up, final file kept.
      final saveArgs = EventFormArgs(
        initialStart: DateTime(2026, 12, 18, 9, 0),
        initialEnd: DateTime(2026, 12, 18, 10, 0),
      );
      final saveSub = container.listen(
        eventFormControllerProvider(saveArgs),
        (_, _) {},
      );
      addTearDown(saveSub.close);

      final saveNotifier = container.read(
        eventFormControllerProvider(saveArgs).notifier,
      );
      saveNotifier.setTitle('Déjeuner');
      expect(await saveNotifier.attachImageFromPath(sample1.path), isTrue);
      final firstStored = container
          .read(eventFormControllerProvider(saveArgs))
          .imagePath!;

      expect(await saveNotifier.attachImageFromPath(sample2.path), isTrue);
      final secondStored = container
          .read(eventFormControllerProvider(saveArgs))
          .imagePath!;

      final outcome = await saveNotifier.save();
      expect(outcome, isA<EventSavedOutcome>());
      expect(await mediaStorage.exists(firstStored), isFalse);
      expect(await mediaStorage.exists(secondStored), isTrue);

      final saved = (outcome as EventSavedOutcome).event;
      final fetched = await container
          .read(calendarRepositoryProvider)
          .getEventById(saved.id);
      expect(fetched, isNotNull);
      expect(fetched!.title, 'Déjeuner');
      expect(fetched.imagePath, secondStored);
    });

    test(
      'Honor À faire shortcut persists a task directly into TaskDao',
      () async {
        const args = EventFormArgs();
        final sub = container.listen(
          eventFormControllerProvider(args),
          (_, _) {},
        );
        addTearDown(sub.close);

        final notifier = container.read(
          eventFormControllerProvider(args).notifier,
        );
        notifier
          ..setMode(EventFormMode.taskShortcut)
          ..setTitle('Acheter des fleurs')
          ..setPriority(EventPriority.high)
          ..setDescription('Bouquet tulipes');

        final outcome = await notifier.save();
        expect(outcome, isA<TaskShortcutSavedOutcome>());
        final taskId = (outcome as TaskShortcutSavedOutcome).taskId;

        final task = await db.taskDao.getTaskById(taskId);
        expect(task, isNotNull);
        expect(task!.title, 'Acheter des fleurs');
        expect(task.priority, 'high');
        expect(task.description, 'Bouquet tulipes');
        expect(task.isCompleted, isFalse);
      },
    );

    test('edits an existing recurring event with thisOnly scope without deleting series image', () async {
      final sample = File(p.join(tempDir.path, 'series.jpg'))
        ..writeAsBytesSync(<int>[10, 20, 30]);
      final stored = await mediaStorage.copyImageToStorage(sample.path);

      final repo = container.read(calendarRepositoryProvider);
      final series = CalendarEvent(
        id: 'evt-series-1',
        calendarId: DatabaseDefaults.defaultCalendarId,
        title: 'Standup',
        startAt: DateTime.utc(2026, 12, 14, 9, 0),
        endAt: DateTime.utc(2026, 12, 14, 9, 30),
        timezoneId: 'UTC',
        rrule: 'FREQ=DAILY',
        imagePath: stored,
        updatedAt: clock.now().toUtc(),
      );
      await repo.saveEvent(series);

      final occStart = DateTime.utc(2026, 12, 18, 9, 0);
      final editArgs = EventFormArgs(
        eventId: series.id,
        occurrenceStart: occStart,
      );
      final sub = container.listen(
        eventFormControllerProvider(editArgs),
        (_, _) {},
      );
      addTearDown(sub.close);

      // Wait for async hydration.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final hydrated = container.read(eventFormControllerProvider(editArgs));
      expect(hydrated.isLoading, isFalse);
      expect(hydrated.title, 'Standup');
      expect(hydrated.requiresRecurrenceScopeOnSave, isTrue);

      final notifier = container.read(
        eventFormControllerProvider(editArgs).notifier,
      );
      notifier
        ..setTitle('Standup déplacé')
        ..removeImage();

      final outcome = await notifier.save(
        recurrenceScope: RecurrenceEditScope.thisOnly,
      );
      expect(outcome, isA<EventSavedOutcome>());

      // Parent series now has 2026-12-18 excluded and still owns its image.
      final updatedSeries = await repo.getEventById(series.id);
      expect(updatedSeries!.exdates, contains('2026-12-18'));
      expect(await mediaStorage.exists(stored), isTrue);
    });
  });
}
