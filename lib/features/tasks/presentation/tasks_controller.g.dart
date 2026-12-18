// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Session-persistent controller for the Tasks screen (`/tasks`):
/// active smart view / custom list, grouping, sorting, filters, collapsible sections,
/// and task/list mutations.

@ProviderFor(TasksController)
final tasksControllerProvider = TasksControllerProvider._();

/// Session-persistent controller for the Tasks screen (`/tasks`):
/// active smart view / custom list, grouping, sorting, filters, collapsible sections,
/// and task/list mutations.
final class TasksControllerProvider
    extends $NotifierProvider<TasksController, TasksUiState> {
  /// Session-persistent controller for the Tasks screen (`/tasks`):
  /// active smart view / custom list, grouping, sorting, filters, collapsible sections,
  /// and task/list mutations.
  TasksControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tasksControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tasksControllerHash();

  @$internal
  @override
  TasksController create() => TasksController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TasksUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TasksUiState>(value),
    );
  }
}

String _$tasksControllerHash() => r'b992f8f7a8c8f9841b1bb719a66edcdb826711ae';

/// Session-persistent controller for the Tasks screen (`/tasks`):
/// active smart view / custom list, grouping, sorting, filters, collapsible sections,
/// and task/list mutations.

abstract class _$TasksController extends $Notifier<TasksUiState> {
  TasksUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TasksUiState, TasksUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TasksUiState, TasksUiState>,
              TasksUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Reactive stream of all custom [TaskList]s.

@ProviderFor(taskLists)
final taskListsProvider = TaskListsProvider._();

/// Reactive stream of all custom [TaskList]s.

final class TaskListsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskList>>,
          List<TaskList>,
          Stream<List<TaskList>>
        >
    with $FutureModifier<List<TaskList>>, $StreamProvider<List<TaskList>> {
  /// Reactive stream of all custom [TaskList]s.
  TaskListsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskListsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskListsHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskList>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskList>> create(Ref ref) {
    return taskLists(ref);
  }
}

String _$taskListsHash() => r'26014030530cde547fd431fd01ec8a82dd34f428';

/// Reactive stream of all [TaskItem]s (with subtasks hydrated).

@ProviderFor(allTasks)
final allTasksProvider = AllTasksProvider._();

/// Reactive stream of all [TaskItem]s (with subtasks hydrated).

final class AllTasksProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TaskItem>>,
          List<TaskItem>,
          Stream<List<TaskItem>>
        >
    with $FutureModifier<List<TaskItem>>, $StreamProvider<List<TaskItem>> {
  /// Reactive stream of all [TaskItem]s (with subtasks hydrated).
  AllTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allTasksHash();

  @$internal
  @override
  $StreamProviderElement<List<TaskItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TaskItem>> create(Ref ref) {
    return allTasks(ref);
  }
}

String _$allTasksHash() => r'ca8f1e269e7300cb8e44a028c2944388919c2864';

/// Reactive stream of a single [TaskItem] (with subtasks) for `TaskDetailScreen`.

@ProviderFor(taskDetail)
final taskDetailProvider = TaskDetailFamily._();

/// Reactive stream of a single [TaskItem] (with subtasks) for `TaskDetailScreen`.

final class TaskDetailProvider
    extends
        $FunctionalProvider<AsyncValue<TaskItem?>, TaskItem?, Stream<TaskItem?>>
    with $FutureModifier<TaskItem?>, $StreamProvider<TaskItem?> {
  /// Reactive stream of a single [TaskItem] (with subtasks) for `TaskDetailScreen`.
  TaskDetailProvider._({
    required TaskDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'taskDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$taskDetailHash();

  @override
  String toString() {
    return r'taskDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<TaskItem?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<TaskItem?> create(Ref ref) {
    final argument = this.argument as String;
    return taskDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TaskDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$taskDetailHash() => r'f1fa0cf29cd1bef8236c2752dfa34c224785d730';

/// Reactive stream of a single [TaskItem] (with subtasks) for `TaskDetailScreen`.

final class TaskDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<TaskItem?>, String> {
  TaskDetailFamily._()
    : super(
        retry: null,
        name: r'taskDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reactive stream of a single [TaskItem] (with subtasks) for `TaskDetailScreen`.

  TaskDetailProvider call(String taskId) =>
      TaskDetailProvider._(argument: taskId, from: this);

  @override
  String toString() => r'taskDetailProvider';
}

/// Derived grouped & sorted [TaskSection]s for `TasksScreen`.

@ProviderFor(taskSections)
final taskSectionsProvider = TaskSectionsProvider._();

/// Derived grouped & sorted [TaskSection]s for `TasksScreen`.

final class TaskSectionsProvider
    extends
        $FunctionalProvider<
          List<TaskSection>,
          List<TaskSection>,
          List<TaskSection>
        >
    with $Provider<List<TaskSection>> {
  /// Derived grouped & sorted [TaskSection]s for `TasksScreen`.
  TaskSectionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskSectionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskSectionsHash();

  @$internal
  @override
  $ProviderElement<List<TaskSection>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  List<TaskSection> create(Ref ref) {
    return taskSections(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TaskSection> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TaskSection>>(value),
    );
  }
}

String _$taskSectionsHash() => r'34f0cfadbe7b22b042c9f8c7ccf75c5508954154';

/// Derived counts for `TaskListsDrawer`.

@ProviderFor(taskViewCounts)
final taskViewCountsProvider = TaskViewCountsProvider._();

/// Derived counts for `TaskListsDrawer`.

final class TaskViewCountsProvider
    extends $FunctionalProvider<TaskViewCounts, TaskViewCounts, TaskViewCounts>
    with $Provider<TaskViewCounts> {
  /// Derived counts for `TaskListsDrawer`.
  TaskViewCountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskViewCountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskViewCountsHash();

  @$internal
  @override
  $ProviderElement<TaskViewCounts> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TaskViewCounts create(Ref ref) {
    return taskViewCounts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaskViewCounts value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaskViewCounts>(value),
    );
  }
}

String _$taskViewCountsHash() => r'31cea2a81cc5f2a4d890b7ae2fe5cacacfa4804f';
