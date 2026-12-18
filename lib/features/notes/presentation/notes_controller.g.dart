// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notes_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Session-persistent controller for `NotesScreen` (`/notes`):
/// active smart view / folder, multi-tag filters, reminder filter pill,
/// sort order, list/grid layout toggle, and note/folder/tag mutations.

@ProviderFor(NotesController)
final notesControllerProvider = NotesControllerProvider._();

/// Session-persistent controller for `NotesScreen` (`/notes`):
/// active smart view / folder, multi-tag filters, reminder filter pill,
/// sort order, list/grid layout toggle, and note/folder/tag mutations.
final class NotesControllerProvider
    extends $NotifierProvider<NotesController, NotesUiState> {
  /// Session-persistent controller for `NotesScreen` (`/notes`):
  /// active smart view / folder, multi-tag filters, reminder filter pill,
  /// sort order, list/grid layout toggle, and note/folder/tag mutations.
  NotesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notesControllerHash();

  @$internal
  @override
  NotesController create() => NotesController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotesUiState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotesUiState>(value),
    );
  }
}

String _$notesControllerHash() => r'acacfb6a42cc2dae1473ef74f488d16e5d210572';

/// Session-persistent controller for `NotesScreen` (`/notes`):
/// active smart view / folder, multi-tag filters, reminder filter pill,
/// sort order, list/grid layout toggle, and note/folder/tag mutations.

abstract class _$NotesController extends $Notifier<NotesUiState> {
  NotesUiState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NotesUiState, NotesUiState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NotesUiState, NotesUiState>,
              NotesUiState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Reactive stream of all [NoteFolder]s.

@ProviderFor(noteFolders)
final noteFoldersProvider = NoteFoldersProvider._();

/// Reactive stream of all [NoteFolder]s.

final class NoteFoldersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NoteFolder>>,
          List<NoteFolder>,
          Stream<List<NoteFolder>>
        >
    with $FutureModifier<List<NoteFolder>>, $StreamProvider<List<NoteFolder>> {
  /// Reactive stream of all [NoteFolder]s.
  NoteFoldersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noteFoldersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noteFoldersHash();

  @$internal
  @override
  $StreamProviderElement<List<NoteFolder>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<NoteFolder>> create(Ref ref) {
    return noteFolders(ref);
  }
}

String _$noteFoldersHash() => r'd84eec2d2340310e4e1827831028de831380ea32';

/// Reactive stream of all [NoteTag]s.

@ProviderFor(noteTags)
final noteTagsProvider = NoteTagsProvider._();

/// Reactive stream of all [NoteTag]s.

final class NoteTagsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NoteTag>>,
          List<NoteTag>,
          Stream<List<NoteTag>>
        >
    with $FutureModifier<List<NoteTag>>, $StreamProvider<List<NoteTag>> {
  /// Reactive stream of all [NoteTag]s.
  NoteTagsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noteTagsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noteTagsHash();

  @$internal
  @override
  $StreamProviderElement<List<NoteTag>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<NoteTag>> create(Ref ref) {
    return noteTags(ref);
  }
}

String _$noteTagsHash() => r'96b4ca306ea4cc12d70b6fdbe7aaa7d349511474';

/// Reactive stream of all non-archived [NoteItem]s (with tags & attachments hydrated).

@ProviderFor(allNotes)
final allNotesProvider = AllNotesProvider._();

/// Reactive stream of all non-archived [NoteItem]s (with tags & attachments hydrated).

final class AllNotesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NoteItem>>,
          List<NoteItem>,
          Stream<List<NoteItem>>
        >
    with $FutureModifier<List<NoteItem>>, $StreamProvider<List<NoteItem>> {
  /// Reactive stream of all non-archived [NoteItem]s (with tags & attachments hydrated).
  AllNotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allNotesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allNotesHash();

  @$internal
  @override
  $StreamProviderElement<List<NoteItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<NoteItem>> create(Ref ref) {
    return allNotes(ref);
  }
}

String _$allNotesHash() => r'e02e4bc13282598037480c8db561979c12c547e3';

/// Reactive stream of a single [NoteItem] for `NoteEditorScreen`.

@ProviderFor(noteDetail)
final noteDetailProvider = NoteDetailFamily._();

/// Reactive stream of a single [NoteItem] for `NoteEditorScreen`.

final class NoteDetailProvider
    extends
        $FunctionalProvider<AsyncValue<NoteItem?>, NoteItem?, Stream<NoteItem?>>
    with $FutureModifier<NoteItem?>, $StreamProvider<NoteItem?> {
  /// Reactive stream of a single [NoteItem] for `NoteEditorScreen`.
  NoteDetailProvider._({
    required NoteDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'noteDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$noteDetailHash();

  @override
  String toString() {
    return r'noteDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<NoteItem?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<NoteItem?> create(Ref ref) {
    final argument = this.argument as String;
    return noteDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is NoteDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$noteDetailHash() => r'686d0ed7ccb3f082fa7246d66e538e3a2d2c5888';

/// Reactive stream of a single [NoteItem] for `NoteEditorScreen`.

final class NoteDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<NoteItem?>, String> {
  NoteDetailFamily._()
    : super(
        retry: null,
        name: r'noteDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reactive stream of a single [NoteItem] for `NoteEditorScreen`.

  NoteDetailProvider call(String noteId) =>
      NoteDetailProvider._(argument: noteId, from: this);

  @override
  String toString() => r'noteDetailProvider';
}

/// Derived filtered & sorted notes partitioned into `pinned` and `others`.

@ProviderFor(filteredNotes)
final filteredNotesProvider = FilteredNotesProvider._();

/// Derived filtered & sorted notes partitioned into `pinned` and `others`.

final class FilteredNotesProvider
    extends
        $FunctionalProvider<
          FilteredNotesResult,
          FilteredNotesResult,
          FilteredNotesResult
        >
    with $Provider<FilteredNotesResult> {
  /// Derived filtered & sorted notes partitioned into `pinned` and `others`.
  FilteredNotesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredNotesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredNotesHash();

  @$internal
  @override
  $ProviderElement<FilteredNotesResult> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FilteredNotesResult create(Ref ref) {
    return filteredNotes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FilteredNotesResult value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FilteredNotesResult>(value),
    );
  }
}

String _$filteredNotesHash() => r'c48edd6f9c046071f36a7502392e9a84858f45aa';

/// Derived live badge counts for `NotesFolderDrawer`.

@ProviderFor(noteViewCounts)
final noteViewCountsProvider = NoteViewCountsProvider._();

/// Derived live badge counts for `NotesFolderDrawer`.

final class NoteViewCountsProvider
    extends $FunctionalProvider<NoteViewCounts, NoteViewCounts, NoteViewCounts>
    with $Provider<NoteViewCounts> {
  /// Derived live badge counts for `NotesFolderDrawer`.
  NoteViewCountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noteViewCountsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noteViewCountsHash();

  @$internal
  @override
  $ProviderElement<NoteViewCounts> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoteViewCounts create(Ref ref) {
    return noteViewCounts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoteViewCounts value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoteViewCounts>(value),
    );
  }
}

String _$noteViewCountsHash() => r'b451070035c7e76c7a7c704e4aca72d91ae21148';
