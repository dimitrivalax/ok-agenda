// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'calendar_views_test.dart';
import 'event_crud_test.dart';
import 'event_recurrence_test.dart';
import 'my_day_weather_tomorrow_test.dart';
import 'native_sync_hybrid_test.dart';
import 'navigation_shell_test.dart';
import 'note_reminder_in_calendar_test.dart';
import 'notes_rich_editor_test.dart';
import 'notifications_reminders_test.dart';
import 'settings_theme_locale_offline_test.dart';
import 'tasks_calendar_filter_test.dart';
import 'tasks_quick_add_and_swipe_test.dart';
import 'unified_search_test.dart';

/// Aggregated E2E entry point running all 13 critical scenarios (`E2E-01` to `E2E-13`)
/// defined in `docs/specs/10-STRATEGIE-TESTS.md` section 4.3.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Ok-Agenda E2E Suite (E2E-01 to E2E-13)', () {
    registerNavigationShellTests();
    registerCalendarViewsTests();
    registerEventCrudTests();
    registerEventRecurrenceTests();
    registerNativeSyncHybridTests();
    registerMyDayWeatherTomorrowTests();
    registerTasksQuickAddAndSwipeTests();
    registerTasksCalendarFilterTests();
    registerNotesRichEditorTests();
    registerNoteReminderInCalendarTests();
    registerUnifiedSearchTests();
    registerSettingsThemeLocaleOfflineTests();
    registerNotificationsRemindersTests();
  });
}
