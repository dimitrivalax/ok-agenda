// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ok_agenda/core/testing/deterministic_test_gateways.dart';
import 'package:ok_agenda/features/calendar/domain/native_calendar_gateway.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-05: Hybrid sync with [FakeNativeCalendarGateway]: native event displayed,
/// local metadata (`event_extension`: priority + emoji) attached, re-synced and preserved.
void registerNativeSyncHybridTests() {
  testWidgets(
    'E2E-05: syncs native event, attaches local priority and emoji, and preserves them across re-sync',
    (tester) async {
      final nativeGateway = FakeNativeCalendarGateway(
        permissionGranted: true,
        calendars: const <NativeCalendarInfo>[
          NativeCalendarInfo(
            nativeCalendarId: 'gcal-work',
            name: 'Agenda Pro',
            colorHex: 0xFF0A59F7,
            accountName: 'team@ok-agenda.org',
            isPrimary: true,
          ),
        ],
        events: <NativeCalendarEventData>[
          NativeCalendarEventData(
            nativeEventId: 'native-sync-1',
            nativeCalendarId: 'gcal-work',
            title: 'Comité Architecture',
            location: 'Visio Jitsi',
            startAt: DateTime.utc(2026, 12, 18, 10, 0),
            endAt: DateTime.utc(2026, 12, 18, 11, 0),
            timezoneId: 'Europe/Paris',
          ),
        ],
      );

      final env = TestAppEnvironment(nativeCalendarGateway: nativeGateway);
      await launchOkAgenda(tester, environment: env);

      // Trigger hybrid native sync from Calendar overflow menu.
      await tapKey(tester, 'calendar_more_button');
      await tapKey(tester, 'calendar_more_sync');
      await clearSnackBars(tester);

      // Native event appears on today's Month view list.
      expect(find.textContaining('Comité Architecture'), findsWidgets);

      // Open native event detail and edit to add local emoji + High priority.
      await tester.tap(find.textContaining('Comité Architecture').first);
      await tester.pumpAndSettle();
      await tapKey(tester, 'event_detail_edit_button');

      // Attach local emoji.
      await tapKey(tester, 'event_emoji_button');
      await tapKey(tester, 'emoji_option_1');

      // Attach local High priority.
      final formScrollable = find
          .descendant(
            of: byKey('event_form_scroll'),
            matching: find.byType(Scrollable),
          )
          .first;
      await scrollAndTapKey(
        tester,
        'event_priority_high',
        scrollable: formScrollable,
      );

      // Save changes.
      await tapKey(tester, 'event_save_button');
      await clearSnackBars(tester);
      expect(find.text('Haute'), findsOneWidget);

      // Return to Calendar and trigger a second native sync.
      await navigateBack(tester);
      await tapKey(tester, 'calendar_more_button');
      await tapKey(tester, 'calendar_more_sync');
      await clearSnackBars(tester);

      // Re-open native event and verify local metadata (High priority & emoji) survived re-sync.
      await tester.tap(find.textContaining('Comité Architecture').first);
      await tester.pumpAndSettle();
      expect(find.text('Haute'), findsOneWidget);
      expect(find.text('Visio Jitsi'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerNativeSyncHybridTests();
}
