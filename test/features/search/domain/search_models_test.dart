// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/notes/domain/note_models.dart';
import 'package:ok_agenda/features/search/domain/search_models.dart';
import 'package:ok_agenda/features/tasks/domain/task_models.dart';

void main() {
  group('SearchModels value semantics & helpers', () {
    test('SearchTab.fromQueryParam resolves all aliases safely', () {
      expect(SearchTab.fromQueryParam('events'), SearchTab.events);
      expect(SearchTab.fromQueryParam('tasks'), SearchTab.tasks);
      expect(SearchTab.fromQueryParam('todo'), SearchTab.tasks);
      expect(SearchTab.fromQueryParam('notes'), SearchTab.notes);
      expect(SearchTab.fromQueryParam('unknown'), SearchTab.events);
      expect(SearchTab.fromQueryParam(null), SearchTab.events);
    });

    test(
      'EventSearchHit, TaskSearchHit, NoteSearchHit equality & hashCode',
      () {
        final holiday = HolidayCalendarItem(
          id: 'h1',
          title: 'Noël',
          startAt: DateTime.utc(2026, 12, 25),
          endAt: DateTime.utc(2026, 12, 26),
          countryCode: 'FR',
        );
        final e1 = EventSearchHit(
          item: holiday,
          relevanceScore: 100,
          matchedContext: 'FR',
        );
        final e2 = EventSearchHit(
          item: holiday,
          relevanceScore: 100,
          matchedContext: 'FR',
        );
        expect(e1.startAt, holiday.startAt);
        expect(e1, equals(e2));
        expect(e1.hashCode, equals(e2.hashCode));

        final task = TaskItem(
          id: 't1',
          title: 'Relire',
          createdAt: DateTime.utc(2026, 12, 18),
          updatedAt: DateTime.utc(2026, 12, 18),
        );
        final t1 = TaskSearchHit(
          task: task,
          relevanceScore: 90,
          listName: 'Pro',
          listColorHex: 0xFF2F7CF6,
          matchedSubtaskTitle: 'Chapitre 1',
        );
        final t2 = TaskSearchHit(
          task: task,
          relevanceScore: 90,
          listName: 'Pro',
          listColorHex: 0xFF2F7CF6,
          matchedSubtaskTitle: 'Chapitre 1',
        );
        expect(t1, equals(t2));
        expect(t1.hashCode, equals(t2.hashCode));

        final note = NoteItem(
          id: 'n1',
          title: 'Idées',
          createdAt: DateTime.utc(2026, 12, 18),
          updatedAt: DateTime.utc(2026, 12, 18),
        );
        final n1 = NoteSearchHit(
          note: note,
          relevanceScore: 80,
          folderName: 'Projets',
        );
        final n2 = NoteSearchHit(
          note: note,
          relevanceScore: 80,
          folderName: 'Projets',
        );
        expect(n1, equals(n2));
        expect(n1.hashCode, equals(n2.hashCode));

        const empty = UnifiedSearchResult.empty();
        expect(empty.isEmpty, isTrue);
        expect(empty.totalCount, 0);
        expect(empty.isTabEmpty(SearchTab.events), isTrue);
        expect(empty.isTabEmpty(SearchTab.tasks), isTrue);
        expect(empty.isTabEmpty(SearchTab.notes), isTrue);

        final populated = UnifiedSearchResult(
          query: 'test',
          events: <EventSearchHit>[e1],
          tasks: <TaskSearchHit>[t1],
          notes: <NoteSearchHit>[n1],
        );
        expect(populated.isEmpty, isFalse);
        expect(populated.totalCount, 3);
        expect(populated.countFor(SearchTab.events), 1);
        expect(populated.countFor(SearchTab.tasks), 1);
        expect(populated.countFor(SearchTab.notes), 1);
        expect(populated.isTabEmpty(SearchTab.notes), isFalse);
      },
    );
  });
}
