// SPDX-License-Identifier: EUPL-1.2

import 'dart:math' as math;

import 'package:ok_agenda/features/calendar/domain/calendar_item.dart';
import 'package:ok_agenda/features/calendar/domain/rrule_engine.dart';

/// Pure domain DTO representing a contact's birthday (`05-SPEC-CALENDRIER.md` section 5.2).
final class ContactBirthday {
  const ContactBirthday({
    required this.contactId,
    required this.displayName,
    required this.month,
    required this.day,
    this.birthYear,
  });

  final String contactId;
  final String displayName;

  /// Birth month (`1..12`).
  final int month;

  /// Birth day (`1..31`).
  final int day;

  /// Optional birth year (`null` when the contact does not specify a birth year).
  final int? birthYear;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ContactBirthday &&
            other.contactId == contactId &&
            other.displayName == displayName &&
            other.month == month &&
            other.day == day &&
            other.birthYear == birthYear;
  }

  @override
  int get hashCode =>
      Object.hash(contactId, displayName, month, day, birthYear);
}

/// Pure domain DTO representing a contact selectable as an event attendee.
final class ContactParticipant {
  const ContactParticipant({
    required this.contactId,
    required this.displayName,
    required this.email,
  });

  final String contactId;
  final String displayName;
  final String email;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ContactParticipant &&
            other.contactId == contactId &&
            other.displayName == displayName &&
            other.email == email;
  }

  @override
  int get hashCode => Object.hash(contactId, displayName, email);
}

/// Gateway contract isolating the contacts plugin (`flutter_contacts`) from domain logic.
abstract interface class ContactsGateway {
  /// Returns whether read-contacts permission is currently granted.
  Future<bool> hasPermission();

  /// Requests read-contacts permission from the OS.
  Future<bool> requestPermission();

  /// Fetches all contacts that have a valid birthday entry.
  ///
  /// Returns an empty list gracefully when permission is denied.
  Future<List<ContactBirthday>> fetchBirthdays();

  /// Searches contacts with an email address matching [query].
  Future<List<ContactParticipant>> searchContacts(String query);
}

/// Formats a birthday display title given [contactName] and optional computed [age].
typedef BirthdayTitleFormatter = String Function(String contactName, int? age);

/// Pure domain service projecting [ContactBirthday] records onto a date range
/// as [ContactBirthdayCalendarItem]s with leap-day handling and age calculation.
final class ContactBirthdayProjector {
  const ContactBirthdayProjector();

  /// Default French title formatter matching `05-SPEC-CALENDRIER.md` section 5.2:
  /// `Anniversaire de Alice (32 ans)` or `Anniversaire de Alice`.
  static String defaultTitleFormatter(String contactName, int? age) {
    if (age != null) {
      return 'Anniversaire de $contactName ($age ans)';
    }
    return 'Anniversaire de $contactName';
  }

  /// Computes the age turned on [targetYear] for a contact born in [birthYear].
  ///
  /// Returns `null` when [birthYear] is absent or produces a negative age.
  static int? computeAge(int? birthYear, int targetYear) {
    if (birthYear == null || birthYear <= 0 || targetYear < birthYear) {
      return null;
    }
    return targetYear - birthYear;
  }

  /// Projects [birthdays] overlapping `[rangeStart, rangeEnd]` into sorted
  /// [ContactBirthdayCalendarItem] instances.
  List<ContactBirthdayCalendarItem> projectToRange(
    List<ContactBirthday> birthdays,
    DateTime rangeStart,
    DateTime rangeEnd, {
    BirthdayTitleFormatter titleFormatter = defaultTitleFormatter,
    int colorHex = ContactBirthdayCalendarItem.defaultBirthdayColorHex,
  }) {
    final startUtc = rangeStart.toUtc();
    final endUtc = rangeEnd.toUtc();
    if (endUtc.isBefore(startUtc)) {
      return const <ContactBirthdayCalendarItem>[];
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

    final items = <ContactBirthdayCalendarItem>[];
    for (var year = startUtc.year; year <= endUtc.year; year++) {
      for (final birthday in birthdays) {
        if (birthday.month < 1 || birthday.month > 12 || birthday.day < 1) {
          continue;
        }
        if (birthday.birthYear != null && year < birthday.birthYear!) {
          continue;
        }

        final maxDay = RruleEngine.daysInMonth(year, birthday.month);
        final resolvedDay = math.min(birthday.day, maxDay);
        final dateIso = RruleEngine.formatIsoDate(
          year,
          birthday.month,
          resolvedDay,
        );

        if (dateIso.compareTo(startIso) < 0 || dateIso.compareTo(endIso) > 0) {
          continue;
        }

        final age = computeAge(birthday.birthYear, year);
        final start = DateTime.utc(year, birthday.month, resolvedDay);
        final end = start.add(const Duration(days: 1));
        items.add(
          ContactBirthdayCalendarItem(
            id: 'birthday:${birthday.contactId}:$year',
            contactId: birthday.contactId,
            contactName: birthday.displayName,
            title: titleFormatter(birthday.displayName, age),
            startAt: start,
            endAt: end,
            birthYear: birthday.birthYear,
            age: age,
            colorHex: colorHex,
          ),
        );
      }
    }

    items.sort((a, b) {
      final dateCmp = a.startAt.compareTo(b.startAt);
      return dateCmp != 0 ? dateCmp : a.contactName.compareTo(b.contactName);
    });
    return items;
  }
}
