// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';

void main() {
  const projector = ContactBirthdayProjector();

  group('ContactBirthdayProjector', () {
    test(
      'computes exact age when birth year is provided and omits age otherwise',
      () {
        const birthdays = <ContactBirthday>[
          ContactBirthday(
            contactId: 'c-alice',
            displayName: 'Alice',
            month: 12,
            day: 18,
            birthYear: 1994,
          ),
          ContactBirthday(
            contactId: 'c-bob',
            displayName: 'Bob',
            month: 12,
            day: 20,
          ),
        ];

        final items = projector.projectToRange(
          birthdays,
          DateTime.utc(2026, 12, 1),
          DateTime.utc(2026, 12, 31),
        );

        expect(items, hasLength(2));
        expect(items[0].contactName, 'Alice');
        expect(items[0].age, 32);
        expect(items[0].title, 'Anniversaire de Alice (32 ans)');
        expect(items[0].isAllDay, isTrue);
        expect(items[0].startAt, DateTime.utc(2026, 12, 18));

        expect(items[1].contactName, 'Bob');
        expect(items[1].age, isNull);
        expect(items[1].title, 'Anniversaire de Bob');
        expect(items[1].startAt, DateTime.utc(2026, 12, 20));
      },
    );

    test('increments age across multi-year range and clamps Feb 29 safely', () {
      const birthdays = <ContactBirthday>[
        ContactBirthday(
          contactId: 'c-leap',
          displayName: 'Léo',
          month: 2,
          day: 29,
          birthYear: 2000,
        ),
      ];

      final items = projector.projectToRange(
        birthdays,
        DateTime.utc(2026, 1, 1),
        DateTime.utc(2028, 12, 31),
      );

      expect(items, hasLength(3));
      expect(items[0].startAt, DateTime.utc(2026, 2, 28));
      expect(items[0].age, 26);
      expect(items[1].startAt, DateTime.utc(2027, 2, 28));
      expect(items[1].age, 27);
      expect(items[2].startAt, DateTime.utc(2028, 2, 29));
      expect(items[2].age, 28);
    });

    test('ignores malformed month/day and years preceding birth year', () {
      const birthdays = <ContactBirthday>[
        ContactBirthday(
          contactId: 'c-bad',
          displayName: 'Bad',
          month: 13,
          day: 1,
        ),
        ContactBirthday(
          contactId: 'c-future',
          displayName: 'Future Baby',
          month: 5,
          day: 10,
          birthYear: 2028,
        ),
      ];

      final items = projector.projectToRange(
        birthdays,
        DateTime.utc(2026, 1, 1),
        DateTime.utc(2026, 12, 31),
      );
      expect(items, isEmpty);
    });
  });
}
