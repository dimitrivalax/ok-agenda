// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Ok-Agenda';

  @override
  String get navEvents => 'Events';

  @override
  String get navMyDay => 'My Day';

  @override
  String get navTasks => 'To-Do';

  @override
  String get navNotes => 'Notes';

  @override
  String get calendarViewYear => 'Year';

  @override
  String get calendarViewMonth => 'Month';

  @override
  String get calendarViewWeek => 'Week';

  @override
  String get calendarViewDay => 'Day';

  @override
  String get calendarViewAgenda => 'Events';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionFilter => 'Filter';

  @override
  String get actionMore => 'More options';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionOk => 'OK';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get allDay => 'All day';

  @override
  String get noEvents => 'No events';

  @override
  String get calendarGoToToday => 'Go to today';

  @override
  String get calendarSyncNow => 'Sync now';

  @override
  String get calendarManageCalendars => 'Manage calendars';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get searchTitle => 'Search';

  @override
  String get calendarSelectMonthYear => 'Select month and year';

  @override
  String get calendarPreviousYear => 'Previous year';

  @override
  String get calendarNextYear => 'Next year';

  @override
  String get calendarSyncCompleted => 'Sync completed';

  @override
  String get calendarSyncPermissionDenied => 'Calendar permission denied';

  @override
  String get calendarSyncFailed => 'Sync failed';

  @override
  String get filterShowAllEvents => 'Show all events';

  @override
  String get filterHideIgnoredEvents => 'Hide ignored events';

  @override
  String get filterShowTasks => 'Show tasks';

  @override
  String get filterHideTasks => 'Hide tasks';

  @override
  String get filterShowNotes => 'Show notes';

  @override
  String get filterHideNotes => 'Hide notes';

  @override
  String get filterCalendarsSection => 'Calendars';

  @override
  String get weekNumberSuffix => 'W';

  @override
  String weekNumberSemantic(int weekNumber) {
    return 'Week $weekNumber';
  }

  @override
  String get weekRotationTipMessage =>
      'You can rotate your device for a detailed view of your week.';

  @override
  String agendaEventsAfter(String date) {
    return 'Events after $date';
  }

  @override
  String get monthDrawerHandleSemantic => 'Resize day agenda drawer';

  @override
  String get allDayToggleExpand => 'Expand all-day events';

  @override
  String get allDayToggleCollapse => 'Collapse all-day events';

  @override
  String get recurrenceDaily => 'Every day';

  @override
  String get recurrenceWeekly => 'Every week';

  @override
  String get recurrenceMonthly => 'Every month';

  @override
  String get recurrenceYearly => 'Every year';

  @override
  String recurrenceEveryNDays(int count) {
    return 'Every $count days';
  }

  @override
  String recurrenceEveryNWeeks(int count) {
    return 'Every $count weeks';
  }

  @override
  String recurrenceEveryNMonths(int count) {
    return 'Every $count months';
  }

  @override
  String recurrenceEveryNYears(int count) {
    return 'Every $count years';
  }

  @override
  String get taskMarkCompleted => 'Mark task as completed';

  @override
  String get taskMarkIncomplete => 'Mark task as incomplete';

  @override
  String get noteReminderLabel => 'Note reminder';

  @override
  String get holidayLabel => 'Holiday';

  @override
  String get birthdayLabel => 'Birthday';

  @override
  String get eventIgnoredLabel => 'Ignored';

  @override
  String get eventFormTitleNew => 'Add event';

  @override
  String get eventDetailTitle => 'Event details';

  @override
  String get taskDetailTitle => 'Task details';

  @override
  String get noteEditorTitle => 'Note';

  @override
  String get comingSoonPlaceholder => 'Coming soon';

  @override
  String moreItemsCount(int count) {
    return '+$count';
  }
}
