// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/calendar/domain/holiday_service.dart';

final class _FakeBelgiumHolidayCalculator implements CountryHolidayCalculator {
  const _FakeBelgiumHolidayCalculator();

  @override
  String get countryCode => 'BE';

  @override
  List<String> get supportedRegionCodes => const <String>[];

  @override
  List<HolidayEntry> computeForYear(int year, {String? regionCode}) {
    final date = DateTime.utc(year, 7, 21);
    final dateIso = '$year-07-21';
    return <HolidayEntry>[
      HolidayEntry(
        id: HolidayEntry.buildId(
          countryCode: 'BE',
          dateIso: dateIso,
          slug: 'fete-nationale-be',
        ),
        countryCode: 'BE',
        date: date,
        dateIso: dateIso,
        name: 'Fête nationale belge',
        year: year,
      ),
    ];
  }
}

void main() {
  late HolidayService service;

  setUp(() {
    service = HolidayService();
  });

  group('FranceHolidayCalculator Easter & movable feasts', () {
    test('computes exact Easter Sunday for leap and non-leap years', () {
      expect(
        FranceHolidayCalculator.computeEasterSunday(2024),
        DateTime.utc(2024, 3, 31),
      );
      expect(
        FranceHolidayCalculator.computeEasterSunday(2025),
        DateTime.utc(2025, 4, 20),
      );
      expect(
        FranceHolidayCalculator.computeEasterSunday(2026),
        DateTime.utc(2026, 4, 5),
      );
      expect(
        FranceHolidayCalculator.computeEasterSunday(2027),
        DateTime.utc(2027, 3, 28),
      );
      expect(
        FranceHolidayCalculator.computeEasterSunday(2028),
        DateTime.utc(2028, 4, 16),
      );
    });

    test(
      'computes all 11 national FR holidays with exact dates for 2024 and 2026',
      () {
        final holidays2024 = service.getHolidaysForYear(2024);
        expect(holidays2024, hasLength(11));
        expect(holidays2024.map((h) => h.dateIso).toList(), <String>[
          '2024-01-01', // Jour de l'an
          '2024-04-01', // Lundi de Pâques
          '2024-05-01', // Fête du Travail
          '2024-05-08', // Victoire 1945
          '2024-05-09', // Ascension (39 days after 31 Mar)
          '2024-05-20', // Lundi de Pentecôte (50 days after 31 Mar)
          '2024-07-14', // Fête nationale
          '2024-08-15', // Assomption
          '2024-11-01', // Toussaint
          '2024-11-11', // Armistice 1918
          '2024-12-25', // Noël
        ]);

        final holidays2026 = service.getHolidaysForYear(2026);
        expect(holidays2026, hasLength(11));
        final byDate = <String, String>{
          for (final h in holidays2026) h.dateIso: h.name,
        };
        expect(byDate['2026-04-06'], 'Lundi de Pâques');
        expect(byDate['2026-05-14'], 'Ascension');
        expect(byDate['2026-05-25'], 'Lundi de Pentecôte');
        expect(byDate['2026-07-14'], 'Fête nationale');
        expect(byDate['2026-12-25'], 'Noël');
      },
    );

    test('includes Vendredi saint and Saint-Étienne when Alsace-Moselle is enabled', () {
      final viaRegion = service.getHolidaysForYear(
        2026,
        countryCode: 'FR',
        regionCode: FranceHolidayCalculator.alsaceMoselleRegionCode,
      );
      expect(viaRegion, hasLength(13));
      expect(viaRegion.any((h) => h.dateIso == '2026-04-03'), isTrue);
      expect(viaRegion.any((h) => h.dateIso == '2026-12-26'), isTrue);

      // Also works with combined countryCode format stored in app_settings.
      final viaCombinedCode = service.getHolidaysForYear(
        2026,
        countryCode: 'FR-ALSACE',
      );
      expect(viaCombinedCode, viaRegion);
    });
  });

  group('Range queries & country extensibility', () {
    test('returns holidays across year boundary and maps to CalendarItem', () {
      final items = service.getHolidayItemsInRange(
        DateTime.utc(2026, 12, 20),
        DateTime.utc(2027, 1, 5),
        countryCode: 'FR-ALSACE',
      );
      expect(items.map((i) => i.title).toList(), <String>[
        'Noël',
        'Saint-Étienne',
        "Jour de l'an",
      ]);
      expect(items.every((i) => i.isAllDay), isTrue);
    });

    test('supports registering additional country calculators', () {
      expect(service.getHolidaysForYear(2026, countryCode: 'BE'), isEmpty);

      service.registerCalculator(const _FakeBelgiumHolidayCalculator());
      final beHolidays = service.getHolidaysForYear(2026, countryCode: 'BE');
      expect(beHolidays, hasLength(1));
      expect(beHolidays.single.dateIso, '2026-07-21');
      expect(service.supportedCountries, containsAll(<String>['BE', 'FR']));
    });
  });
}
