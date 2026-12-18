// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter/foundation.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_enums.dart';
import 'package:ok_agenda/features/tasks/domain/task_grouping_engine.dart';

/// Session-persistent UI state for `TasksScreen` (`/tasks`).
@immutable
final class TasksUiState {
  const TasksUiState({
    this.filterConfig = const TaskFilterConfig(),
    this.collapsedSectionIds = const <String>{'date:completed'},
  });

  final TaskFilterConfig filterConfig;

  /// Section IDs currently collapsed by the user (`date:completed` collapsed by default).
  final Set<String> collapsedSectionIds;

  TaskSmartView get smartView => filterConfig.smartView;
  String? get selectedListId => filterConfig.selectedListId;
  bool get showCompleted => filterConfig.showCompleted;
  EventPriority? get priorityFilter => filterConfig.priorityFilter;
  TaskDueFilter get dueFilter => filterConfig.dueFilter;
  TaskGroupBy get groupBy => filterConfig.groupBy;
  TaskSortBy get sortBy => filterConfig.sortBy;

  bool isSectionCollapsed(TaskSection section) {
    return collapsedSectionIds.contains(section.id);
  }

  TasksUiState copyWith({
    TaskFilterConfig? filterConfig,
    Set<String>? collapsedSectionIds,
  }) {
    return TasksUiState(
      filterConfig: filterConfig ?? this.filterConfig,
      collapsedSectionIds: collapsedSectionIds ?? this.collapsedSectionIds,
    );
  }
}
