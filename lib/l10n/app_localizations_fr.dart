// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Ok-Agenda';

  @override
  String get navEvents => 'Événements';

  @override
  String get navMyDay => 'Ma journée';

  @override
  String get navTasks => 'À faire';

  @override
  String get navNotes => 'Notes';

  @override
  String get calendarViewYear => 'Année';

  @override
  String get calendarViewMonth => 'Mois';

  @override
  String get calendarViewWeek => 'Semaine';

  @override
  String get calendarViewDay => 'Jour';

  @override
  String get calendarViewAgenda => 'Événements';

  @override
  String get actionSearch => 'Rechercher';

  @override
  String get actionFilter => 'Filtrer';

  @override
  String get actionMore => 'Plus d\'options';

  @override
  String get actionAdd => 'Ajouter';

  @override
  String get actionCancel => 'Annuler';

  @override
  String get actionOk => 'OK';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get tomorrow => 'Demain';

  @override
  String get yesterday => 'Hier';

  @override
  String get allDay => 'Journée entière';

  @override
  String get noEvents => 'Aucun événement';

  @override
  String get calendarGoToToday => 'Aller à aujourd\'hui';

  @override
  String get calendarSyncNow => 'Synchroniser maintenant';

  @override
  String get calendarManageCalendars => 'Gérer les agendas';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get searchTitle => 'Recherche';

  @override
  String get calendarSelectMonthYear => 'Sélectionner le mois et l\'année';

  @override
  String get calendarPreviousYear => 'Année précédente';

  @override
  String get calendarNextYear => 'Année suivante';

  @override
  String get calendarSyncCompleted => 'Synchronisation terminée';

  @override
  String get calendarSyncPermissionDenied =>
      'Accès aux agendas natifs non autorisé';

  @override
  String get calendarSyncFailed => 'Échec de la synchronisation';

  @override
  String get filterShowAllEvents => 'Afficher tous les événements';

  @override
  String get filterHideIgnoredEvents => 'Masquer les événements ignorés';

  @override
  String get filterShowTasks => 'Afficher les tâches';

  @override
  String get filterHideTasks => 'Masquer les tâches';

  @override
  String get filterShowNotes => 'Afficher les notes';

  @override
  String get filterHideNotes => 'Masquer les notes';

  @override
  String get filterCalendarsSection => 'Agendas';

  @override
  String get weekNumberSuffix => 'S';

  @override
  String weekNumberSemantic(int weekNumber) {
    return 'Semaine $weekNumber';
  }

  @override
  String get weekRotationTipMessage =>
      'Vous pouvez faire pivoter l\'appareil pour avoir une vue détaillée de votre semaine.';

  @override
  String agendaEventsAfter(String date) {
    return 'Évènements après le $date';
  }

  @override
  String get monthDrawerHandleSemantic => 'Redimensionner la liste du jour';

  @override
  String get allDayToggleExpand => 'Afficher tous les éléments journée entière';

  @override
  String get allDayToggleCollapse => 'Replier le bandeau journée entière';

  @override
  String get recurrenceDaily => 'Tous les jours';

  @override
  String get recurrenceWeekly => 'Toutes les semaines';

  @override
  String get recurrenceMonthly => 'Tous les mois';

  @override
  String get recurrenceYearly => 'Tous les ans';

  @override
  String recurrenceEveryNDays(int count) {
    return 'Tous les $count jours';
  }

  @override
  String recurrenceEveryNWeeks(int count) {
    return 'Toutes les $count semaines';
  }

  @override
  String recurrenceEveryNMonths(int count) {
    return 'Tous les $count mois';
  }

  @override
  String recurrenceEveryNYears(int count) {
    return 'Tous les $count ans';
  }

  @override
  String get taskMarkCompleted => 'Marquer la tâche comme terminée';

  @override
  String get taskMarkIncomplete => 'Marquer la tâche comme à faire';

  @override
  String get noteReminderLabel => 'Rappel de note';

  @override
  String get holidayLabel => 'Jour férié';

  @override
  String get birthdayLabel => 'Anniversaire';

  @override
  String get eventIgnoredLabel => 'Ignoré';

  @override
  String get eventFormTitleNew => 'Ajouter un événement';

  @override
  String get eventDetailTitle => 'Détail de l\'événement';

  @override
  String get taskDetailTitle => 'Détail de la tâche';

  @override
  String get noteEditorTitle => 'Note';

  @override
  String get comingSoonPlaceholder => 'Bientôt disponible';

  @override
  String moreItemsCount(int count) {
    return '+$count';
  }

  @override
  String get eventFormTitleEdit => 'Modifier l\'événement';

  @override
  String get eventFormTitleTask => 'Nouvelle tâche';

  @override
  String get actionSave => 'Enregistrer';

  @override
  String get actionClose => 'Fermer';

  @override
  String get actionEdit => 'Modifier';

  @override
  String get actionDuplicate => 'Dupliquer';

  @override
  String get actionDelete => 'Supprimer';

  @override
  String get actionIgnore => 'Ignorer';

  @override
  String get actionUnignore => 'Ne plus ignorer';

  @override
  String get actionDone => 'Terminer';

  @override
  String get actionCopy => 'Copier';

  @override
  String get eventTypeDefault => 'Par défaut';

  @override
  String get eventTypeBirthday => 'Anniversaires';

  @override
  String get eventTypeImportant => 'Jours importants';

  @override
  String get eventTypeTask => 'À faire';

  @override
  String get eventTitleHint => 'Intitulé';

  @override
  String get eventTitleRequired => 'Veuillez saisir un intitulé';

  @override
  String get eventSelectEmoji => 'Choisir un emoji';

  @override
  String get eventClearEmoji => 'Aucun emoji';

  @override
  String get eventStartLabel => 'Début';

  @override
  String get eventEndLabel => 'Fin';

  @override
  String get eventDueDateLabel => 'Échéance';

  @override
  String get eventRecurrenceLabel => 'Fréquence';

  @override
  String get recurrenceNever => 'Jamais';

  @override
  String get recurrenceCustom => 'Personnalisée…';

  @override
  String get recurrenceCustomTitle => 'Fréquence personnalisée';

  @override
  String get recurrenceEvery => 'Tous les';

  @override
  String recurrenceUnitDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'semaines',
      one: 'semaine',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mois',
      one: 'mois',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitYear(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ans',
      one: 'an',
    );
    return '$_temp0';
  }

  @override
  String get recurrenceOnWeekdays => 'Les jours';

  @override
  String get recurrenceEndsLabel => 'Fin de la récurrence';

  @override
  String get recurrenceEndsNever => 'Jamais';

  @override
  String get recurrenceEndsOnDate => 'À une date';

  @override
  String get recurrenceEndsAfterCount => 'Après un nombre d\'occurrences';

  @override
  String recurrenceOccurrencesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count occurrences',
      one: '1 occurrence',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUntilDate(String date) {
    return 'jusqu\'au $date';
  }

  @override
  String get eventTimezoneLabel => 'Fuseau horaire';

  @override
  String get eventTimezoneSearchHint => 'Rechercher un fuseau horaire…';

  @override
  String get eventRemindersLabel => 'Rappels';

  @override
  String get eventAddReminder => 'Ajouter un rappel';

  @override
  String get eventRemoveReminder => 'Supprimer le rappel';

  @override
  String get eventNoReminders => 'Aucun rappel';

  @override
  String get reminderAtTime => 'À l\'heure de l\'événement';

  @override
  String reminderMinutesBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes avant',
      one: '1 minute avant',
    );
    return '$_temp0';
  }

  @override
  String reminderHoursBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures avant',
      one: '1 heure avant',
    );
    return '$_temp0';
  }

  @override
  String reminderDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours avant',
      one: '1 jour avant',
    );
    return '$_temp0';
  }

  @override
  String get reminderCustom => 'Personnalisé…';

  @override
  String get reminderCustomTitle => 'Rappel personnalisé';

  @override
  String get reminderUnitMinutes => 'Minutes';

  @override
  String get reminderUnitHours => 'Heures';

  @override
  String get reminderUnitDays => 'Jours';

  @override
  String get eventLocationHint => 'Lieu';

  @override
  String get eventLocationCopied => 'Lieu copié dans le presse-papiers';

  @override
  String get eventCalendarLabel => 'Compte / Agenda';

  @override
  String get eventCalendarReadOnly => 'Lecture seule';

  @override
  String get eventPriorityLabel => 'Priorité';

  @override
  String get priorityLow => 'Basse';

  @override
  String get priorityMedium => 'Moyenne';

  @override
  String get priorityHigh => 'Haute';

  @override
  String get eventAttendeesLabel => 'Participants';

  @override
  String get eventAddAttendee => 'Ajouter un participant';

  @override
  String get eventAttendeeEmailHint => 'Adresse e-mail ou recherche contact…';

  @override
  String get eventAttendeeInvalidEmail => 'Adresse e-mail invalide';

  @override
  String eventAttendeeAddEmail(String email) {
    return 'Ajouter « $email »';
  }

  @override
  String get eventContactsPermissionPrompt =>
      'Autoriser l\'accès aux contacts pour rechercher des participants';

  @override
  String get eventContactsPermissionButton => 'Autoriser les contacts';

  @override
  String get eventDescriptionHint => 'Décrire cet événement ou ce plan';

  @override
  String get eventAddImage => 'Ajouter une image';

  @override
  String get eventChangeImage => 'Remplacer l\'image';

  @override
  String get eventRemoveImage => 'Supprimer l\'image';

  @override
  String get mediaSourceGallery => 'Galerie photos';

  @override
  String get mediaSourceCamera => 'Appareil photo';

  @override
  String get eventImageLoadError => 'Image introuvable';

  @override
  String get eventSavedMessage => 'Événement enregistré';

  @override
  String get eventTaskSavedMessage => 'Tâche créée';

  @override
  String get eventDuplicatedMessage => 'Événement dupliqué';

  @override
  String get eventDeletedMessage => 'Événement supprimé';

  @override
  String get eventNotFound => 'Événement introuvable';

  @override
  String get eventLinkedNotesTitle => 'Notes liées';

  @override
  String get eventAddLinkedNote => 'Ajouter une note liée';

  @override
  String get eventNoLinkedNotes => 'Aucune note liée à cet événement';

  @override
  String get eventDeleteConfirmTitle => 'Supprimer l\'événement ?';

  @override
  String get eventDeleteConfirmMessage => 'Cette action est définitive.';

  @override
  String get recurrenceDeleteDialogTitle => 'Supprimer l\'événement récurrent';

  @override
  String get recurrenceEditDialogTitle => 'Modifier l\'événement récurrent';

  @override
  String get recurrenceScopeThisOnly => 'Cette occurrence uniquement';

  @override
  String get recurrenceScopeThisAndFollowing => 'Cet événement et les suivants';

  @override
  String get recurrenceScopeAll => 'Tous les événements';

  @override
  String get eventAttachmentZoomSemantic => 'Agrandir l\'image jointe';
}
