// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:ok_agenda/features/calendar/domain/contacts_gateway.dart';

/// Production [ContactsGateway] backed by `flutter_contacts`.
///
/// This adapter is the only file in the codebase allowed to import
/// `package:flutter_contacts/flutter_contacts.dart`.
final class FlutterContactsGateway implements ContactsGateway {
  const FlutterContactsGateway();

  @override
  Future<bool> hasPermission() async {
    try {
      return await fc.FlutterContacts.permissions.has(fc.PermissionType.read);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      final status = await fc.FlutterContacts.permissions.request(
        fc.PermissionType.read,
      );
      return status == fc.PermissionStatus.granted ||
          status == fc.PermissionStatus.limited;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<ContactBirthday>> fetchBirthdays() async {
    if (!await hasPermission()) {
      return const <ContactBirthday>[];
    }

    try {
      final contacts = await fc.FlutterContacts.getAll(
        properties: const <fc.ContactProperty>{
          fc.ContactProperty.name,
          fc.ContactProperty.event,
        },
      );

      final birthdays = <ContactBirthday>[];
      for (final contact in contacts) {
        final contactId = contact.id;
        final displayName = _resolveDisplayName(contact);
        if (contactId == null || contactId.isEmpty || displayName.isEmpty) {
          continue;
        }

        for (final event in contact.events) {
          if (event.label.label != fc.EventLabel.birthday) {
            continue;
          }
          // Defensive validation for partial/malformed contact birthdays.
          if (event.month < 1 ||
              event.month > 12 ||
              event.day < 1 ||
              event.day > 31) {
            continue;
          }
          final rawYear = event.year;
          final validYear =
              (rawYear != null && rawYear >= 1900 && rawYear <= 2200)
              ? rawYear
              : null;

          birthdays.add(
            ContactBirthday(
              contactId: contactId,
              displayName: displayName,
              month: event.month,
              day: event.day,
              birthYear: validYear,
            ),
          );
          break;
        }
      }

      return birthdays;
    } catch (_) {
      return const <ContactBirthday>[];
    }
  }

  @override
  Future<List<ContactParticipant>> searchContacts(String query) async {
    if (!await hasPermission()) {
      return const <ContactParticipant>[];
    }

    final normalizedQuery = query.trim().toLowerCase();
    try {
      final contacts = await fc.FlutterContacts.getAll(
        properties: const <fc.ContactProperty>{
          fc.ContactProperty.name,
          fc.ContactProperty.email,
        },
      );

      final participants = <ContactParticipant>[];
      for (final contact in contacts) {
        final contactId = contact.id;
        if (contactId == null || contactId.isEmpty || contact.emails.isEmpty) {
          continue;
        }
        final displayName = _resolveDisplayName(contact);
        for (final email in contact.emails) {
          final address = email.address.trim();
          if (address.isEmpty) {
            continue;
          }
          if (normalizedQuery.isEmpty ||
              displayName.toLowerCase().contains(normalizedQuery) ||
              address.toLowerCase().contains(normalizedQuery)) {
            participants.add(
              ContactParticipant(
                contactId: contactId,
                displayName: displayName.isEmpty ? address : displayName,
                email: address,
              ),
            );
          }
        }
      }

      participants.sort((a, b) => a.displayName.compareTo(b.displayName));
      return participants;
    } catch (_) {
      return const <ContactParticipant>[];
    }
  }

  String _resolveDisplayName(fc.Contact contact) {
    final display = contact.displayName?.trim();
    if (display != null && display.isNotEmpty) {
      return display;
    }
    final first = contact.name?.first?.trim() ?? '';
    final last = contact.name?.last?.trim() ?? '';
    return '$first $last'.trim();
  }
}
