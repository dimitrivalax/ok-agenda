// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/notifications/notification_models.dart';
import 'package:ok_agenda/core/permissions/permission_models.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-13: End-to-end local notification pipeline covering:
/// 1. Just-in-time notification permission rationale + OS request on first reminder.
/// 2. Event reminder scheduling (`ok_agenda_events`).
/// 3. Task reminder scheduling (`ok_agenda_tasks`) and cancellation on completion.
/// 4. Note reminder scheduling (`ok_agenda_notes`).
/// 5. Notification tap routing opening the target screen via GoRouter.
void registerNotificationsRemindersTests() {
  testWidgets(
    'E2E-13: requests permission just-in-time, schedules event/task/note reminders, cancels on completion, and routes on tap',
    (tester) async {
      // Start with notification permission not yet granted to verify the
      // just-in-time rationale dialog and OS permission request flow.
      final permissionGateway = FakePermissionGateway(
        statuses: <AppPermissionType, AppPermissionStatus>{
          AppPermissionType.notifications: AppPermissionStatus.denied,
        },
      );
      final env = TestAppEnvironment(permissionGateway: permissionGateway);
      await launchOkAgenda(tester, environment: env);

      // 1. Create a local event with its default 10-minute reminder.
      await tapKey(tester, 'fab_add');
      const eventTitle = 'Réunion Rappel E2E';
      await enterTextByKey(tester, 'event_title_input', eventTitle);

      // Save -> triggers just-in-time notification rationale dialog.
      await tapKey(tester, 'event_save_button');
      expect(
        byKey('permission_rationale_dialog_notifications'),
        findsOneWidget,
      );

      // Grant permission when user confirms the rationale dialog.
      permissionGateway.statuses[AppPermissionType.notifications] =
          AppPermissionStatus.granted;
      await tapKey(tester, 'permission_rationale_continue');
      await clearSnackBars(tester);

      expect(
        permissionGateway.requestedPermissions,
        contains(AppPermissionType.notifications),
      );

      // Verify event notification was scheduled on `ok_agenda_events`.
      final eventNotifs = env.notificationService.scheduled.values
          .where((n) => n.channel == NotificationChannelType.events)
          .toList();
      expect(eventNotifs, isNotEmpty);
      final scheduledEventNotif = eventNotifs.firstWhere(
        (n) => n.title.contains(eventTitle),
      );
      expect(scheduledEventNotif.payload.type, NotificationTargetType.event);

      // 2. Create a task and attach a reminder in TaskDetailScreen.
      await tapKey(tester, 'nav_tab_tasks');
      await tapKey(tester, 'fab_add');
      const taskTitle = 'Envoyer facture E2E';
      await enterTextByKey(tester, 'task_quick_add_input', taskTitle);
      await tapKey(tester, 'task_quick_add_submit');
      await clearSnackBars(tester);

      // Open task detail screen.
      await tester.tap(find.text(taskTitle).first);
      await tester.pumpAndSettle();
      expect(byKey('task_detail_title_input'), findsOneWidget);

      // Open reminder time picker (defaults to 09:00 on today, after clock 08:30)
      // and confirm with OK.
      final detailScrollable = find
          .descendant(
            of: byKey('task_detail_scroll'),
            matching: find.byType(Scrollable),
          )
          .first;
      await scrollAndTapKey(
        tester,
        'task_detail_reminder_tile',
        scrollable: detailScrollable,
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Verify task notification was scheduled on `ok_agenda_tasks`.
      final taskNotifs = env.notificationService.scheduled.values
          .where((n) => n.channel == NotificationChannelType.tasks)
          .toList();
      expect(taskNotifs, hasLength(1));
      expect(taskNotifs.first.title, taskTitle);
      expect(taskNotifs.first.payload.type, NotificationTargetType.task);

      // Complete the task -> its pending notification must be canceled.
      await tapKey(tester, 'task_detail_checkbox');
      await clearSnackBars(tester);
      final remainingTaskNotifs = env.notificationService.scheduled.values
          .where((n) => n.channel == NotificationChannelType.tasks)
          .toList();
      expect(remainingTaskNotifs, isEmpty);

      await navigateBack(tester);

      // 3. Create a note with a reminder -> scheduled on `ok_agenda_notes`.
      await tapKey(tester, 'nav_tab_notes');
      await tapKey(tester, 'fab_add');
      const noteTitle = 'Note Rappel E2E';
      await enterTextByKey(tester, 'note_title_input', noteTitle);
      await tapKey(tester, 'note_reminder_button');
      await tapKey(tester, 'note_reminder_save_button');
      await clearSnackBars(tester);

      final noteNotifs = env.notificationService.scheduled.values
          .where((n) => n.channel == NotificationChannelType.notes)
          .toList();
      expect(noteNotifs, hasLength(1));
      expect(noteNotifs.first.title, noteTitle);
      expect(noteNotifs.first.payload.type, NotificationTargetType.note);

      await navigateBack(tester);

      // 4. Simulate tapping the scheduled event notification -> opens EventDetailScreen.
      env.notificationService.simulateTap(scheduledEventNotif.payload);
      await tester.pumpAndSettle();
      expect(find.textContaining(eventTitle), findsWidgets);
      expect(byKey('event_detail_edit_button'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerNotificationsRemindersTests();
}
