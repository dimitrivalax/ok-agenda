// SPDX-License-Identifier: EUPL-1.2

import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';

/// Domain value object representing a public holiday (`holiday_cache`).
final class HolidayEntry {
  const HolidayEntry({
    required this.id,
    required this.countryCode,
    this.regionCode,
    required this.date,
    required this.dateIso,
    required this.name,
    required this.year,
  });

  /// Canonical composite identifier `<countryCode>:<region>:<dateIso>:<slug>`.
  final String id;

  /// ISO 3166-1 alpha-2 country code (e.g. `'FR'`).
  final String countryCode;

  /// Optional regional identifier (e.g. `'FR-ALSACE'`), `null` for national holidays.
  final String? regionCode;

  /// Holiday date at UTC midnight (`DateTime.utc(year, month, day)`).
  final DateTime date;

  /// ISO date string `YYYY-MM-DD`.
  final String dateIso;

  /// Display name of the holiday.
  final String name;

  /// Calendar year.
  final int year;

  /// Projects this holiday into a unified [HolidayCalendarItem].
  HolidayCalendarItem toCalendarItem({
    int colorHex = HolidayCalendarItem.defaultHolidayColorHex,
  }) {
    final start = DateTime.utc(date.year, date.month, date.day);
    final end = start.add(const Duration(days: 1));
    return HolidayCalendarItem(
      id: id,
      title: name,
      startAt: start,
      endAt: end,
      countryCode: countryCode,
      regionCode: regionCode,
      colorHex: colorHex,
    );
  }

  /// Builds the canonical composite primary key for `holiday_cache`.
  static String buildId({
    required String countryCode,
    String? regionCode,
    required String dateIso,
    required String slug,
  }) {
    final regionPart = regionCode ?? 'ALL';
    return '${countryCode.toUpperCase()}:$regionPart:$dateIso:$slug';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HolidayEntry &&
            other.id == id &&
            other.countryCode == countryCode &&
            other.regionCode == regionCode &&
            other.date == date &&
            other.dateIso == dateIso &&
            other.name == name &&
            other.year == year;
  }

  @override
  int get hashCode =>
      Object.hash(id, countryCode, regionCode, date, dateIso, name, year);

  @override
  String toString() => 'HolidayEntry($dateIso: $name [$id])';
}

/// Extension point for adding offline algorithmic public-holiday rules per country
/// (`05-SPEC-CALENDRIER.md` section 5.1, `ADR-0007`).
abstract interface class CountryHolidayCalculator {
  /// ISO 3166-1 alpha-2 country code (e.g. `'FR'`, `'BE'`, `'CH'`).
  String get countryCode;

  /// Supported optional region codes for this country (e.g. `['FR-ALSACE']`).
  List<String> get supportedRegionCodes;

  /// Computes all public holidays for [year], optionally including [regionCode].
  List<HolidayEntry> computeForYear(int year, {String? regionCode});
}

/// Algorithmic offline calculator for French national holidays + Alsace-Moselle.
final class FranceHolidayCalculator implements CountryHolidayCalculator {
  const FranceHolidayCalculator();

  static const String frCountryCode = 'FR';
  static const String alsaceMoselleRegionCode = 'FR-ALSACE';

  @override
  String get countryCode => frCountryCode;

  @override
  List<String> get supportedRegionCodes => const <String>[
    alsaceMoselleRegionCode,
  ];

  /// Computes Gregorian Easter Sunday using the Meeus/Jones/Butcher algorithm.
  static DateTime computeEasterSunday(int year) {
    final a = year % 19;
    final b = year ~/ 100;
    final c = year % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime.utc(year, month, day);
  }

  @override
  List<HolidayEntry> computeForYear(int year, {String? regionCode}) {
    final easterSunday = computeEasterSunday(year);
    final easterMonday = easterSunday.add(const Duration(days: 1));
    final ascension = easterSunday.add(const Duration(days: 39));
    final whitMonday = easterSunday.add(const Duration(days: 50));

    final entries = <HolidayEntry>[
      _entry(
        date: DateTime.utc(year, 1, 1),
        slug: 'jour-de-l-an',
        name: "Jour de l'an",
      ),
      _entry(
        date: easterMonday,
        slug: 'lundi-de-paques',
        name: 'Lundi de Pâques',
      ),
      _entry(
        date: DateTime.utc(year, 5, 1),
        slug: 'fete-du-travail',
        name: 'Fête du Travail',
      ),
      _entry(
        date: DateTime.utc(year, 5, 8),
        slug: 'victoire-1945',
        name: 'Victoire 1945',
      ),
      _entry(date: ascension, slug: 'ascension', name: 'Ascension'),
      _entry(
        date: whitMonday,
        slug: 'lundi-de-pentecote',
        name: 'Lundi de Pentecôte',
      ),
      _entry(
        date: DateTime.utc(year, 7, 14),
        slug: 'fete-nationale',
        name: 'Fête nationale',
      ),
      _entry(
        date: DateTime.utc(year, 8, 15),
        slug: 'assomption',
        name: 'Assomption',
      ),
      _entry(
        date: DateTime.utc(year, 11, 1),
        slug: 'toussaint',
        name: 'Toussaint',
      ),
      _entry(
        date: DateTime.utc(year, 11, 11),
        slug: 'armistice-1918',
        name: 'Armistice 1918',
      ),
      _entry(date: DateTime.utc(year, 12, 25), slug: 'noel', name: 'Noël'),
    ];

    final normalizedRegion = regionCode?.trim().toUpperCase();
    if (normalizedRegion == alsaceMoselleRegionCode) {
      final goodFriday = easterSunday.subtract(const Duration(days: 2));
      entries.addAll(<HolidayEntry>[
        _entry(
          date: goodFriday,
          slug: 'vendredi-saint',
          name: 'Vendredi saint',
          regionCode: alsaceMoselleRegionCode,
        ),
        _entry(
          date: DateTime.utc(year, 12, 26),
          slug: 'saint-etienne',
          name: 'Saint-Étienne',
          regionCode: alsaceMoselleRegionCode,
        ),
      ]);
    }

    entries.sort((a, b) => a.dateIso.compareTo(b.dateIso));
    return entries;
  }

