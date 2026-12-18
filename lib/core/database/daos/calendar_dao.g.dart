// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_dao.dart';

// ignore_for_file: type=lint
mixin _$CalendarDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalCalendarsTable get localCalendars => attachedDatabase.localCalendars;
  $EventsTable get events => attachedDatabase.events;
  $EventExtensionsTable get eventExtensions => attachedDatabase.eventExtensions;
  $RemindersTable get reminders => attachedDatabase.reminders;
  CalendarDaoManager get managers => CalendarDaoManager(this);
}

class CalendarDaoManager {
  final _$CalendarDaoMixin _db;
  CalendarDaoManager(this._db);
  $$LocalCalendarsTableTableManager get localCalendars =>
      $$LocalCalendarsTableTableManager(
        _db.attachedDatabase,
        _db.localCalendars,
      );
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db.attachedDatabase, _db.events);
  $$EventExtensionsTableTableManager get eventExtensions =>
      $$EventExtensionsTableTableManager(
        _db.attachedDatabase,
        _db.eventExtensions,
      );
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db.attachedDatabase, _db.reminders);
}
