// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/notes/domain/note_enums.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/notes/domain/note_query_engine.dart';

NoteItem _note({
  required String id,
  required String title,
  String? folderId,
  bool isPinned = false,
  DateTime? reminderAt,
  String? linkedEventId,
  DateTime? linkedDate,
  bool isArchived = false,
  List<NoteTag> tags = const <NoteTag>[],
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final c = createdAt ?? DateTime.utc(2026, 12, 10, 9, 0);
  final u = updatedAt ?? c;
  return NoteItem(
    id: id,
    folderId: folderId,
    title: title,
    isPinned: isPinned,
    reminderAt: reminderAt,
    linkedEventId: linkedEventId,
    linkedDate: linkedDate,
    isArchived: isArchived,
    tags: tags,
    createdAt: c,
    updatedAt: u,
  );
}

void main() {
  const tagWork = NoteTag(
    id: 'tag-work',
    name: 'Travail',
    colorHex: 0xFF7E7DF0,
  );
  const tagUrgent = NoteTag(
    id: 'tag-urgent',
    name: 'Urgent',
    colorHex: 0xFFE53935,
  );

  final sampleNotes = <NoteItem>[
    _note(
      id: 'n1',
      title: 'Beta pinned',
      folderId: 'f-work',
      isPinned: true,
      tags: const <NoteTag>[tagWork, tagUrgent],
      createdAt: DateTime.utc(2026, 12, 10),
      updatedAt: DateTime.utc(2026, 12, 15),
    ),
    _note(
      id: 'n2',
      title: 'Alpha reminder',
      folderId: 'f-work',
      reminderAt: DateTime.utc(2026, 12, 19, 14, 0),
      tags: const <NoteTag>[tagWork],
      createdAt: DateTime.utc(2026, 12, 12),
      updatedAt: DateTime.utc(2026, 12, 18),
    ),
    _note(
      id: 'n3',
      title: 'Gamma linked',
      linkedEventId: 'evt-1',
      createdAt: DateTime.utc(2026, 12, 14),
      updatedAt: DateTime.utc(2026, 12, 16),
    ),
    _note(id: 'n-archived', title: 'Archived note', isArchived: true),
  ];

  group('NoteQueryEngine', () {
    test('computes accurate drawer counts excluding archived notes', () {
      final counts = NoteQueryEngine.computeCounts(sampleNotes);
      expect(counts.all, 3);
      expect(counts.pinned, 1);
      expect(counts.withReminder, 1);
      expect(counts.linkedToCalendar, 1);
      expect(counts.byFolderId['f-work'], 2);
      expect(counts.byTagId['tag-work'], 2);
      expect(counts.byTagId['tag-urgent'], 1);
    });

    test('filters by smart views, folder, reminder toggle, and multi-tags', () {
      final all = NoteQueryEngine.filterAndSort(
        allNotes: sampleNotes,
        config: const NoteFilterConfig(),
      );
      expect(all.pinned.map((n) => n.id), <String>['n1']);
      expect(all.others.map((n) => n.id), <String>['n2', 'n3']);

      final withReminder = NoteQueryEngine.filterAndSort(
        allNotes: sampleNotes,
        config: const NoteFilterConfig(smartView: NoteSmartView.withReminder),
      );
      expect(withReminder.others.map((n) => n.id), <String>['n2']);

      final linked = NoteQueryEngine.filterAndSort(
        allNotes: sampleNotes,
        config: const NoteFilterConfig(
          smartView: NoteSmartView.linkedToCalendar,
        ),
      );
      expect(linked.others.map((n) => n.id), <String>['n3']);

      final multiTag = NoteQueryEngine.filterAndSort(
        allNotes: sampleNotes,
        config: const NoteFilterConfig(
          selectedFolderId: 'f-work',
          selectedTagIds: <String>{'tag-work', 'tag-urgent'},
        ),
      );
      expect(multiTag.totalCount, 1);
      expect(multiTag.pinned.single.id, 'n1');
    });

    test('sorts by updatedAt, createdAt, reminderAt, and title', () {
      final active = sampleNotes.where((n) => !n.isArchived).toList();
      expect(
        NoteQueryEngine.sortNotes(
          active,
          NoteSortBy.updatedAt,
        ).map((n) => n.id),
        <String>['n2', 'n3', 'n1'],
      );
      expect(
        NoteQueryEngine.sortNotes(
          active,
          NoteSortBy.createdAt,
        ).map((n) => n.id),
        <String>['n3', 'n2', 'n1'],
      );
      expect(
        NoteQueryEngine.sortNotes(
          active,
          NoteSortBy.reminderAt,
        ).map((n) => n.id),
        <String>['n2', 'n3', 'n1'],
      );
      expect(
        NoteQueryEngine.sortNotes(active, NoteSortBy.title).map((n) => n.id),
        <String>['n2', 'n1', 'n3'],
      );
    });
  });
}
