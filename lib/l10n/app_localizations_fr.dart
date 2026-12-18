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
}
