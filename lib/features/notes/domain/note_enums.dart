// SPDX-License-Identifier: EUPL-1.2

/// Smart filter views shown at the top of `NotesFolderDrawer` (`08-SPEC-NOTES.md` section 1.2).
enum NoteSmartView {
  /// All non-archived notes (default).
  all,

  /// Pinned notes only.
  pinned,

  /// Notes with an active reminder (`reminderAt != null`).
  withReminder,

  /// Notes linked to a calendar event or date.
  linkedToCalendar,
}

/// Sort criterion for the Notes list/grid (`08-SPEC-NOTES.md` section 1.1).
enum NoteSortBy { updatedAt, createdAt, reminderAt, title }

/// Layout mode for `NotesScreen` (`08-SPEC-NOTES.md` section 1.4).
enum NotesLayoutMode { grid, list }
