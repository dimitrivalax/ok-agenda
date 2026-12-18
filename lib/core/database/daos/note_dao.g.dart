// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'note_dao.dart';

// ignore_for_file: type=lint
mixin _$NoteDaoMixin on DatabaseAccessor<AppDatabase> {
  $NoteFoldersTable get noteFolders => attachedDatabase.noteFolders;
  $NoteTagsTable get noteTags => attachedDatabase.noteTags;
  $LocalCalendarsTable get localCalendars => attachedDatabase.localCalendars;
  $EventsTable get events => attachedDatabase.events;
  $NotesTable get notes => attachedDatabase.notes;
  $NoteTagLinksTable get noteTagLinks => attachedDatabase.noteTagLinks;
  $NoteAttachmentsTable get noteAttachments => attachedDatabase.noteAttachments;
  NoteDaoManager get managers => NoteDaoManager(this);
}

class NoteDaoManager {
  final _$NoteDaoMixin _db;
  NoteDaoManager(this._db);
  $$NoteFoldersTableTableManager get noteFolders =>
      $$NoteFoldersTableTableManager(_db.attachedDatabase, _db.noteFolders);
  $$NoteTagsTableTableManager get noteTags =>
      $$NoteTagsTableTableManager(_db.attachedDatabase, _db.noteTags);
  $$LocalCalendarsTableTableManager get localCalendars =>
      $$LocalCalendarsTableTableManager(
        _db.attachedDatabase,
        _db.localCalendars,
      );
  $$EventsTableTableManager get events =>
      $$EventsTableTableManager(_db.attachedDatabase, _db.events);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db.attachedDatabase, _db.notes);
  $$NoteTagLinksTableTableManager get noteTagLinks =>
      $$NoteTagLinksTableTableManager(_db.attachedDatabase, _db.noteTagLinks);
  $$NoteAttachmentsTableTableManager get noteAttachments =>
      $$NoteAttachmentsTableTableManager(
        _db.attachedDatabase,
        _db.noteAttachments,
      );
}
