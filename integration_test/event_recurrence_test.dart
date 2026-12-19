// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/e2e_test_harness.dart';

/// E2E-04: Recurring annual birthday (`Happy birthday!`), verified in year N and N+1
/// in Agenda view, then single-occurrence deletion (`exdate`).
void registerEventRecurrenceTests() {
  testWidgets(
    'E2E-04: creates yearly birthday, verifies year N and N+1 occurrences, and deletes one occurrence',
    (tester) async {
      await launchOkAgenda(tester);

      // Create an annual birthday on 2026-12-18 via EventFormSheet.
      await tapKey(tester, 'fab_add');
      await tapKey(tester, 'event_type_birthday');

      const birthdayTitle = 'Happy birthday!';
      await enterTextByKey(tester, 'event_title_input', birthdayTitle);
      // Save birthday and clear confirmation snackbar.
      await tapKey(tester, 'event_save_button');
      await clearSnackBars(tester);

      // Switch to Agenda view (window covers 24 months ahead: Dec 2026 & Dec 2027).
      await tapKey(tester, 'calendar_view_agenda');
      final agendaScrollable = find
          .descendant(
            of: byKey('calendar_agenda_list'),
            matching: find.byType(Scrollable),
          )
          .first;

      // Verify year N (2026-12-18) occurrence is visible.
      await scrollUntilVisibleSafe(
        tester,
        find.textContaining(birthdayTitle),
        scrollable: agendaScrollable,
      );
      expect(find.textContaining(birthdayTitle), findsWidgets);

      // Scroll further down to verify year N+1 (18 DÉCEMBRE 2027) occurrence exists.
      await scrollUntilVisibleSafe(
        tester,
        find.textContaining('18 DÉCEMBRE 2027'),
        scrollable: agendaScrollable,
        delta: 320,
        maxScrolls: 60,
      );
      expect(find.textContaining(birthdayTitle), findsWidgets);

      // Scroll back to top and tap the 2026 occurrence to delete only this occurrence (exdate).
      for (var i = 0; i < 6; i++) {
        await tester.drag(byKey('calendar_agenda_list'), const Offset(0, 1200));
        await tester.pumpAndSettle();
      }

      await scrollUntilVisibleSafe(
        tester,
        find.textContaining(birthdayTitle),
        scrollable: agendaScrollable,
      );
      await tester.tap(find.textContaining(birthdayTitle).first);
      await tester.pumpAndSettle();

      // Delete only this occurrence.
      await tapKey(tester, 'event_detail_delete_button');
      await tapKey(tester, 'delete_scope_this_only');
      await clearSnackBars(tester);

      // Check in Month view on 2026-12-18 that the 2026 occurrence is gone.
      await tapKey(tester, 'calendar_view_month');
      await tapKey(tester, 'month_day_2026_12_18');
      expect(find.textContaining(birthdayTitle), findsNothing);

      // Back in Agenda view, verify 2027 occurrence is still preserved!
      await tapKey(tester, 'calendar_view_agenda');
      await scrollUntilVisibleSafe(
        tester,
        find.textContaining(birthdayTitle),
        scrollable: find.descendant(
          of: byKey('calendar_agenda_list'),
          matching: find.byType(Scrollable),
        ),
        delta: 320,
        maxScrolls: 60,
      );
      expect(find.textContaining(birthdayTitle), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  registerEventRecurrenceTests();
}