  HolidayEntry _entry({
    required DateTime date,
    required String slug,
    required String name,
    String? regionCode,
  }) {
    final dateIso = RruleEngine.formatIsoDate(date.year, date.month, date.day);
    return HolidayEntry(
      id: HolidayEntry.buildId(
        countryCode: frCountryCode,
        regionCode: regionCode,
        dateIso: dateIso,
        slug: slug,
      ),
      countryCode: frCountryCode,
      regionCode: regionCode,
      date: date,
      dateIso: dateIso,
      name: name,
      year: date.year,
    );
  }
}

/// Offline-first, country-extensible public holiday service (`ADR-0007`).
final class HolidayService {
  HolidayService({List<CountryHolidayCalculator>? calculators}) {
    final initial =
        calculators ??
        const <CountryHolidayCalculator>[FranceHolidayCalculator()];
    for (final calculator in initial) {
      registerCalculator(calculator);
    }
  }

  final Map<String, CountryHolidayCalculator> _calculators =
      <String, CountryHolidayCalculator>{};

  /// Registers or overrides a country calculator (e.g. `BE`, `CH`, `CA`).
  void registerCalculator(CountryHolidayCalculator calculator) {
    _calculators[calculator.countryCode.toUpperCase()] = calculator;
  }

  /// Returns all registered ISO country codes sorted alphabetically.
  List<String> get supportedCountries {
    final codes = _calculators.keys.toList()..sort();
    return codes;
  }

  /// Returns supported regional sub-codes for [countryCode].
  List<String> supportedRegionsFor(String countryCode) {
    final calc = _calculators[countryCode.trim().toUpperCase()];
    return calc?.supportedRegionCodes ?? const <String>[];
  }

  /// Parses combined setting codes such as `'FR-ALSACE'` into `(countryCode, regionCode)`.
  static ({String countryCode, String? regionCode}) parseCountryAndRegion(
    String rawCountryCode, {
    String? regionCode,
  }) {
    final normalized = rawCountryCode.trim().toUpperCase();
    if (regionCode != null && regionCode.trim().isNotEmpty) {
      return (
        countryCode: normalized.contains('-')
            ? normalized.split('-').first
            : normalized,
        regionCode: regionCode.trim().toUpperCase(),
      );
    }
    if (normalized.contains('-')) {
      final base = normalized.split('-').first;
      return (countryCode: base, regionCode: normalized);
    }
    return (countryCode: normalized, regionCode: null);
  }

  /// Computes public holidays for [year] offline.
  ///
  /// Accepts either `(countryCode: 'FR', regionCode: 'FR-ALSACE')` or combined
  /// `(countryCode: 'FR-ALSACE')` (as stored in `app_settings.holiday_country_code`).
  List<HolidayEntry> getHolidaysForYear(
    int year, {
    String countryCode = FranceHolidayCalculator.frCountryCode,
    String? regionCode,
  }) {
    final parsed = parseCountryAndRegion(countryCode, regionCode: regionCode);
    final calculator = _calculators[parsed.countryCode];
    if (calculator == null) {
      return const <HolidayEntry>[];
    }
    return calculator.computeForYear(year, regionCode: parsed.regionCode);
  }

  /// Computes public holidays overlapping `[rangeStart, rangeEnd]`, spanning multiple years.
  List<HolidayEntry> getHolidaysInRange(
    DateTime rangeStart,
    DateTime rangeEnd, {
    String countryCode = FranceHolidayCalculator.frCountryCode,
    String? regionCode,
  }) {
    final startUtc = rangeStart.toUtc();
    final endUtc = rangeEnd.toUtc();
    if (endUtc.isBefore(startUtc)) {
      return const <HolidayEntry>[];
    }

    final startIso = RruleEngine.formatIsoDate(
      startUtc.year,
      startUtc.month,
      startUtc.day,
    );
    final endIso = RruleEngine.formatIsoDate(
      endUtc.year,
      endUtc.month,
      endUtc.day,
    );

    final results = <HolidayEntry>[];
    for (var year = startUtc.year; year <= endUtc.year; year++) {
      final yearHolidays = getHolidaysForYear(
        year,
        countryCode: countryCode,
        regionCode: regionCode,
      );
      for (final holiday in yearHolidays) {
        if (holiday.dateIso.compareTo(startIso) >= 0 &&
            holiday.dateIso.compareTo(endIso) <= 0) {
          results.add(holiday);
        }
      }
    }
    results.sort((a, b) => a.dateIso.compareTo(b.dateIso));
    return results;
  }

  /// Convenience projection directly into [HolidayCalendarItem]s for a date range.
  List<HolidayCalendarItem> getHolidayItemsInRange(
    DateTime rangeStart,
    DateTime rangeEnd, {
    String countryCode = FranceHolidayCalculator.frCountryCode,
    String? regionCode,
    int colorHex = HolidayCalendarItem.defaultHolidayColorHex,
  }) {
    return getHolidaysInRange(
      rangeStart,
      rangeEnd,
      countryCode: countryCode,
      regionCode: regionCode,
    ).map((entry) => entry.toCalendarItem(colorHex: colorHex)).toList();
  }
}
