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

  @override
  String get actionUndo => 'Annuler';

  @override
  String get tasksSmartAll => 'Tout';

  @override
  String get tasksSmartToday => 'Aujourd\'hui';

  @override
  String get tasksSmartScheduled => 'Planifiées';

  @override
  String get tasksSmartCompleted => 'Terminées';

  @override
  String get tasksDrawerTitle => 'Listes';

  @override
  String get tasksDrawerOpenSemantic => 'Ouvrir les listes';

  @override
  String get tasksSortSemantic => 'Affichage et tri';

  @override
  String get tasksCustomListsSection => 'Mes listes';

  @override
  String get tasksNewList => 'Nouvelle liste';

  @override
  String get tasksEditList => 'Modifier la liste';

  @override
  String get tasksListNameHint => 'Nom de la liste';

  @override
  String get tasksListColorLabel => 'Couleur';

  @override
  String get tasksListIconLabel => 'Icône';

  @override
  String get tasksListDeleteTitle => 'Supprimer la liste ?';

  @override
  String get tasksListDeleteKeepTasks =>
      'Supprimer la liste et conserver les tâches (Non classées)';

  @override
  String get tasksListDeleteWithTasks =>
      'Supprimer la liste et toutes ses tâches';

  @override
  String get tasksUncategorized => 'Non classées';

  @override
  String get tasksSectionOverdue => 'En retard';

  @override
  String get tasksSectionToday => 'Aujourd\'hui';

  @override
  String get tasksSectionTomorrow => 'Demain';

  @override
  String get tasksSectionUpcoming => 'À venir';

  @override
  String get tasksSectionNoDate => 'Aucune date';

  @override
  String get tasksSectionCompleted => 'Terminées';

  @override
  String tasksSectionHeaderWithCount(String title, int count) {
    return '$title ($count)';
  }

  @override
  String get tasksGroupByTitle => 'Grouper par';

  @override
  String get tasksGroupByDate => 'Par date';

  @override
  String get tasksGroupByList => 'Par liste';

  @override
  String get tasksGroupByPriority => 'Par priorité';

  @override
  String get tasksGroupByNone => 'Aucun';

  @override
  String get tasksSortByTitle => 'Trier par';

  @override
  String get tasksSortByDueDate => 'Date d\'échéance';

  @override
  String get tasksSortByPriority => 'Priorité';

  @override
  String get tasksSortByCreatedAt => 'Date de création';

  @override
  String get tasksSortByAlphabetical => 'Alphabétique';

  @override
  String get tasksSortByManual => 'Ordre manuel';

  @override
  String get tasksFilterShowCompleted => 'Afficher les tâches terminées';

  @override
  String get tasksFilterPriorityTitle => 'Filtrer par priorité';

  @override
  String get tasksFilterAllPriorities => 'Toutes';

  @override
  String get tasksFilterDueTitle => 'Échéance';

  @override
  String get tasksFilterDueAll => 'Toutes';

  @override
  String get tasksFilterDueWithDate => 'Avec échéance';

  @override
  String get tasksFilterDueWithoutDate => 'Sans échéance';

  @override
  String get tasksEmptyTitle => 'Aucune tâche';

  @override
  String get tasksEmptySubtitle =>
      'Appuyez sur + pour ajouter une tâche ou un plan.';

  @override
  String get tasksSwipePostpone => 'Reporter';

  @override
  String get tasksSwipeList => 'Liste';

  @override
  String get tasksPostponeTitle => 'Reporter la tâche';

  @override
  String get tasksPostponeTomorrow => 'Demain';

  @override
  String get tasksPostponeNextWeek => 'Semaine prochaine';

  @override
  String get tasksPostponeThisWeekend => 'Ce week-end';

  @override
  String get tasksPostponePickDate => 'Choisir une date…';

  @override
  String get tasksMoveToListTitle => 'Déplacer vers une liste';

  @override
  String get taskCompletedSnackbar => 'Tâche terminée';

  @override
  String get taskRecurringCompletedSnackbar =>
      'Tâche terminée · prochaine occurrence créée';

  @override
  String get taskDeletedSnackbar => 'Tâche supprimée';

  @override
  String get taskQuickAddTitleHint => 'À faire';

  @override
  String get taskQuickAddDescHint => 'Décrire cette tâche ou ce plan';

  @override
  String get taskQuickAddSetTime => 'Définir l\'heure';

  @override
  String get taskQuickAddMore => 'Plus d\'options';

  @override
  String get taskQuickAddDueTitle => 'Date et heure d\'échéance';

  @override
  String get taskTimeLabel => 'Heure';

  @override
  String get taskAddTime => 'Ajouter une heure';

  @override
  String get taskClearDate => 'Retirer la date';

  @override
  String get taskReminderLabel => 'Rappel';

  @override
  String get taskNoReminder => 'Aucun rappel';

  @override
  String get taskSetReminder => 'Définir un rappel';

  @override
  String get taskClearReminder => 'Supprimer le rappel';

  @override
  String get taskSubtasksTitle => 'Sous-tâches';

  @override
  String get taskAddSubtaskHint => 'Ajouter une sous-tâche';

  @override
  String taskSubtasksProgress(int completed, int total) {
    return '$completed/$total';
  }

  @override
  String get taskListLabel => 'Liste';

  @override
  String get taskConvertToEvent => 'Convertir en événement';

  @override
  String get taskConvertedToEventMessage => 'Tâche convertie en événement';

  @override
  String get taskDuplicatedMessage => 'Tâche dupliquée';

  @override
  String get taskNotFound => 'Tâche introuvable';

  @override
  String get recurrenceWeekdays => 'Jours ouvrés';

  @override
  String get taskReorderSubtaskSemantic => 'Réordonner la sous-tâche';

  @override
  String get taskClearTime => 'Retirer l\'heure';

  @override
  String get taskEditSubtaskTitle => 'Modifier la sous-tâche';

  @override
  String get notesSmartAll => 'Toutes les notes';

  @override
  String get notesSmartPinned => 'Épinglées';

  @override
  String get notesSmartWithReminder => 'Avec rappel';

  @override
  String get notesSmartLinkedCalendar => 'Liées au calendrier';

  @override
  String get notesSectionOthers => 'Autres notes';

  @override
  String get notesDrawerTitle => 'Notes';

  @override
  String get notesDrawerOpenSemantic => 'Ouvrir les dossiers et étiquettes';

  @override
  String get notesLayoutToList => 'Affichage en liste';

  @override
  String get notesLayoutToGrid => 'Affichage en grille';

  @override
  String get notesFoldersSection => 'Dossiers';

  @override
  String get notesTagsSection => 'Étiquettes';

  @override
  String get notesNewFolder => 'Nouveau dossier';

  @override
  String get notesEditFolder => 'Modifier le dossier';

  @override
  String get notesFolderNameHint => 'Nom du dossier';

  @override
  String get notesNoFolder => 'Aucun dossier';

  @override
  String get notesNewTag => 'Nouvelle étiquette';

  @override
  String get notesEditTag => 'Modifier l\'étiquette';

  @override
  String get notesTagNameHint => 'Nom de l\'étiquette';

  @override
  String get notesManageTags => 'Gérer les étiquettes';

  @override
  String get notesSortByUpdated => 'Date de modification';

  @override
  String get notesSortByCreated => 'Date de création';

  @override
  String get notesSortByReminder => 'Date de rappel';

  @override
  String get notesSortByTitle => 'Titre';

  @override
  String get notesEmptyTitle => 'Aucune note';

  @override
  String get notesEmptySubtitle =>
      'Appuyez sur + pour rédiger une note ou une checklist.';

  @override
  String get notesUntitled => 'Note sans titre';

  @override
  String get notePinAction => 'Épingler';

  @override
  String get noteUnpinAction => 'Désépingler';

  @override
  String get noteChangeFolder => 'Changer de dossier';

  @override
  String get noteColorAction => 'Couleur de la note';

  @override
  String get noteColorDefault => 'Par défaut';

  @override
  String get noteConvertToTask => 'Convertir en tâche (À faire)';

  @override
  String get noteConvertedToTaskMessage => 'Note convertie en tâche';

  @override
  String get noteExportAction => 'Partager / Exporter';

  @override
  String get noteExportTitle => 'Exporter la note';

  @override
  String get noteExportMarkdown => 'Copier en Markdown';

  @override
  String get noteExportPlainText => 'Copier en texte brut';

  @override
  String get noteCopiedMessage => 'Contenu copié dans le presse-papiers';

  @override
  String get noteDeletedSnackbar => 'Note supprimée';

  @override
  String get noteDuplicatedMessage => 'Note dupliquée';

  @override
  String get noteTitleHint => 'Titre';

  @override
  String get noteBodyHint => 'Écrire une note…';

  @override
  String get noteHeadingHint => 'Titre de section';

  @override
  String get noteListItemHint => 'Élément de liste';

  @override
  String get noteChecklistItemHint => 'Élément de checklist';

  @override
  String get noteAddChecklistItem => 'Ajouter un élément';

  @override
  String get noteToolbarBold => 'Gras';

  @override
  String get noteToolbarItalic => 'Italique';

  @override
  String get noteToolbarUnderline => 'Souligné';

  @override
  String get noteToolbarHeading1 => 'Titre 1';

  @override
  String get noteToolbarHeading2 => 'Titre 2';

  @override
  String get noteToolbarChecklist => 'Checklist';

  @override
  String get noteToolbarBulletList => 'Liste à puces';

  @override
  String get noteToolbarNumberedList => 'Liste numérotée';

  @override
  String get noteToolbarAddImage => 'Ajouter une image';

  @override
  String get noteReminderAction => 'Rappel de note';

  @override
  String get noteLinkedCalendarBadge => 'Liée au calendrier';

  @override
  String get noteNotFound => 'Note introuvable';

  @override
  String get noteClearFilters => 'Réinitialiser les filtres';

  @override
  String get noteReminderSheetTitle => 'Rappel de note';

  @override
  String get noteReminderInOneHour => 'Dans 1 heure';

  @override
  String get noteReminderTonight => 'Ce soir (18:00)';

  @override
  String get noteReminderTomorrowMorning => 'Demain matin (09:00)';

  @override
  String get noteReminderNextWeek => 'Semaine prochaine';

  @override
  String get noteReminderCustomDateTime => 'Date & heure personnalisées';

  @override
  String get noteReminderDateLabel => 'Date';

  @override
  String get noteReminderTimeLabel => 'Heure';

  @override
  String get noteShowInCalendarLabel => 'Afficher dans le calendrier';

  @override
  String get noteShowInCalendarSubtitle =>
      'Visible dans le Calendrier et Ma journée';

  @override
  String get noteShownInCalendarShort => 'Affiché dans le calendrier';

  @override
  String get noteReminderSavedMessage => 'Rappel enregistré';

  @override
  String get noteReminderDeletedMessage => 'Rappel supprimé';

  @override
  String get noteLinkCalendarAction => 'Lier à un événement ou une date';

  @override
  String get noteLinkCalendarTitle => 'Lien avec le calendrier';

  @override
  String get noteLinkToEventTab => 'Événement';

  @override
  String get noteLinkToDateTab => 'Date';

  @override
  String get noteLinkSearchEventHint => 'Rechercher un événement…';

  @override
  String get noteLinkNoEvents => 'Aucun événement disponible';

  @override
  String get noteLinkPickDate => 'Choisir une date';

  @override
  String get noteLinkRemove => 'Supprimer le lien';

  @override
  String get noteLinkSavedMessage => 'Lien calendrier enregistré';

  @override
  String get noteLinkRemovedMessage => 'Lien calendrier supprimé';

  @override
  String get myDayGoCalendarSemantic => 'Ouvrir le calendrier';

  @override
  String get myDayRefreshWeather => 'Actualiser la météo';

  @override
  String get myDaySyncAction => 'Synchroniser';

  @override
  String get myDayGreetingMorning => 'Bonjour, passez une bonne journée !';

  @override
  String get myDayGreetingAfternoon => 'Bon après-midi !';

  @override
  String get myDayGreetingEvening => 'Bonsoir !';

  @override
  String get myDayGreetingNight => 'Bonne nuit !';

  @override
  String get myDayTomorrowSubtitle => 'Aperçu de votre journée de demain';

  @override
  String get weatherTapToSetup => 'Appuyez pour la météo';

  @override
  String get weatherOfflineUnavailable => 'Météo indisponible hors ligne';

  @override
  String get weatherPermissionDeniedShort =>
      'Localisation refusée · Choisir une ville';

  @override
  String weatherUpdatedAt(String time) {
    return 'Mis à jour à $time';
  }

  @override
  String get weatherMyLocation => 'Ma position';

  @override
  String get weatherDetailTitle => 'Météo du jour';

  @override
  String get weatherDetailTomorrowTitle => 'Prévision de demain';

  @override
  String weatherFeelsLike(String temp) {
    return 'Ressentie $temp';
  }

  @override
  String get weatherMinMaxLabel => 'Min / Max';

  @override
  String get weatherChangeCity => 'Changer de ville';

  @override
  String get weatherUseGps => 'Utiliser ma position GPS';

  @override
  String get weatherSettingsLink => 'Paramètres météo';

  @override
  String get weatherCitySearchTitle => 'Choisir une ville';

  @override
  String get weatherCitySearchHint => 'Rechercher une ville (ex. Paris, Lyon)…';

  @override
  String get weatherCityNoResults => 'Aucune ville trouvée';

  @override
  String get weatherCitySearchError => 'Recherche impossible hors ligne';

  @override
  String get weatherRefreshedMessage => 'Météo actualisée';

  @override
  String get weatherTomorrowForecastLabel => 'Demain';

  @override
  String get weatherUnitLabel => 'Unité de température';

  @override
  String get myDayOverduePostponeAll => 'Tout reporter à aujourd\'hui';

  @override
  String myDayOverduePostponedMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches reportées à aujourd\'hui',
      one: '1 tâche reportée à aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get myDaySectionSchedule => 'Programme du jour';

  @override
  String get myDaySectionTomorrowSchedule => 'Programme de demain';

  @override
  String get myDayEmptyTitle => 'Quelle est votre tâche aujourd\'hui ?';

  @override
  String get myDayEmptySubtitle =>
      'Appuyez sur \"+\" pour noter vos événements.';

  @override
  String get myDayTomorrowEmptyTitle => 'Rien de prévu demain';

  @override
  String get myDayTomorrowEmptySubtitle =>
      'Profitez d\'une journée libre ou appuyez sur \"+\" pour planifier.';

  @override
  String get myDaySwipeUpTomorrowHint =>
      'Faites glisser votre doigt vers le haut pour voir les événements du lendemain';

  @override
  String get myDaySwipeDownTodayHint =>
      'Glisser vers le bas pour revenir à aujourd\'hui';

  @override
  String get weatherWmoClearSky => 'Ciel dégagé';

  @override
  String get weatherWmoMainlyClear => 'Plutôt dégagé';

  @override
  String get weatherWmoPartlyCloudy => 'Éclaircies';

  @override
  String get weatherWmoOvercast => 'Couvert';

  @override
  String get weatherWmoFog => 'Brouillard';

  @override
  String get weatherWmoDepositingRimeFog => 'Brouillard givrant';

  @override
  String get weatherWmoDrizzleLight => 'Bruine légère';

  @override
  String get weatherWmoDrizzleModerate => 'Bruine modérée';

  @override
  String get weatherWmoDrizzleDense => 'Bruine dense';

  @override
  String get weatherWmoFreezingDrizzleLight => 'Bruine verglaçante légère';

  @override
  String get weatherWmoFreezingDrizzleDense => 'Bruine verglaçante dense';

  @override
  String get weatherWmoRainSlight => 'Pluie faible';

  @override
  String get weatherWmoRainModerate => 'Pluie modérée';

  @override
  String get weatherWmoRainHeavy => 'Pluie forte';

  @override
  String get weatherWmoFreezingRainLight => 'Pluie verglaçante légère';

  @override
  String get weatherWmoFreezingRainHeavy => 'Pluie verglaçante forte';

  @override
  String get weatherWmoSnowSlight => 'Neige faible';

  @override
  String get weatherWmoSnowModerate => 'Neige modérée';

  @override
  String get weatherWmoSnowHeavy => 'Neige forte';

  @override
  String get weatherWmoSnowGrains => 'Grains de neige';

  @override
  String get weatherWmoRainShowersSlight => 'Averses faibles';

  @override
  String get weatherWmoRainShowersModerate => 'Averses modérées';

  @override
  String get weatherWmoRainShowersViolent => 'Averses violentes';

  @override
  String get weatherWmoSnowShowersSlight => 'Averses de neige faibles';

  @override
  String get weatherWmoSnowShowersHeavy => 'Averses de neige fortes';

  @override
  String get weatherWmoThunderstorm => 'Orage';

  @override
  String get weatherWmoThunderstormHailSlight => 'Orage avec grêle';

  @override
  String get weatherWmoThunderstormHailHeavy => 'Orage avec forte grêle';

  @override
  String get weatherWmoUnknown => 'Conditions variables';

  @override
  String get permissionContinue => 'Continuer';

  @override
  String get permissionOpenSettings => 'Ouvrir les réglages';

  @override
  String get permissionCalendarTitle => 'Accès aux agendas';

  @override
  String get permissionCalendarRationale =>
      'Ok-Agenda peut synchroniser vos agendas Google, iCloud ou Exchange avec l\'appareil.';

  @override
  String get permissionCalendarDeniedFallback =>
      'L\'application fonctionne à 100 % avec vos agendas locaux (Mon agenda). Vous pouvez activer la synchronisation plus tard dans les réglages.';

  @override
  String get permissionNotificationsTitle => 'Notifications et rappels';

  @override
  String get permissionNotificationsRationale =>
      'Autorisez les notifications pour recevoir vos rappels d\'événements, de tâches et de notes à l\'heure exacte.';

  @override
  String get permissionNotificationsDeniedFallback =>
      'Vos rappels restent visibles dans le Calendrier et Ma journée. Activez les notifications système pour recevoir des alertes.';

  @override
  String get permissionLocationTitle => 'Localisation pour la météo';

  @override
  String get permissionLocationRationale =>
      'Votre position approximative permet d\'afficher la météo locale dans Ma journée.';

  @override
  String get permissionLocationDeniedFallback =>
      'Vous pouvez choisir une ville manuellement pour afficher la météo.';

  @override
  String get permissionContactsTitle => 'Données de contact';

  @override
  String get permissionContactsRationale =>
      'Autorisez l\'accès aux contacts pour afficher les anniversaires dans l\'agenda et suggérer des participants.';

  @override
  String get permissionContactsDeniedFallback =>
      'Les données de contact restent désactivées. Vous pouvez toujours saisir manuellement une adresse e-mail pour les participants.';

  @override
  String get permissionPhotosTitle => 'Photos et caméra';

  @override
  String get permissionPhotosRationale =>
      'Autorisez l\'accès aux photos ou à la caméra pour joindre une image locale à vos événements et notes.';

  @override
  String get permissionPhotosDeniedFallback =>
      'Ouvrez les réglages système pour autoriser l\'accès. Votre note ou événement reste modifiable sans image.';

  @override
  String get searchHint => 'Rechercher';

  @override
  String get searchClear => 'Effacer la recherche';

  @override
  String get searchBack => 'Retour';

  @override
  String get searchTabEvents => 'Événements';

  @override
  String get searchTabTasks => 'À faire';

  @override
  String get searchTabNotes => 'Notes';

  @override
  String searchTabWithCount(String label, int count) {
    return '$label ($count)';
  }

  @override
  String get searchRecentTitle => 'RECHERCHES RÉCENTES';

  @override
  String get searchClearRecent => 'Tout effacer';

  @override
  String get searchRemoveRecent => 'Supprimer cette recherche récente';

  @override
  String get searchUpcomingTitle => 'À VENIR';

  @override
  String get searchRecentNotesTitle => 'NOTES RÉCENTES';

  @override
  String searchNoResults(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get searchEmptyUpcoming =>
      'Tapez un mot-clé pour rechercher dans vos événements, tâches et notes.';

  @override
  String searchSubtaskMatch(String title) {
    return 'Sous-tâche : $title';
  }

  @override
  String get settingsSectionCalendarsHolidays => 'AGENDAS & JOURS FÉRIÉS';

  @override
  String get settingsSectionCalendarDisplay =>
      'PARAMÈTRES D\'AFFICHAGE DE L\'AGENDA';

  @override
  String get settingsSectionTimezone => 'FUSEAU HORAIRE';

  @override
  String get settingsSectionReminders => 'PARAMÈTRES DE RAPPEL';

  @override
  String get settingsSectionContactsWeather => 'CONTACTS & MÉTÉO';

  @override
  String get settingsSectionAppearanceLanguage => 'APPARENCE & LANGUE';

  @override
  String get settingsSectionAbout => 'À PROPOS & LICENCE OPEN SOURCE';

  @override
  String get settingsAccountsCalendars => 'Comptes et agendas';

  @override
  String settingsCalendarsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count agendas',
      one: '1 agenda',
    );
    return '$_temp0';
  }

  @override
  String get settingsHolidaysTitle => 'Jours fériés nationaux/régionaux';

  @override
  String get settingsHolidaysDisabled => 'Désactivés';

  @override
  String get settingsHolidaysFrance => 'France';

  @override
  String get settingsHolidaysFranceAlsace => 'France (Alsace-Moselle)';

  @override
  String get settingsNativeCalendarsSection => 'AGENDAS NATIFS SYNCHRONISÉS';

  @override
  String get settingsLocalCalendarsSection => 'AGENDAS LOCAUX';

  @override
  String get settingsNoNativeCalendars =>
      'Aucun agenda natif synchronisé. Vos agendas locaux fonctionnent 100 % hors-ligne.';

  @override
  String get settingsCalendarDefaultBadge => 'Par défaut';

  @override
  String get settingsCalendarNativeSynced => 'Synchronisé';

  @override
  String get settingsAddLocalCalendar => 'Ajouter un agenda local';

  @override
  String get settingsEditLocalCalendar => 'Modifier l\'agenda local';

  @override
  String get settingsCalendarNameHint => 'Nom de l\'agenda';

  @override
  String get settingsCalendarSetDefault => 'Définir par défaut';

  @override
  String settingsCalendarDeleteConfirm(String name) {
    return 'Supprimer l\'agenda local « $name » ? Ses événements seront également supprimés.';
  }

  @override
  String get settingsAuthorizeCalendarAccess =>
      'Autoriser l\'accès aux agendas';

  @override
  String get settingsHolidaysEnableSwitch => 'Afficher les jours fériés';

  @override
  String get settingsHolidaysCountryTitle => 'Pays';

  @override
  String get settingsHolidaysAlsaceTitle => 'Option Alsace-Moselle';

  @override
  String get settingsHolidaysAlsaceSubtitle =>
      'Ajoute le Vendredi saint et la Saint-Étienne (26 décembre).';

  @override
  String settingsHolidaysPreviewSection(int year) {
    return 'JOURS FÉRIÉS $year';
  }

  @override
  String get settingsShowWeekNumbers => 'Affichage du numéro de semaine';

  @override
  String get settingsShowWeekNumbersSubtitle =>
      'Affiche la colonne des semaines ISO en vue Mois.';

  @override
  String get settingsShowImportantDates =>
      'Afficher les dates importantes en vue mensuelle';

  @override
  String get settingsFirstDayOfWeek => 'Premier jour de la semaine';

  @override
  String get settingsCustomWeekend => 'Personnaliser le week-end';

  @override
  String get settingsWeekendNone => 'Aucun jour sélectionné';

  @override
  String get settingsWeekendHelper =>
      'Sélectionnez de 0 à 3 jours teintés dans le calendrier.';

  @override
  String get settingsWeekendMaxReached => '3 jours maximum';

  @override
  String get weekdayMonday => 'Lundi';

  @override
  String get weekdayTuesday => 'Mardi';

  @override
  String get weekdayWednesday => 'Mercredi';

  @override
  String get weekdayThursday => 'Jeudi';

  @override
  String get weekdayFriday => 'Vendredi';

  @override
  String get weekdaySaturday => 'Samedi';

  @override
  String get weekdaySunday => 'Dimanche';

  @override
  String get settingsLockTimezone => 'Verrouillage fuseau horaire';

  @override
  String get settingsLockTimezoneSubtitle =>
      'Toujours afficher l\'heure et la date de l\'événement dans le fuseau horaire sélectionné.';

  @override
  String get settingsLockedTimezoneLabel => 'Fuseau horaire sélectionné';

  @override
  String get settingsNotificationsTitle => 'Notifications';

  @override
  String get settingsNotificationsBlockedBanner =>
      'Les notifications sont bloquées par le système. Vos rappels restent visibles dans l\'application.';

  @override
  String get settingsDefaultReminder => 'Rappel par défaut';

  @override
  String get settingsReminderNone => 'Aucun';

  @override
  String get settingsAllDayReminder =>
      'Heure de rappel pour les événements d\'une journée entière';

  @override
  String get settingsAllDaySameDay => 'Le jour même';

  @override
  String get settingsAllDayOneDayBefore => '1 jour avant';

  @override
  String get settingsAllDayTwoDaysBefore => '2 jours avant';

  @override
  String settingsAllDayReminderSummary(String dayLabel, String time) {
    return '$dayLabel ($time)';
  }

  @override
  String get settingsAllDayReminderTimeLabel => 'Heure du rappel';

  @override
  String get settingsContactsData => 'Données de contact';

  @override
  String get settingsContactsDataSubtitle =>
      'Affiche les anniversaires des contacts et les détails des participants dans les événements de l\'Agenda.';

  @override
  String get settingsWeatherTitle => 'Météo (Ma journée)';

  @override
  String get settingsWeatherGpsMode => 'Position automatique (GPS)';

  @override
  String get settingsWeatherGpsSubtitle =>
      'Utilise votre position approximative pour afficher la météo locale.';

  @override
  String get settingsWeatherManualMode => 'Ville manuelle';

  @override
  String get settingsWeatherManualUnset => 'Aucune ville configurée';

  @override
  String get settingsWeatherModeSection => 'LOCALISATION MÉTÉO';

  @override
  String get settingsWeatherUnitSection => 'UNITÉ DE TEMPÉRATURE';

  @override
  String get settingsWeatherGpsDeniedHint =>
      'Localisation refusée — choisissez une ville manuellement ci-dessous.';

  @override
  String settingsWeatherSummaryGps(String unit) {
    return 'GPS · $unit';
  }

  @override
  String settingsWeatherSummaryCity(String city, String unit) {
    return '$city · $unit';
  }

  @override
  String get settingsThemeTitle => 'Thème';

  @override
  String get settingsThemeSystem => 'Système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsLanguageTitle => 'Langue';

  @override
  String get settingsLanguageFrench => 'Français';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsAboutVersion => 'Version';

  @override
  String get settingsAboutVersionValue => 'Ok-Agenda v1.0.0';

  @override
  String get settingsAboutLicenseTitle => 'Licence';

  @override
  String get settingsAboutLicenseValue => 'Open Source — EUPL-1.2';

  @override
  String get settingsAboutLicenseSubtitle =>
      'European Union Public Licence v1.2';

  @override
  String get settingsAboutSourceRepoTitle => 'Dépôt source public';

  @override
  String get settingsAboutSourceRepoCopied => 'URL du dépôt copiée';

  @override
  String get settingsAboutOpenMeteoTitle => 'Attribution Open-Meteo';

  @override
  String get settingsAboutOpenMeteoSubtitle =>
      'Données météo fournies par Open-Meteo.com sous licence CC BY 4.0.';

  @override
  String get settingsAboutThirdPartyLicenses => 'Licences tierces';

  @override
  String get settingsAboutThirdPartySubtitle =>
      'Packages open-source intégrés dans Ok-Agenda';

  @override
  String get settingsEuplViewerTitle => 'Licence EUPL-1.2';
}
