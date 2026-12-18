// SPDX-License-Identifier: EUPL-1.2

/// Smart filter views shown at the top of `TaskListsDrawer` (`07-SPEC-A-FAIRE.md` section 1.2).
enum TaskSmartView {
  /// All incomplete tasks across all lists (default).
  all,

  /// Incomplete tasks due today or overdue.
  today,

  /// Incomplete tasks with any due date (`dueAt != null`).
  scheduled,

  /// Completed tasks only.
  completed,
}

/// Grouping strategy for the Tasks list (`07-SPEC-A-FAIRE.md` section 1.1).
enum TaskGroupBy { date, list, priority, none }

/// Sorting criterion applied within each section (`07-SPEC-A-FAIRE.md` section 1.1).
enum TaskSortBy { dueDate, priority, createdAt, alphabetical, manual }

/// Due-date presence filter (`07-SPEC-A-FAIRE.md` section 1.1).
enum TaskDueFilter { all, withDueDate, withoutDueDate }

/// Temporal buckets used when [TaskGroupBy.date] is active (`07-SPEC-A-FAIRE.md` section 2.1).
enum TaskDateBucket { overdue, today, tomorrow, upcoming, noDate, completed }
