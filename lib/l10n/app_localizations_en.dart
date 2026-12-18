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

  @override
  String get eventFormTitleEdit => 'Edit event';

  @override
  String get eventFormTitleTask => 'New task';

  @override
  String get actionSave => 'Save';

  @override
  String get actionClose => 'Close';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDuplicate => 'Duplicate';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionIgnore => 'Ignore';

  @override
  String get actionUnignore => 'Unignore';

  @override
  String get actionDone => 'Done';

  @override
  String get actionCopy => 'Copy';

  @override
  String get eventTypeDefault => 'Default';

  @override
  String get eventTypeBirthday => 'Birthdays';

  @override
  String get eventTypeImportant => 'Important days';

  @override
  String get eventTypeTask => 'To-Do';

  @override
  String get eventTitleHint => 'Title';

  @override
  String get eventTitleRequired => 'Please enter a title';

  @override
  String get eventSelectEmoji => 'Choose an emoji';

  @override
  String get eventClearEmoji => 'No emoji';

  @override
  String get eventStartLabel => 'Start';

  @override
  String get eventEndLabel => 'End';

  @override
  String get eventDueDateLabel => 'Due date';

  @override
  String get eventRecurrenceLabel => 'Repeat';

  @override
  String get recurrenceNever => 'Never';

  @override
  String get recurrenceCustom => 'Custom…';

  @override
  String get recurrenceCustomTitle => 'Custom repeat';

  @override
  String get recurrenceEvery => 'Every';

  @override
  String recurrenceUnitDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weeks',
      one: 'week',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'months',
      one: 'month',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'years',
      one: 'year',
    );
    return '$_temp0';
  }

  @override
  String get recurrenceOnWeekdays => 'On days';

  @override
  String get recurrenceEndsLabel => 'Ends';

  @override
  String get recurrenceEndsNever => 'Never';

  @override
  String get recurrenceEndsOnDate => 'On a date';

  @override
  String get recurrenceEndsAfterCount => 'After a number of occurrences';

  @override
  String recurrenceOccurrencesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count occurrences',
      one: '1 occurrence',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUntilDate(String date) {
    return 'until $date';
  }

  @override
  String get eventTimezoneLabel => 'Time zone';

  @override
  String get eventTimezoneSearchHint => 'Search time zone…';

  @override
  String get eventRemindersLabel => 'Reminders';

  @override
  String get eventAddReminder => 'Add reminder';

  @override
  String get eventRemoveReminder => 'Remove reminder';

  @override
  String get eventNoReminders => 'No reminders';

  @override
  String get reminderAtTime => 'At time of event';

  @override
  String reminderMinutesBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

  @override
  String reminderHoursBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours before',
      one: '1 hour before',
    );
    return '$_temp0';
  }

  @override
  String reminderDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get reminderCustom => 'Custom…';

  @override
  String get reminderCustomTitle => 'Custom reminder';

  @override
  String get reminderUnitMinutes => 'Minutes';

  @override
  String get reminderUnitHours => 'Hours';

  @override
  String get reminderUnitDays => 'Days';

  @override
  String get eventLocationHint => 'Location';

  @override
  String get eventLocationCopied => 'Location copied to clipboard';

  @override
  String get eventCalendarLabel => 'Account / Calendar';

  @override
  String get eventCalendarReadOnly => 'Read-only';

  @override
  String get eventPriorityLabel => 'Priority';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get eventAttendeesLabel => 'Attendees';

  @override
  String get eventAddAttendee => 'Add attendee';

  @override
  String get eventAttendeeEmailHint => 'Email address or search contacts…';

  @override
  String get eventAttendeeInvalidEmail => 'Invalid email address';

  @override
  String eventAttendeeAddEmail(String email) {
    return 'Add \"$email\"';
  }

  @override
  String get eventContactsPermissionPrompt =>
      'Allow contacts access to search attendees';

  @override
  String get eventContactsPermissionButton => 'Allow contacts';

  @override
  String get eventDescriptionHint => 'Describe this event or plan';

  @override
  String get eventAddImage => 'Add image';

  @override
  String get eventChangeImage => 'Replace image';

  @override
  String get eventRemoveImage => 'Remove image';

  @override
  String get mediaSourceGallery => 'Photo library';

  @override
  String get mediaSourceCamera => 'Camera';

  @override
  String get eventImageLoadError => 'Image not found';

  @override
  String get eventSavedMessage => 'Event saved';

  @override
  String get eventTaskSavedMessage => 'Task created';

  @override
  String get eventDuplicatedMessage => 'Event duplicated';

  @override
  String get eventDeletedMessage => 'Event deleted';

  @override
  String get eventNotFound => 'Event not found';

  @override
  String get eventLinkedNotesTitle => 'Linked notes';

  @override
  String get eventAddLinkedNote => 'Add linked note';

  @override
  String get eventNoLinkedNotes => 'No notes linked to this event';

  @override
  String get eventDeleteConfirmTitle => 'Delete event?';

  @override
  String get eventDeleteConfirmMessage => 'This action cannot be undone.';

  @override
  String get recurrenceDeleteDialogTitle => 'Delete recurring event';

  @override
  String get recurrenceEditDialogTitle => 'Edit recurring event';

  @override
  String get recurrenceScopeThisOnly => 'This occurrence only';

  @override
  String get recurrenceScopeThisAndFollowing => 'This event and following';

  @override
  String get recurrenceScopeAll => 'All events';

  @override
  String get eventAttachmentZoomSemantic => 'Zoom attached image';

  @override
  String get actionUndo => 'Undo';

  @override
  String get tasksSmartAll => 'All';

  @override
  String get tasksSmartToday => 'Today';

  @override
  String get tasksSmartScheduled => 'Scheduled';

  @override
  String get tasksSmartCompleted => 'Completed';

  @override
  String get tasksDrawerTitle => 'Lists';

  @override
  String get tasksDrawerOpenSemantic => 'Open lists';

  @override
  String get tasksSortSemantic => 'Display and sort';

  @override
  String get tasksCustomListsSection => 'My lists';

  @override
  String get tasksNewList => 'New list';

  @override
  String get tasksEditList => 'Edit list';

  @override
  String get tasksListNameHint => 'List name';

  @override
  String get tasksListColorLabel => 'Color';

  @override
  String get tasksListIconLabel => 'Icon';

  @override
  String get tasksListDeleteTitle => 'Delete list?';

  @override
  String get tasksListDeleteKeepTasks =>
      'Delete list and keep tasks (Uncategorized)';

  @override
  String get tasksListDeleteWithTasks => 'Delete list and all its tasks';

  @override
  String get tasksUncategorized => 'Uncategorized';

  @override
  String get tasksSectionOverdue => 'Overdue';

  @override
  String get tasksSectionToday => 'Today';

  @override
  String get tasksSectionTomorrow => 'Tomorrow';

  @override
  String get tasksSectionUpcoming => 'Upcoming';

  @override
  String get tasksSectionNoDate => 'No date';

  @override
  String get tasksSectionCompleted => 'Completed';

  @override
  String tasksSectionHeaderWithCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get tasksGroupByTitle => 'Group by';

  @override
  String get tasksGroupByDate => 'By date';

  @override
  String get tasksGroupByList => 'By list';

  @override
  String get tasksGroupByPriority => 'By priority';

  @override
  String get tasksGroupByNone => 'None';

  @override
  String get tasksSortByTitle => 'Sort by';

  @override
  String get tasksSortByDueDate => 'Due date';

  @override
  String get tasksSortByPriority => 'Priority';

  @override
  String get tasksSortByCreatedAt => 'Creation date';

  @override
  String get tasksSortByAlphabetical => 'Alphabetical';

  @override
  String get tasksSortByManual => 'Manual order';

  @override
  String get tasksFilterShowCompleted => 'Show completed tasks';

  @override
  String get tasksFilterPriorityTitle => 'Filter by priority';

  @override
  String get tasksFilterAllPriorities => 'All';

  @override
  String get tasksFilterDueTitle => 'Due date';

  @override
  String get tasksFilterDueAll => 'All';

  @override
  String get tasksFilterDueWithDate => 'With due date';

  @override
  String get tasksFilterDueWithoutDate => 'Without due date';

  @override
  String get tasksEmptyTitle => 'No tasks';

  @override
  String get tasksEmptySubtitle => 'Tap + to add a task or plan.';

  @override
  String get tasksSwipePostpone => 'Postpone';

  @override
  String get tasksSwipeList => 'List';

  @override
  String get tasksPostponeTitle => 'Postpone task';

  @override
  String get tasksPostponeTomorrow => 'Tomorrow';

  @override
  String get tasksPostponeNextWeek => 'Next week';

  @override
  String get tasksPostponeThisWeekend => 'This weekend';

  @override
  String get tasksPostponePickDate => 'Pick a date…';

  @override
  String get tasksMoveToListTitle => 'Move to list';

  @override
  String get taskCompletedSnackbar => 'Task completed';

  @override
  String get taskRecurringCompletedSnackbar =>
      'Task completed · next occurrence created';

  @override
  String get taskDeletedSnackbar => 'Task deleted';

  @override
  String get taskQuickAddTitleHint => 'To-Do';

  @override
  String get taskQuickAddDescHint => 'Describe this task or plan';

  @override
  String get taskQuickAddSetTime => 'Set time';

  @override
  String get taskQuickAddMore => 'More options';

  @override
  String get taskQuickAddDueTitle => 'Due date & time';

  @override
  String get taskTimeLabel => 'Time';

  @override
  String get taskAddTime => 'Add time';

  @override
  String get taskClearDate => 'Clear date';

  @override
  String get taskReminderLabel => 'Reminder';

  @override
  String get taskNoReminder => 'No reminder';

  @override
  String get taskSetReminder => 'Set reminder';

  @override
  String get taskClearReminder => 'Clear reminder';

  @override
  String get taskSubtasksTitle => 'Subtasks';

  @override
  String get taskAddSubtaskHint => 'Add a subtask';

  @override
  String taskSubtasksProgress(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String get taskListLabel => 'List';

  @override
  String get taskConvertToEvent => 'Convert to event';

  @override
  String get taskConvertedToEventMessage => 'Task converted to event';

  @override
  String get taskDuplicatedMessage => 'Task duplicated';

  @override
  String get taskNotFound => 'Task not found';

  @override
  String get recurrenceWeekdays => 'Weekdays';

  @override
  String get taskReorderSubtaskSemantic => 'Reorder subtask';

  @override
  String get taskClearTime => 'Clear time';

  @override
  String get taskEditSubtaskTitle => 'Edit subtask';

  @override
  String get notesSmartAll => 'All notes';

  @override
  String get notesSmartPinned => 'Pinned';

  @override
  String get notesSmartWithReminder => 'With reminder';

  @override
  String get notesSmartLinkedCalendar => 'Linked to calendar';

  @override
  String get notesSectionOthers => 'Other notes';

  @override
  String get notesDrawerTitle => 'Notes';

  @override
  String get notesDrawerOpenSemantic => 'Open folders and tags';

  @override
  String get notesLayoutToList => 'List view';

  @override
  String get notesLayoutToGrid => 'Grid view';

  @override
  String get notesFoldersSection => 'Folders';

  @override
  String get notesTagsSection => 'Tags';

  @override
  String get notesNewFolder => 'New folder';

  @override
  String get notesEditFolder => 'Edit folder';

  @override
  String get notesFolderNameHint => 'Folder name';

  @override
  String get notesNoFolder => 'No folder';

  @override
  String get notesNewTag => 'New tag';

  @override
  String get notesEditTag => 'Edit tag';

  @override
  String get notesTagNameHint => 'Tag name';

  @override
  String get notesManageTags => 'Manage tags';

  @override
  String get notesSortByUpdated => 'Last modified';

  @override
  String get notesSortByCreated => 'Creation date';

  @override
  String get notesSortByReminder => 'Reminder date';

  @override
  String get notesSortByTitle => 'Title';

  @override
  String get notesEmptyTitle => 'No notes';

  @override
  String get notesEmptySubtitle => 'Tap + to write a note or checklist.';

  @override
  String get notesUntitled => 'Untitled note';

  @override
  String get notePinAction => 'Pin';

  @override
  String get noteUnpinAction => 'Unpin';

  @override
  String get noteChangeFolder => 'Change folder';

  @override
  String get noteColorAction => 'Note color';

  @override
  String get noteColorDefault => 'Default';

  @override
  String get noteConvertToTask => 'Convert to task (To-Do)';

  @override
  String get noteConvertedToTaskMessage => 'Note converted to task';

  @override
  String get noteExportAction => 'Share / Export';

  @override
  String get noteExportTitle => 'Export note';

  @override
  String get noteExportMarkdown => 'Copy as Markdown';

  @override
  String get noteExportPlainText => 'Copy as plain text';

  @override
  String get noteCopiedMessage => 'Copied to clipboard';

  @override
  String get noteDeletedSnackbar => 'Note deleted';

  @override
  String get noteDuplicatedMessage => 'Note duplicated';

  @override
  String get noteTitleHint => 'Title';

  @override
  String get noteBodyHint => 'Write a note…';

  @override
  String get noteHeadingHint => 'Section heading';

  @override
  String get noteListItemHint => 'List item';

  @override
  String get noteChecklistItemHint => 'Checklist item';

  @override
  String get noteAddChecklistItem => 'Add item';

  @override
  String get noteToolbarBold => 'Bold';

  @override
  String get noteToolbarItalic => 'Italic';

  @override
  String get noteToolbarUnderline => 'Underline';

  @override
  String get noteToolbarHeading1 => 'Heading 1';

  @override
  String get noteToolbarHeading2 => 'Heading 2';

  @override
  String get noteToolbarChecklist => 'Checklist';

  @override
  String get noteToolbarBulletList => 'Bullet list';

  @override
  String get noteToolbarNumberedList => 'Numbered list';

  @override
  String get noteToolbarAddImage => 'Add image';

  @override
  String get noteReminderAction => 'Note reminder';

  @override
  String get noteLinkedCalendarBadge => 'Linked to calendar';

  @override
  String get noteNotFound => 'Note not found';

  @override
  String get noteClearFilters => 'Clear filters';

  @override
  String get noteReminderSheetTitle => 'Note reminder';

  @override
  String get noteReminderInOneHour => 'In 1 hour';

  @override
  String get noteReminderTonight => 'Tonight (18:00)';

  @override
  String get noteReminderTomorrowMorning => 'Tomorrow morning (09:00)';

  @override
  String get noteReminderNextWeek => 'Next week';

  @override
  String get noteReminderCustomDateTime => 'Custom date & time';

  @override
  String get noteReminderDateLabel => 'Date';

  @override
  String get noteReminderTimeLabel => 'Time';

  @override
  String get noteShowInCalendarLabel => 'Show in calendar';

  @override
  String get noteShowInCalendarSubtitle => 'Visible in Calendar and My Day';

  @override
  String get noteShownInCalendarShort => 'Shown in calendar';

  @override
  String get noteReminderSavedMessage => 'Reminder saved';

  @override
  String get noteReminderDeletedMessage => 'Reminder removed';

  @override
  String get noteLinkCalendarAction => 'Link to an event or date';

  @override
  String get noteLinkCalendarTitle => 'Calendar link';

  @override
  String get noteLinkToEventTab => 'Event';

  @override
  String get noteLinkToDateTab => 'Date';

  @override
  String get noteLinkSearchEventHint => 'Search an event…';

  @override
  String get noteLinkNoEvents => 'No events available';

  @override
  String get noteLinkPickDate => 'Choose a date';

  @override
  String get noteLinkRemove => 'Remove link';

  @override
  String get noteLinkSavedMessage => 'Calendar link saved';

  @override
  String get noteLinkRemovedMessage => 'Calendar link removed';

  @override
  String get myDayGoCalendarSemantic => 'Open calendar';

  @override
  String get myDayRefreshWeather => 'Refresh weather';

  @override
  String get myDaySyncAction => 'Sync';

  @override
  String get myDayGreetingMorning => 'Good morning, have a great day!';

  @override
  String get myDayGreetingAfternoon => 'Good afternoon!';

  @override
  String get myDayGreetingEvening => 'Good evening!';

  @override
  String get myDayGreetingNight => 'Good night!';

  @override
  String get myDayTomorrowSubtitle => 'Preview of your day tomorrow';

  @override
  String get weatherTapToSetup => 'Tap for weather';

  @override
  String get weatherOfflineUnavailable => 'Weather unavailable offline';

  @override
  String get weatherPermissionDeniedShort => 'Location denied · Choose a city';

  @override
  String weatherUpdatedAt(String time) {
    return 'Updated at $time';
  }

  @override
  String get weatherMyLocation => 'My location';

  @override
  String get weatherDetailTitle => 'Today\'s weather';

  @override
  String get weatherDetailTomorrowTitle => 'Tomorrow\'s forecast';

  @override
  String weatherFeelsLike(String temp) {
    return 'Feels like $temp';
  }

  @override
  String get weatherMinMaxLabel => 'Low / High';

  @override
  String get weatherChangeCity => 'Change city';

  @override
  String get weatherUseGps => 'Use GPS location';

  @override
  String get weatherSettingsLink => 'Weather settings';

  @override
  String get weatherCitySearchTitle => 'Choose a city';

  @override
  String get weatherCitySearchHint => 'Search a city (e.g. Paris, London)…';

  @override
  String get weatherCityNoResults => 'No cities found';

  @override
  String get weatherCitySearchError => 'Search unavailable offline';

  @override
  String get weatherRefreshedMessage => 'Weather refreshed';

  @override
  String get weatherTomorrowForecastLabel => 'Tomorrow';

  @override
  String get weatherUnitLabel => 'Temperature unit';

  @override
  String get myDayOverduePostponeAll => 'Postpone all to today';

  @override
  String myDayOverduePostponedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks postponed to today',
      one: '1 task postponed to today',
    );
    return '$_temp0';
  }

  @override
  String get myDaySectionSchedule => 'Today\'s schedule';

  @override
  String get myDaySectionTomorrowSchedule => 'Tomorrow\'s schedule';

  @override
  String get myDayEmptyTitle => 'What is your plan for today?';

  @override
  String get myDayEmptySubtitle => 'Tap \"+\" to add your events.';

  @override
  String get myDayTomorrowEmptyTitle => 'Nothing planned for tomorrow';

  @override
  String get myDayTomorrowEmptySubtitle =>
      'Enjoy a free day or tap \"+\" to schedule something.';

  @override
  String get myDaySwipeUpTomorrowHint => 'Swipe up to see tomorrow\'s events';

  @override
  String get myDaySwipeDownTodayHint => 'Swipe down to return to today';

  @override
  String get weatherWmoClearSky => 'Clear sky';

  @override
  String get weatherWmoMainlyClear => 'Mainly clear';

  @override
  String get weatherWmoPartlyCloudy => 'Partly cloudy';

  @override
  String get weatherWmoOvercast => 'Overcast';

  @override
  String get weatherWmoFog => 'Fog';

  @override
  String get weatherWmoDepositingRimeFog => 'Rime fog';

  @override
  String get weatherWmoDrizzleLight => 'Light drizzle';

  @override
  String get weatherWmoDrizzleModerate => 'Moderate drizzle';

  @override
  String get weatherWmoDrizzleDense => 'Dense drizzle';

  @override
  String get weatherWmoFreezingDrizzleLight => 'Light freezing drizzle';

  @override
  String get weatherWmoFreezingDrizzleDense => 'Dense freezing drizzle';

  @override
  String get weatherWmoRainSlight => 'Light rain';

  @override
  String get weatherWmoRainModerate => 'Moderate rain';

  @override
  String get weatherWmoRainHeavy => 'Heavy rain';

  @override
  String get weatherWmoFreezingRainLight => 'Light freezing rain';

  @override
  String get weatherWmoFreezingRainHeavy => 'Heavy freezing rain';

  @override
  String get weatherWmoSnowSlight => 'Light snow';

  @override
  String get weatherWmoSnowModerate => 'Moderate snow';

  @override
  String get weatherWmoSnowHeavy => 'Heavy snow';

  @override
  String get weatherWmoSnowGrains => 'Snow grains';

  @override
  String get weatherWmoRainShowersSlight => 'Light showers';

  @override
  String get weatherWmoRainShowersModerate => 'Moderate showers';

  @override
  String get weatherWmoRainShowersViolent => 'Violent showers';

  @override
  String get weatherWmoSnowShowersSlight => 'Light snow showers';

  @override
  String get weatherWmoSnowShowersHeavy => 'Heavy snow showers';

  @override
  String get weatherWmoThunderstorm => 'Thunderstorm';

  @override
  String get weatherWmoThunderstormHailSlight =>
      'Thunderstorm with slight hail';

  @override
  String get weatherWmoThunderstormHailHeavy => 'Thunderstorm with heavy hail';

  @override
  String get weatherWmoUnknown => 'Variable conditions';

  @override
  String get permissionContinue => 'Continue';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get permissionCalendarTitle => 'Calendar access';

  @override
  String get permissionCalendarRationale =>
      'Ok-Agenda can synchronize your Google, iCloud, or Exchange calendars with this device.';

  @override
  String get permissionCalendarDeniedFallback =>
      'The app works 100% with your local calendars (Mon agenda). You can enable sync later in system settings.';

  @override
  String get permissionNotificationsTitle => 'Notifications & reminders';

  @override
  String get permissionNotificationsRationale =>
      'Allow notifications to receive your event, task, and note reminders on time.';

  @override
  String get permissionNotificationsDeniedFallback =>
      'Your reminders remain visible in Calendar and My Day. Enable system notifications to receive alerts.';

  @override
  String get permissionLocationTitle => 'Location for weather';

  @override
  String get permissionLocationRationale =>
      'Your approximate location is used to display local weather in My Day.';

  @override
  String get permissionLocationDeniedFallback =>
      'You can choose a city manually to display the weather.';

  @override
  String get permissionContactsTitle => 'Contact data';

  @override
  String get permissionContactsRationale =>
      'Allow contacts access to show birthdays in the calendar and suggest attendees.';

  @override
  String get permissionContactsDeniedFallback =>
      'Contact data remains disabled. You can still enter an email address manually for attendees.';

  @override
  String get permissionPhotosTitle => 'Photos & camera';

  @override
  String get permissionPhotosRationale =>
      'Allow photos or camera access to attach a local image to your events and notes.';

  @override
  String get permissionPhotosDeniedFallback =>
      'Open system settings to allow access. Your note or event remains editable without an image.';

  @override
  String get searchHint => 'Search';

  @override
  String get searchClear => 'Clear search';

  @override
  String get searchBack => 'Back';

  @override
  String get searchTabEvents => 'Events';

  @override
  String get searchTabTasks => 'To-do';

  @override
  String get searchTabNotes => 'Notes';

  @override
  String searchTabWithCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get searchRecentTitle => 'RECENT SEARCHES';

  @override
  String get searchClearRecent => 'Clear all';

  @override
  String get searchRemoveRecent => 'Remove recent search';

  @override
  String get searchUpcomingTitle => 'UPCOMING';

  @override
  String get searchRecentNotesTitle => 'RECENT NOTES';

  @override
  String searchNoResults(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get searchEmptyUpcoming =>
      'Type a keyword to search your events, tasks, and notes.';

  @override
  String searchSubtaskMatch(String title) {
    return 'Subtask: $title';
  }

  @override
  String get settingsSectionCalendarsHolidays => 'CALENDARS & HOLIDAYS';

  @override
  String get settingsSectionCalendarDisplay => 'CALENDAR DISPLAY SETTINGS';

  @override
  String get settingsSectionTimezone => 'TIME ZONE';

  @override
  String get settingsSectionReminders => 'REMINDER SETTINGS';

  @override
  String get settingsSectionContactsWeather => 'CONTACTS & WEATHER';

  @override
  String get settingsSectionAppearanceLanguage => 'APPEARANCE & LANGUAGE';

  @override
  String get settingsSectionAbout => 'ABOUT & OPEN SOURCE LICENSE';

  @override
  String get settingsAccountsCalendars => 'Accounts & calendars';

  @override
  String settingsCalendarsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count calendars',
      one: '1 calendar',
    );
    return '$_temp0';
  }

  @override
  String get settingsHolidaysTitle => 'National/regional holidays';

  @override
  String get settingsHolidaysDisabled => 'Disabled';

  @override
  String get settingsHolidaysFrance => 'France';

  @override
  String get settingsHolidaysFranceAlsace => 'France (Alsace-Moselle)';

  @override
  String get settingsNativeCalendarsSection => 'SYNCED NATIVE CALENDARS';

  @override
  String get settingsLocalCalendarsSection => 'LOCAL CALENDARS';

  @override
  String get settingsNoNativeCalendars =>
      'No synced native calendars. Your local calendars work 100% offline.';

  @override
  String get settingsCalendarDefaultBadge => 'Default';

  @override
  String get settingsCalendarNativeSynced => 'Synced';

  @override
  String get settingsAddLocalCalendar => 'Add local calendar';

  @override
  String get settingsEditLocalCalendar => 'Edit local calendar';

  @override
  String get settingsCalendarNameHint => 'Calendar name';

  @override
  String get settingsCalendarSetDefault => 'Set as default';

  @override
  String settingsCalendarDeleteConfirm(String name) {
    return 'Delete local calendar \"$name\"? Its events will also be deleted.';
  }

  @override
  String get settingsAuthorizeCalendarAccess => 'Allow calendar access';

  @override
  String get settingsHolidaysEnableSwitch => 'Show public holidays';

  @override
  String get settingsHolidaysCountryTitle => 'Country';

  @override
  String get settingsHolidaysAlsaceTitle => 'Alsace-Moselle option';

  @override
  String get settingsHolidaysAlsaceSubtitle =>
      'Adds Good Friday and St. Stephen\'s Day (December 26).';

  @override
  String settingsHolidaysPreviewSection(int year) {
    return 'HOLIDAYS $year';
  }

  @override
  String get settingsShowWeekNumbers => 'Show week numbers';

  @override
  String get settingsShowWeekNumbersSubtitle =>
      'Displays the ISO week number column in Month view.';

  @override
  String get settingsShowImportantDates => 'Show important dates in month view';

  @override
  String get settingsFirstDayOfWeek => 'First day of the week';

  @override
  String get settingsCustomWeekend => 'Customize weekend';

  @override
  String get settingsWeekendNone => 'No days selected';

  @override
  String get settingsWeekendHelper =>
      'Select 0 to 3 days tinted as weekend in the calendar.';

  @override
  String get settingsWeekendMaxReached => 'Maximum 3 days';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get settingsLockTimezone => 'Lock time zone';

  @override
  String get settingsLockTimezoneSubtitle =>
      'Always display event times and dates in the selected time zone.';

  @override
  String get settingsLockedTimezoneLabel => 'Selected time zone';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsNotificationsBlockedBanner =>
      'Notifications are blocked by the system. Your reminders remain visible in the app.';

  @override
  String get settingsDefaultReminder => 'Default reminder';

  @override
  String get settingsReminderNone => 'None';

  @override
  String get settingsAllDayReminder => 'All-day event reminder time';

  @override
  String get settingsAllDaySameDay => 'Same day';

  @override
  String get settingsAllDayOneDayBefore => '1 day before';

  @override
  String get settingsAllDayTwoDaysBefore => '2 days before';

  @override
  String settingsAllDayReminderSummary(String dayLabel, String time) {
    return '$dayLabel ($time)';
  }

  @override
  String get settingsAllDayReminderTimeLabel => 'Reminder time';

  @override
  String get settingsContactsData => 'Contact data';

  @override
  String get settingsContactsDataSubtitle =>
      'Displays contact birthdays and attendee details in Calendar events.';

  @override
  String get settingsWeatherTitle => 'Weather (My Day)';

  @override
  String get settingsWeatherGpsMode => 'Automatic location (GPS)';

  @override
  String get settingsWeatherGpsSubtitle =>
      'Uses your approximate location to display local weather.';

  @override
  String get settingsWeatherManualMode => 'Manual city';

  @override
  String get settingsWeatherManualUnset => 'No city configured';

  @override
  String get settingsWeatherModeSection => 'WEATHER LOCATION';

  @override
  String get settingsWeatherUnitSection => 'TEMPERATURE UNIT';

  @override
  String get settingsWeatherGpsDeniedHint =>
      'Location denied — choose a city manually below.';

  @override
  String settingsWeatherSummaryGps(String unit) {
    return 'GPS · $unit';
  }

  @override
  String settingsWeatherSummaryCity(String city, String unit) {
    return '$city · $unit';
  }

  @override
  String get settingsThemeTitle => 'Theme';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguageTitle => 'Language';

  @override
  String get settingsLanguageFrench => 'Français';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutVersionValue => 'Ok-Agenda v1.0.0';

  @override
  String get settingsAboutLicenseTitle => 'License';

  @override
  String get settingsAboutLicenseValue => 'Open Source — EUPL-1.2';

  @override
  String get settingsAboutLicenseSubtitle =>
      'European Union Public Licence v1.2';

  @override
  String get settingsAboutSourceRepoTitle => 'Public source repository';

  @override
  String get settingsAboutSourceRepoCopied => 'Repository URL copied';

  @override
  String get settingsAboutOpenMeteoTitle => 'Open-Meteo attribution';

  @override
  String get settingsAboutOpenMeteoSubtitle =>
      'Weather data provided by Open-Meteo.com under CC BY 4.0 license.';

  @override
  String get settingsAboutThirdPartyLicenses => 'Third-party licenses';

  @override
  String get settingsAboutThirdPartySubtitle =>
      'Open-source packages included in Ok-Agenda';

  @override
  String get settingsEuplViewerTitle => 'EUPL-1.2 License';
}
