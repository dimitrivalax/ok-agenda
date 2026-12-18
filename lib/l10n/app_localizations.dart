import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// Nom de l'application
  ///
  /// In fr, this message translates to:
  /// **'Ok-Agenda'**
  String get appTitle;

  /// Onglet Calendrier / Événements de la barre de navigation inférieure
  ///
  /// In fr, this message translates to:
  /// **'Événements'**
  String get navEvents;

  /// Onglet Ma journée de la barre de navigation inférieure
  ///
  /// In fr, this message translates to:
  /// **'Ma journée'**
  String get navMyDay;

  /// Onglet À faire de la barre de navigation inférieure
  ///
  /// In fr, this message translates to:
  /// **'À faire'**
  String get navTasks;

  /// Onglet Notes de la barre de navigation inférieure
  ///
  /// In fr, this message translates to:
  /// **'Notes'**
  String get navNotes;

  /// Segment vue Année
  ///
  /// In fr, this message translates to:
  /// **'Année'**
  String get calendarViewYear;

  /// Segment vue Mois
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get calendarViewMonth;

  /// Segment vue Semaine
  ///
  /// In fr, this message translates to:
  /// **'Semaine'**
  String get calendarViewWeek;

  /// Segment vue Jour
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get calendarViewDay;

  /// Segment vue liste Événements
  ///
  /// In fr, this message translates to:
  /// **'Événements'**
  String get calendarViewAgenda;

  /// Infobulle / label du bouton Rechercher
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get actionSearch;

  /// Infobulle / label du bouton Filtrer
  ///
  /// In fr, this message translates to:
  /// **'Filtrer'**
  String get actionFilter;

  /// Infobulle / label du menu Plus d'options
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get actionMore;

  /// Label d'accessibilité du bouton flottant Ajouter
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get actionAdd;

  /// Bouton Annuler
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get actionCancel;

  /// Bouton OK
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// Libellé Aujourd'hui
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get today;

  /// Libellé Demain
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get tomorrow;

  /// Libellé Hier
  ///
  /// In fr, this message translates to:
  /// **'Hier'**
  String get yesterday;

  /// Libellé événement journée entière
  ///
  /// In fr, this message translates to:
  /// **'Journée entière'**
  String get allDay;

  /// État vide lorsqu'aucun élément n'est prévu ce jour
  ///
  /// In fr, this message translates to:
  /// **'Aucun événement'**
  String get noEvents;

  /// Action menu contextuel Aller à aujourd'hui
  ///
  /// In fr, this message translates to:
  /// **'Aller à aujourd\'hui'**
  String get calendarGoToToday;

  /// Action menu contextuel Synchroniser maintenant
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser maintenant'**
  String get calendarSyncNow;

  /// Action menu contextuel Gérer les agendas
  ///
  /// In fr, this message translates to:
  /// **'Gérer les agendas'**
  String get calendarManageCalendars;

  /// Titre Paramètres
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// Titre Recherche
  ///
  /// In fr, this message translates to:
  /// **'Recherche'**
  String get searchTitle;

  /// Titre du sélecteur rapide mois/année
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner le mois et l\'année'**
  String get calendarSelectMonthYear;

  /// Label accessibilité année précédente
  ///
  /// In fr, this message translates to:
  /// **'Année précédente'**
  String get calendarPreviousYear;

  /// Label accessibilité année suivante
  ///
  /// In fr, this message translates to:
  /// **'Année suivante'**
  String get calendarNextYear;

  /// Message après synchronisation native réussie
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation terminée'**
  String get calendarSyncCompleted;

  /// Message si la permission calendrier est refusée
  ///
  /// In fr, this message translates to:
  /// **'Accès aux agendas natifs non autorisé'**
  String get calendarSyncPermissionDenied;

  /// Message d'erreur générique de synchronisation
  ///
  /// In fr, this message translates to:
  /// **'Échec de la synchronisation'**
  String get calendarSyncFailed;

  /// Option filtre afficher tous les événements
  ///
  /// In fr, this message translates to:
  /// **'Afficher tous les événements'**
  String get filterShowAllEvents;

  /// Option filtre masquer les événements ignorés
  ///
  /// In fr, this message translates to:
  /// **'Masquer les événements ignorés'**
  String get filterHideIgnoredEvents;

  /// Option filtre afficher les tâches
  ///
  /// In fr, this message translates to:
  /// **'Afficher les tâches'**
  String get filterShowTasks;

  /// Option filtre masquer les tâches
  ///
  /// In fr, this message translates to:
  /// **'Masquer les tâches'**
  String get filterHideTasks;

  /// Option filtre afficher les notes avec rappel
  ///
  /// In fr, this message translates to:
  /// **'Afficher les notes'**
  String get filterShowNotes;

  /// Option filtre masquer les notes avec rappel
  ///
  /// In fr, this message translates to:
  /// **'Masquer les notes'**
  String get filterHideNotes;

  /// En-tête section Agendas dans le menu Filtre
  ///
  /// In fr, this message translates to:
  /// **'Agendas'**
  String get filterCalendarsSection;

  /// Suffixe compact du numéro de semaine dans la vue Semaine (ex. 51 S)
  ///
  /// In fr, this message translates to:
  /// **'S'**
  String get weekNumberSuffix;

  /// Label sémantique d'un numéro de semaine
  ///
  /// In fr, this message translates to:
  /// **'Semaine {weekNumber}'**
  String weekNumberSemantic(int weekNumber);

  /// Message de la modale d'astuce rotation en vue Semaine
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez faire pivoter l\'appareil pour avoir une vue détaillée de votre semaine.'**
  String get weekRotationTipMessage;

  /// Bouton de pagination future en bas de la vue Événements
  ///
  /// In fr, this message translates to:
  /// **'Évènements après le {date}'**
  String agendaEventsAfter(String date);

  /// Label sémantique de la poignée du tiroir mensuel
  ///
  /// In fr, this message translates to:
  /// **'Redimensionner la liste du jour'**
  String get monthDrawerHandleSemantic;

  /// Label sémantique pour déplier le bandeau journée entière
  ///
  /// In fr, this message translates to:
  /// **'Afficher tous les éléments journée entière'**
  String get allDayToggleExpand;

  /// Label sémantique pour replier le bandeau journée entière
  ///
  /// In fr, this message translates to:
  /// **'Replier le bandeau journée entière'**
  String get allDayToggleCollapse;

  /// Libellé récurrence quotidienne
  ///
  /// In fr, this message translates to:
  /// **'Tous les jours'**
  String get recurrenceDaily;

  /// Libellé récurrence hebdomadaire
  ///
  /// In fr, this message translates to:
  /// **'Toutes les semaines'**
  String get recurrenceWeekly;

  /// Libellé récurrence mensuelle
  ///
  /// In fr, this message translates to:
  /// **'Tous les mois'**
  String get recurrenceMonthly;

  /// Libellé récurrence annuelle
  ///
  /// In fr, this message translates to:
  /// **'Tous les ans'**
  String get recurrenceYearly;

  /// Libellé récurrence tous les N jours
  ///
  /// In fr, this message translates to:
  /// **'Tous les {count} jours'**
  String recurrenceEveryNDays(int count);

  /// Libellé récurrence toutes les N semaines
  ///
  /// In fr, this message translates to:
  /// **'Toutes les {count} semaines'**
  String recurrenceEveryNWeeks(int count);

  /// Libellé récurrence tous les N mois
  ///
  /// In fr, this message translates to:
  /// **'Tous les {count} mois'**
  String recurrenceEveryNMonths(int count);

  /// Libellé récurrence tous les N ans
  ///
  /// In fr, this message translates to:
  /// **'Tous les {count} ans'**
  String recurrenceEveryNYears(int count);

  /// Label sémantique case à cocher tâche
  ///
  /// In fr, this message translates to:
  /// **'Marquer la tâche comme terminée'**
  String get taskMarkCompleted;

  /// Label sémantique décocher tâche
  ///
  /// In fr, this message translates to:
  /// **'Marquer la tâche comme à faire'**
  String get taskMarkIncomplete;

  /// Sous-titre par défaut d'une note avec rappel
  ///
  /// In fr, this message translates to:
  /// **'Rappel de note'**
  String get noteReminderLabel;

  /// Label sémantique jour férié
  ///
  /// In fr, this message translates to:
  /// **'Jour férié'**
  String get holidayLabel;

  /// Label sémantique anniversaire
  ///
  /// In fr, this message translates to:
  /// **'Anniversaire'**
  String get birthdayLabel;

  /// Indication visuelle d'un événement ignoré
  ///
  /// In fr, this message translates to:
  /// **'Ignoré'**
  String get eventIgnoredLabel;

  /// Titre de l'écran d'ajout d'événement
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un événement'**
  String get eventFormTitleNew;

  /// Titre de l'écran de détail d'événement
  ///
  /// In fr, this message translates to:
  /// **'Détail de l\'événement'**
  String get eventDetailTitle;

  /// Titre de l'écran de détail de tâche
  ///
  /// In fr, this message translates to:
  /// **'Détail de la tâche'**
  String get taskDetailTitle;

  /// Titre de l'éditeur de note
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get noteEditorTitle;

  /// Message d'attente pour les écrans des lots suivants
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get comingSoonPlaceholder;

  /// Compteur d'éléments supplémentaires dans une cellule compacte
  ///
  /// In fr, this message translates to:
  /// **'+{count}'**
  String moreItemsCount(int count);

  /// Titre du formulaire de modification d'événement
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'événement'**
  String get eventFormTitleEdit;

  /// Titre du formulaire lorsque le raccourci À faire est actif
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle tâche'**
  String get eventFormTitleTask;

  /// Action enregistrer / valider
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get actionSave;

  /// Action fermer
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get actionClose;

  /// Action modifier
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get actionEdit;

  /// Action dupliquer
  ///
  /// In fr, this message translates to:
  /// **'Dupliquer'**
  String get actionDuplicate;

  /// Action supprimer
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get actionDelete;

  /// Action ignorer un événement
  ///
  /// In fr, this message translates to:
  /// **'Ignorer'**
  String get actionIgnore;

  /// Action réactiver un événement ignoré
  ///
  /// In fr, this message translates to:
  /// **'Ne plus ignorer'**
  String get actionUnignore;

  /// Action terminer
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get actionDone;

  /// Action copier dans le presse-papiers
  ///
  /// In fr, this message translates to:
  /// **'Copier'**
  String get actionCopy;

  /// Type d'événement Honor par défaut
  ///
  /// In fr, this message translates to:
  /// **'Par défaut'**
  String get eventTypeDefault;

  /// Type d'événement Honor Anniversaires
  ///
  /// In fr, this message translates to:
  /// **'Anniversaires'**
  String get eventTypeBirthday;

  /// Type d'événement Honor Jours importants
  ///
  /// In fr, this message translates to:
  /// **'Jours importants'**
  String get eventTypeImportant;

  /// Raccourci type À faire dans le formulaire événement
  ///
  /// In fr, this message translates to:
  /// **'À faire'**
  String get eventTypeTask;

  /// Placeholder du champ intitulé d'événement
  ///
  /// In fr, this message translates to:
  /// **'Intitulé'**
  String get eventTitleHint;

  /// Message de validation lorsque le titre est vide
  ///
  /// In fr, this message translates to:
  /// **'Veuillez saisir un intitulé'**
  String get eventTitleRequired;

  /// Label d'accessibilité et titre du sélecteur d'emoji
  ///
  /// In fr, this message translates to:
  /// **'Choisir un emoji'**
  String get eventSelectEmoji;

  /// Option pour retirer l'emoji sélectionné
  ///
  /// In fr, this message translates to:
  /// **'Aucun emoji'**
  String get eventClearEmoji;

  /// Libellé date/heure de début
  ///
  /// In fr, this message translates to:
  /// **'Début'**
  String get eventStartLabel;

  /// Libellé date/heure de fin
  ///
  /// In fr, this message translates to:
  /// **'Fin'**
  String get eventEndLabel;

  /// Libellé date d'échéance en mode raccourci tâche
  ///
  /// In fr, this message translates to:
  /// **'Échéance'**
  String get eventDueDateLabel;

  /// Libellé champ fréquence / récurrence
  ///
  /// In fr, this message translates to:
  /// **'Fréquence'**
  String get eventRecurrenceLabel;

  /// Aucune récurrence
  ///
  /// In fr, this message translates to:
  /// **'Jamais'**
  String get recurrenceNever;

  /// Option récurrence personnalisée
  ///
  /// In fr, this message translates to:
  /// **'Personnalisée…'**
  String get recurrenceCustom;

  /// Titre du sélecteur de récurrence personnalisée
  ///
  /// In fr, this message translates to:
  /// **'Fréquence personnalisée'**
  String get recurrenceCustomTitle;

  /// Préfixe d'intervalle de récurrence
  ///
  /// In fr, this message translates to:
  /// **'Tous les'**
  String get recurrenceEvery;

  /// Unité jour pour récurrence personnalisée
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{jour} other{jours}}'**
  String recurrenceUnitDay(int count);

  /// Unité semaine pour récurrence personnalisée
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{semaine} other{semaines}}'**
  String recurrenceUnitWeek(int count);

  /// Unité mois pour récurrence personnalisée
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{mois} other{mois}}'**
  String recurrenceUnitMonth(int count);

  /// Unité an pour récurrence personnalisée
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{an} other{ans}}'**
  String recurrenceUnitYear(int count);

  /// Section sélection des jours de la semaine en récurrence hebdomadaire
  ///
  /// In fr, this message translates to:
  /// **'Les jours'**
  String get recurrenceOnWeekdays;

  /// Section fin de la récurrence
  ///
  /// In fr, this message translates to:
  /// **'Fin de la récurrence'**
  String get recurrenceEndsLabel;

  /// Récurrence sans fin
  ///
  /// In fr, this message translates to:
  /// **'Jamais'**
  String get recurrenceEndsNever;

  /// Récurrence terminée à une date donnée
  ///
  /// In fr, this message translates to:
  /// **'À une date'**
  String get recurrenceEndsOnDate;

  /// Récurrence terminée après N occurrences
  ///
  /// In fr, this message translates to:
  /// **'Après un nombre d\'occurrences'**
  String get recurrenceEndsAfterCount;

  /// Nombre d'occurrences d'une récurrence
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 occurrence} other{{count} occurrences}}'**
  String recurrenceOccurrencesCount(int count);

  /// Suffixe date de fin de récurrence
  ///
  /// In fr, this message translates to:
  /// **'jusqu\'au {date}'**
  String recurrenceUntilDate(String date);

  /// Libellé fuseau horaire
  ///
  /// In fr, this message translates to:
  /// **'Fuseau horaire'**
  String get eventTimezoneLabel;

  /// Placeholder de recherche de fuseau horaire IANA
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un fuseau horaire…'**
  String get eventTimezoneSearchHint;

  /// Libellé section rappels
  ///
  /// In fr, this message translates to:
  /// **'Rappels'**
  String get eventRemindersLabel;

  /// Bouton d'ajout d'un rappel
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un rappel'**
  String get eventAddReminder;

  /// Label sémantique de suppression d'un rappel
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le rappel'**
  String get eventRemoveReminder;

  /// Texte affiché quand aucun rappel n'est défini
  ///
  /// In fr, this message translates to:
  /// **'Aucun rappel'**
  String get eventNoReminders;

  /// Rappel à 0 minute avant
  ///
  /// In fr, this message translates to:
  /// **'À l\'heure de l\'événement'**
  String get reminderAtTime;

  /// Rappel N minutes avant
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 minute avant} other{{count} minutes avant}}'**
  String reminderMinutesBefore(int count);

  /// Rappel N heures avant
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 heure avant} other{{count} heures avant}}'**
  String reminderHoursBefore(int count);

  /// Rappel N jours avant
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 jour avant} other{{count} jours avant}}'**
  String reminderDaysBefore(int count);

  /// Option rappel personnalisé
  ///
  /// In fr, this message translates to:
  /// **'Personnalisé…'**
  String get reminderCustom;

  /// Titre dialogue rappel personnalisé
  ///
  /// In fr, this message translates to:
  /// **'Rappel personnalisé'**
  String get reminderCustomTitle;

  /// Unité minutes pour rappel personnalisé
  ///
  /// In fr, this message translates to:
  /// **'Minutes'**
  String get reminderUnitMinutes;

  /// Unité heures pour rappel personnalisé
  ///
  /// In fr, this message translates to:
  /// **'Heures'**
  String get reminderUnitHours;

  /// Unité jours pour rappel personnalisé
  ///
  /// In fr, this message translates to:
  /// **'Jours'**
  String get reminderUnitDays;

  /// Placeholder du champ Lieu
  ///
  /// In fr, this message translates to:
  /// **'Lieu'**
  String get eventLocationHint;

  /// Confirmation de copie du lieu
  ///
  /// In fr, this message translates to:
  /// **'Lieu copié dans le presse-papiers'**
  String get eventLocationCopied;

  /// Libellé du sélecteur de compte/agenda
  ///
  /// In fr, this message translates to:
  /// **'Compte / Agenda'**
  String get eventCalendarLabel;

  /// Indication d'un agenda en lecture seule
  ///
  /// In fr, this message translates to:
  /// **'Lecture seule'**
  String get eventCalendarReadOnly;

  /// Libellé champ priorité
  ///
  /// In fr, this message translates to:
  /// **'Priorité'**
  String get eventPriorityLabel;

  /// Priorité basse
  ///
  /// In fr, this message translates to:
  /// **'Basse'**
  String get priorityLow;

  /// Priorité moyenne
  ///
  /// In fr, this message translates to:
  /// **'Moyenne'**
  String get priorityMedium;

  /// Priorité haute
  ///
  /// In fr, this message translates to:
  /// **'Haute'**
  String get priorityHigh;

  /// Libellé section participants
  ///
  /// In fr, this message translates to:
  /// **'Participants'**
  String get eventAttendeesLabel;

  /// Bouton d'ajout d'un participant
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un participant'**
  String get eventAddAttendee;

  /// Placeholder champ recherche participant ou email libre
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail ou recherche contact…'**
  String get eventAttendeeEmailHint;

  /// Message d'erreur format email invalide
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide'**
  String get eventAttendeeInvalidEmail;

  /// Bouton d'ajout d'une adresse e-mail libre
  ///
  /// In fr, this message translates to:
  /// **'Ajouter « {email} »'**
  String eventAttendeeAddEmail(String email);

  /// Invitation à accorder la permission Contacts
  ///
  /// In fr, this message translates to:
  /// **'Autoriser l\'accès aux contacts pour rechercher des participants'**
  String get eventContactsPermissionPrompt;

  /// Bouton pour demander la permission Contacts
  ///
  /// In fr, this message translates to:
  /// **'Autoriser les contacts'**
  String get eventContactsPermissionButton;

  /// Placeholder champ description de l'événement
  ///
  /// In fr, this message translates to:
  /// **'Décrire cet événement ou ce plan'**
  String get eventDescriptionHint;

  /// Bouton d'ajout d'image jointe
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une image'**
  String get eventAddImage;

  /// Bouton pour remplacer l'image jointe
  ///
  /// In fr, this message translates to:
  /// **'Remplacer l\'image'**
  String get eventChangeImage;

  /// Label sémantique de suppression de l'image jointe
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l\'image'**
  String get eventRemoveImage;

  /// Option Galerie dans le sélecteur d'image
  ///
  /// In fr, this message translates to:
  /// **'Galerie photos'**
  String get mediaSourceGallery;

  /// Option Caméra dans le sélecteur d'image
  ///
  /// In fr, this message translates to:
  /// **'Appareil photo'**
  String get mediaSourceCamera;

  /// Message si l'image locale ne peut pas être chargée
  ///
  /// In fr, this message translates to:
  /// **'Image introuvable'**
  String get eventImageLoadError;

  /// Confirmation après enregistrement d'un événement
  ///
  /// In fr, this message translates to:
  /// **'Événement enregistré'**
  String get eventSavedMessage;

  /// Confirmation après création via raccourci À faire
  ///
  /// In fr, this message translates to:
  /// **'Tâche créée'**
  String get eventTaskSavedMessage;

  /// Confirmation après duplication d'un événement
  ///
  /// In fr, this message translates to:
  /// **'Événement dupliqué'**
  String get eventDuplicatedMessage;

  /// Confirmation après suppression d'un événement
  ///
  /// In fr, this message translates to:
  /// **'Événement supprimé'**
  String get eventDeletedMessage;

  /// Message lorsque l'événement demandé n'existe pas ou a été supprimé
  ///
  /// In fr, this message translates to:
  /// **'Événement introuvable'**
  String get eventNotFound;

  /// Titre section Notes liées sur la fiche détail
  ///
  /// In fr, this message translates to:
  /// **'Notes liées'**
  String get eventLinkedNotesTitle;

  /// Bouton d'ajout d'une note liée sur la fiche détail
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une note liée'**
  String get eventAddLinkedNote;

  /// État vide de la section Notes liées
  ///
  /// In fr, this message translates to:
  /// **'Aucune note liée à cet événement'**
  String get eventNoLinkedNotes;

  /// Titre dialogue confirmation suppression événement unique
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l\'événement ?'**
  String get eventDeleteConfirmTitle;

  /// Message dialogue confirmation suppression événement unique
  ///
  /// In fr, this message translates to:
  /// **'Cette action est définitive.'**
  String get eventDeleteConfirmMessage;

  /// Titre dialogue suppression événement récurrent
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l\'événement récurrent'**
  String get recurrenceDeleteDialogTitle;

  /// Titre dialogue modification événement récurrent
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'événement récurrent'**
  String get recurrenceEditDialogTitle;

  /// Portée récurrence : cette occurrence uniquement
  ///
  /// In fr, this message translates to:
  /// **'Cette occurrence uniquement'**
  String get recurrenceScopeThisOnly;

  /// Portée récurrence : cet événement et les suivants
  ///
  /// In fr, this message translates to:
  /// **'Cet événement et les suivants'**
  String get recurrenceScopeThisAndFollowing;

  /// Portée récurrence : toute la série
  ///
  /// In fr, this message translates to:
  /// **'Tous les événements'**
  String get recurrenceScopeAll;

  /// Label sémantique pour ouvrir l'image en plein écran
  ///
  /// In fr, this message translates to:
  /// **'Agrandir l\'image jointe'**
  String get eventAttachmentZoomSemantic;

  /// Action d'annulation dans une SnackBar (Undo)
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get actionUndo;

  /// Vue intelligente Tout dans À faire
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get tasksSmartAll;

  /// Vue intelligente Aujourd'hui dans À faire
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get tasksSmartToday;

  /// Vue intelligente Planifiées dans À faire
  ///
  /// In fr, this message translates to:
  /// **'Planifiées'**
  String get tasksSmartScheduled;

  /// Vue intelligente Terminées dans À faire
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get tasksSmartCompleted;

  /// En-tête du tiroir latéral des listes de tâches
  ///
  /// In fr, this message translates to:
  /// **'Listes'**
  String get tasksDrawerTitle;

  /// Infobulle du bouton tiroir de listes
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les listes'**
  String get tasksDrawerOpenSemantic;

  /// Infobulle du bouton tri et groupement
  ///
  /// In fr, this message translates to:
  /// **'Affichage et tri'**
  String get tasksSortSemantic;

  /// En-tête des listes personnalisées dans le tiroir
  ///
  /// In fr, this message translates to:
  /// **'Mes listes'**
  String get tasksCustomListsSection;

  /// Bouton et titre de création de liste de tâches
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle liste'**
  String get tasksNewList;

  /// Titre dialogue de modification d'une liste
  ///
  /// In fr, this message translates to:
  /// **'Modifier la liste'**
  String get tasksEditList;

  /// Placeholder nom de liste de tâches
  ///
  /// In fr, this message translates to:
  /// **'Nom de la liste'**
  String get tasksListNameHint;

  /// Libellé choix couleur d'une liste
  ///
  /// In fr, this message translates to:
  /// **'Couleur'**
  String get tasksListColorLabel;

  /// Libellé choix icône d'une liste
  ///
  /// In fr, this message translates to:
  /// **'Icône'**
  String get tasksListIconLabel;

  /// Titre dialogue suppression de liste
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la liste ?'**
  String get tasksListDeleteTitle;

  /// Option suppression liste en conservant les tâches
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la liste et conserver les tâches (Non classées)'**
  String get tasksListDeleteKeepTasks;

  /// Option suppression liste avec ses tâches
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la liste et toutes ses tâches'**
  String get tasksListDeleteWithTasks;

  /// Libellé tâches sans liste
  ///
  /// In fr, this message translates to:
  /// **'Non classées'**
  String get tasksUncategorized;

  /// Section tâches en retard
  ///
  /// In fr, this message translates to:
  /// **'En retard'**
  String get tasksSectionOverdue;

  /// Section tâches d'aujourd'hui
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get tasksSectionToday;

  /// Section tâches de demain
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get tasksSectionTomorrow;

  /// Section tâches à venir
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get tasksSectionUpcoming;

  /// Section tâches sans échéance
  ///
  /// In fr, this message translates to:
  /// **'Aucune date'**
  String get tasksSectionNoDate;

  /// Section tâches terminées
  ///
  /// In fr, this message translates to:
  /// **'Terminées'**
  String get tasksSectionCompleted;

  /// En-tête de section repliable avec compteur entre parenthèses
  ///
  /// In fr, this message translates to:
  /// **'{title} ({count})'**
  String tasksSectionHeaderWithCount(String title, int count);

  /// En-tête choix du groupement
  ///
  /// In fr, this message translates to:
  /// **'Grouper par'**
  String get tasksGroupByTitle;

  /// Groupement par date
  ///
  /// In fr, this message translates to:
  /// **'Par date'**
  String get tasksGroupByDate;

  /// Groupement par liste
  ///
  /// In fr, this message translates to:
  /// **'Par liste'**
  String get tasksGroupByList;

  /// Groupement par priorité
  ///
  /// In fr, this message translates to:
  /// **'Par priorité'**
  String get tasksGroupByPriority;

  /// Sans groupement
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get tasksGroupByNone;

  /// En-tête choix du tri
  ///
  /// In fr, this message translates to:
  /// **'Trier par'**
  String get tasksSortByTitle;

  /// Tri par date d'échéance
  ///
  /// In fr, this message translates to:
  /// **'Date d\'échéance'**
  String get tasksSortByDueDate;

  /// Tri par priorité
  ///
  /// In fr, this message translates to:
  /// **'Priorité'**
  String get tasksSortByPriority;

  /// Tri par date de création
  ///
  /// In fr, this message translates to:
  /// **'Date de création'**
  String get tasksSortByCreatedAt;

  /// Tri alphabétique
  ///
  /// In fr, this message translates to:
  /// **'Alphabétique'**
  String get tasksSortByAlphabetical;

  /// Tri par ordre manuel
  ///
  /// In fr, this message translates to:
  /// **'Ordre manuel'**
  String get tasksSortByManual;

  /// Option filtre afficher terminées
  ///
  /// In fr, this message translates to:
  /// **'Afficher les tâches terminées'**
  String get tasksFilterShowCompleted;

  /// Section filtre priorité
  ///
  /// In fr, this message translates to:
  /// **'Filtrer par priorité'**
  String get tasksFilterPriorityTitle;

  /// Toutes les priorités
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get tasksFilterAllPriorities;

  /// Section filtre échéance
  ///
  /// In fr, this message translates to:
  /// **'Échéance'**
  String get tasksFilterDueTitle;

  /// Avec ou sans échéance
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get tasksFilterDueAll;

  /// Uniquement avec échéance
  ///
  /// In fr, this message translates to:
  /// **'Avec échéance'**
  String get tasksFilterDueWithDate;

  /// Uniquement sans échéance
  ///
  /// In fr, this message translates to:
  /// **'Sans échéance'**
  String get tasksFilterDueWithoutDate;

  /// Titre état vide de l'écran À faire
  ///
  /// In fr, this message translates to:
  /// **'Aucune tâche'**
  String get tasksEmptyTitle;

  /// Sous-titre état vide de l'écran À faire
  ///
  /// In fr, this message translates to:
  /// **'Appuyez sur + pour ajouter une tâche ou un plan.'**
  String get tasksEmptySubtitle;

  /// Action swipe Reporter
  ///
  /// In fr, this message translates to:
  /// **'Reporter'**
  String get tasksSwipePostpone;

  /// Action swipe changer de liste
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get tasksSwipeList;

  /// Titre menu rapide Reporter
  ///
  /// In fr, this message translates to:
  /// **'Reporter la tâche'**
  String get tasksPostponeTitle;

  /// Option reporter à demain
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get tasksPostponeTomorrow;

  /// Option reporter à la semaine prochaine
  ///
  /// In fr, this message translates to:
  /// **'Semaine prochaine'**
  String get tasksPostponeNextWeek;

  /// Option raccourci ce week-end
  ///
  /// In fr, this message translates to:
  /// **'Ce week-end'**
  String get tasksPostponeThisWeekend;

  /// Option choisir une date personnalisée
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date…'**
  String get tasksPostponePickDate;

  /// Titre sélecteur déplacement vers liste
  ///
  /// In fr, this message translates to:
  /// **'Déplacer vers une liste'**
  String get tasksMoveToListTitle;

  /// SnackBar après cochage d'une tâche
  ///
  /// In fr, this message translates to:
  /// **'Tâche terminée'**
  String get taskCompletedSnackbar;

  /// SnackBar après cochage d'une tâche récurrente
  ///
  /// In fr, this message translates to:
  /// **'Tâche terminée · prochaine occurrence créée'**
  String get taskRecurringCompletedSnackbar;

  /// SnackBar après suppression d'une tâche
  ///
  /// In fr, this message translates to:
  /// **'Tâche supprimée'**
  String get taskDeletedSnackbar;

  /// Placeholder champ titre ajout rapide tâche
  ///
  /// In fr, this message translates to:
  /// **'À faire'**
  String get taskQuickAddTitleHint;

  /// Placeholder champ description ajout rapide tâche
  ///
  /// In fr, this message translates to:
  /// **'Décrire cette tâche ou ce plan'**
  String get taskQuickAddDescHint;

  /// Bouton pilule Définir l'heure dans ajout rapide
  ///
  /// In fr, this message translates to:
  /// **'Définir l\'heure'**
  String get taskQuickAddSetTime;

  /// Label accessibilité pilule •••
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get taskQuickAddMore;

  /// Titre feuille choix date/heure dans ajout rapide
  ///
  /// In fr, this message translates to:
  /// **'Date et heure d\'échéance'**
  String get taskQuickAddDueTitle;

  /// Libellé champ Heure
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get taskTimeLabel;

  /// Action ajouter une heure à une tâche
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une heure'**
  String get taskAddTime;

  /// Action supprimer la date d'échéance
  ///
  /// In fr, this message translates to:
  /// **'Retirer la date'**
  String get taskClearDate;

  /// Libellé champ Rappel sur une tâche
  ///
  /// In fr, this message translates to:
  /// **'Rappel'**
  String get taskReminderLabel;

  /// Aucun rappel défini sur la tâche
  ///
  /// In fr, this message translates to:
  /// **'Aucun rappel'**
  String get taskNoReminder;

  /// Action définir un rappel sur la tâche
  ///
  /// In fr, this message translates to:
  /// **'Définir un rappel'**
  String get taskSetReminder;

  /// Action effacer le rappel de la tâche
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le rappel'**
  String get taskClearReminder;

  /// Titre section sous-tâches
  ///
  /// In fr, this message translates to:
  /// **'Sous-tâches'**
  String get taskSubtasksTitle;

  /// Placeholder champ ajout sous-tâche
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une sous-tâche'**
  String get taskAddSubtaskHint;

  /// Compteur de progression des sous-tâches
  ///
  /// In fr, this message translates to:
  /// **'{completed}/{total}'**
  String taskSubtasksProgress(int completed, int total);

  /// Libellé champ Liste / Catégorie
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get taskListLabel;

  /// Action menu convertir la tâche en événement
  ///
  /// In fr, this message translates to:
  /// **'Convertir en événement'**
  String get taskConvertToEvent;

  /// SnackBar confirmation conversion en événement
  ///
  /// In fr, this message translates to:
  /// **'Tâche convertie en événement'**
  String get taskConvertedToEventMessage;

  /// SnackBar confirmation duplication de tâche
  ///
  /// In fr, this message translates to:
  /// **'Tâche dupliquée'**
  String get taskDuplicatedMessage;

  /// Message si la tâche demandée n'existe pas
  ///
  /// In fr, this message translates to:
  /// **'Tâche introuvable'**
  String get taskNotFound;

  /// Preset récurrence jours ouvrés (lundi au vendredi)
  ///
  /// In fr, this message translates to:
  /// **'Jours ouvrés'**
  String get recurrenceWeekdays;

  /// Label sémantique poignée de réordonnancement sous-tâche
  ///
  /// In fr, this message translates to:
  /// **'Réordonner la sous-tâche'**
  String get taskReorderSubtaskSemantic;

  /// Action supprimer l'heure d'échéance tout en conservant la date
  ///
  /// In fr, this message translates to:
  /// **'Retirer l\'heure'**
  String get taskClearTime;

  /// Titre dialogue de modification d'une sous-tâche
  ///
  /// In fr, this message translates to:
  /// **'Modifier la sous-tâche'**
  String get taskEditSubtaskTitle;

  /// Vue intelligente Toutes les notes
  ///
  /// In fr, this message translates to:
  /// **'Toutes les notes'**
  String get notesSmartAll;

  /// Vue intelligente et section Épinglées
  ///
  /// In fr, this message translates to:
  /// **'Épinglées'**
  String get notesSmartPinned;

  /// Vue intelligente et filtre rapide Avec rappel
  ///
  /// In fr, this message translates to:
  /// **'Avec rappel'**
  String get notesSmartWithReminder;

  /// Vue intelligente notes liées au calendrier
  ///
  /// In fr, this message translates to:
  /// **'Liées au calendrier'**
  String get notesSmartLinkedCalendar;

  /// En-tête section Autres notes sous Épinglées
  ///
  /// In fr, this message translates to:
  /// **'Autres notes'**
  String get notesSectionOthers;

  /// Titre du tiroir latéral des dossiers de notes
  ///
  /// In fr, this message translates to:
  /// **'Notes'**
  String get notesDrawerTitle;

  /// Infobulle du bouton tiroir de notes
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les dossiers et étiquettes'**
  String get notesDrawerOpenSemantic;

  /// Infobulle basculer vers affichage liste
  ///
  /// In fr, this message translates to:
  /// **'Affichage en liste'**
  String get notesLayoutToList;

  /// Infobulle basculer vers affichage grille
  ///
  /// In fr, this message translates to:
  /// **'Affichage en grille'**
  String get notesLayoutToGrid;

  /// En-tête section dossiers dans le tiroir
  ///
  /// In fr, this message translates to:
  /// **'Dossiers'**
  String get notesFoldersSection;

  /// En-tête section étiquettes dans le tiroir
  ///
  /// In fr, this message translates to:
  /// **'Étiquettes'**
  String get notesTagsSection;

  /// Bouton et dialogue création de dossier
  ///
  /// In fr, this message translates to:
  /// **'Nouveau dossier'**
  String get notesNewFolder;

  /// Dialogue modification de dossier
  ///
  /// In fr, this message translates to:
  /// **'Modifier le dossier'**
  String get notesEditFolder;

  /// Placeholder nom du dossier
  ///
  /// In fr, this message translates to:
  /// **'Nom du dossier'**
  String get notesFolderNameHint;

  /// Option note sans dossier
  ///
  /// In fr, this message translates to:
  /// **'Aucun dossier'**
  String get notesNoFolder;

  /// Bouton et dialogue création d'étiquette
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle étiquette'**
  String get notesNewTag;

  /// Dialogue modification d'étiquette
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'étiquette'**
  String get notesEditTag;

  /// Placeholder nom d'étiquette
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'étiquette'**
  String get notesTagNameHint;

  /// Option menu gérer les étiquettes
  ///
  /// In fr, this message translates to:
  /// **'Gérer les étiquettes'**
  String get notesManageTags;

  /// Tri par date de modification
  ///
  /// In fr, this message translates to:
  /// **'Date de modification'**
  String get notesSortByUpdated;

  /// Tri par date de création
  ///
  /// In fr, this message translates to:
  /// **'Date de création'**
  String get notesSortByCreated;

  /// Tri par date de rappel
  ///
  /// In fr, this message translates to:
  /// **'Date de rappel'**
  String get notesSortByReminder;

  /// Tri alphabétique par titre
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get notesSortByTitle;

  /// Titre état vide de l'écran Notes
  ///
  /// In fr, this message translates to:
  /// **'Aucune note'**
  String get notesEmptyTitle;

  /// Sous-titre état vide de l'écran Notes
  ///
  /// In fr, this message translates to:
  /// **'Appuyez sur + pour rédiger une note ou une checklist.'**
  String get notesEmptySubtitle;

  /// Titre de repli d'une note sans titre
  ///
  /// In fr, this message translates to:
  /// **'Note sans titre'**
  String get notesUntitled;

  /// Action épingler la note
  ///
  /// In fr, this message translates to:
  /// **'Épingler'**
  String get notePinAction;

  /// Action désépingler la note
  ///
  /// In fr, this message translates to:
  /// **'Désépingler'**
  String get noteUnpinAction;

  /// Action déplacer vers un dossier
  ///
  /// In fr, this message translates to:
  /// **'Changer de dossier'**
  String get noteChangeFolder;

  /// Action changer la couleur d'accent de la note
  ///
  /// In fr, this message translates to:
  /// **'Couleur de la note'**
  String get noteColorAction;

  /// Option couleur par défaut sans teinte
  ///
  /// In fr, this message translates to:
  /// **'Par défaut'**
  String get noteColorDefault;

  /// Action convertir une note/checklist en tâche
  ///
  /// In fr, this message translates to:
  /// **'Convertir en tâche (À faire)'**
  String get noteConvertToTask;

  /// SnackBar confirmation conversion en tâche
  ///
  /// In fr, this message translates to:
  /// **'Note convertie en tâche'**
  String get noteConvertedToTaskMessage;

  /// Action exporter en Markdown ou texte
  ///
  /// In fr, this message translates to:
  /// **'Partager / Exporter'**
  String get noteExportAction;

  /// Titre feuille d'export de la note
  ///
  /// In fr, this message translates to:
  /// **'Exporter la note'**
  String get noteExportTitle;

  /// Bouton copier au format Markdown
  ///
  /// In fr, this message translates to:
  /// **'Copier en Markdown'**
  String get noteExportMarkdown;

  /// Bouton copier au format texte brut
  ///
  /// In fr, this message translates to:
  /// **'Copier en texte brut'**
  String get noteExportPlainText;

  /// SnackBar confirmation copie export
  ///
  /// In fr, this message translates to:
  /// **'Contenu copié dans le presse-papiers'**
  String get noteCopiedMessage;

  /// SnackBar après suppression d'une note
  ///
  /// In fr, this message translates to:
  /// **'Note supprimée'**
  String get noteDeletedSnackbar;

  /// SnackBar après duplication d'une note
  ///
  /// In fr, this message translates to:
  /// **'Note dupliquée'**
  String get noteDuplicatedMessage;

  /// Placeholder champ titre dans l'éditeur de note
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get noteTitleHint;

  /// Placeholder corps d'une note
  ///
  /// In fr, this message translates to:
  /// **'Écrire une note…'**
  String get noteBodyHint;

  /// Placeholder bloc titre H1/H2
  ///
  /// In fr, this message translates to:
  /// **'Titre de section'**
  String get noteHeadingHint;

  /// Placeholder élément de liste
  ///
  /// In fr, this message translates to:
  /// **'Élément de liste'**
  String get noteListItemHint;

  /// Placeholder élément de checklist
  ///
  /// In fr, this message translates to:
  /// **'Élément de checklist'**
  String get noteChecklistItemHint;

  /// Action ajouter un élément à une liste ou checklist
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un élément'**
  String get noteAddChecklistItem;

  /// Bouton barre d'outils Gras
  ///
  /// In fr, this message translates to:
  /// **'Gras'**
  String get noteToolbarBold;

  /// Bouton barre d'outils Italique
  ///
  /// In fr, this message translates to:
  /// **'Italique'**
  String get noteToolbarItalic;

  /// Bouton barre d'outils Souligné
  ///
  /// In fr, this message translates to:
  /// **'Souligné'**
  String get noteToolbarUnderline;

  /// Bouton barre d'outils H1
  ///
  /// In fr, this message translates to:
  /// **'Titre 1'**
  String get noteToolbarHeading1;

  /// Bouton barre d'outils H2
  ///
  /// In fr, this message translates to:
  /// **'Titre 2'**
  String get noteToolbarHeading2;

  /// Bouton barre d'outils Checklist
  ///
  /// In fr, this message translates to:
  /// **'Checklist'**
  String get noteToolbarChecklist;

  /// Bouton barre d'outils Liste à puces
  ///
  /// In fr, this message translates to:
  /// **'Liste à puces'**
  String get noteToolbarBulletList;

  /// Bouton barre d'outils Liste numérotée
  ///
  /// In fr, this message translates to:
  /// **'Liste numérotée'**
  String get noteToolbarNumberedList;

  /// Bouton barre d'outils Ajouter une image
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une image'**
  String get noteToolbarAddImage;

  /// Infobulle bouton rappel dans l'éditeur
  ///
  /// In fr, this message translates to:
  /// **'Rappel de note'**
  String get noteReminderAction;

  /// Badge note liée au calendrier
  ///
  /// In fr, this message translates to:
  /// **'Liée au calendrier'**
  String get noteLinkedCalendarBadge;

  /// Message si la note demandée n'existe pas
  ///
  /// In fr, this message translates to:
  /// **'Note introuvable'**
  String get noteNotFound;

  /// Bouton effacer les filtres actifs
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser les filtres'**
  String get noteClearFilters;

  /// Titre du bottom sheet de rappel de note
  ///
  /// In fr, this message translates to:
  /// **'Rappel de note'**
  String get noteReminderSheetTitle;

  /// Raccourci rappel dans 1 heure
  ///
  /// In fr, this message translates to:
  /// **'Dans 1 heure'**
  String get noteReminderInOneHour;

  /// Raccourci rappel ce soir à 18:00
  ///
  /// In fr, this message translates to:
  /// **'Ce soir (18:00)'**
  String get noteReminderTonight;

  /// Raccourci rappel demain matin à 09:00
  ///
  /// In fr, this message translates to:
  /// **'Demain matin (09:00)'**
  String get noteReminderTomorrowMorning;

  /// Raccourci rappel la semaine prochaine
  ///
  /// In fr, this message translates to:
  /// **'Semaine prochaine'**
  String get noteReminderNextWeek;

  /// Raccourci date et heure personnalisées
  ///
  /// In fr, this message translates to:
  /// **'Date & heure personnalisées'**
  String get noteReminderCustomDateTime;

  /// Libellé date du rappel
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get noteReminderDateLabel;

  /// Libellé heure du rappel
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get noteReminderTimeLabel;

  /// Switch afficher la note dans le calendrier et Ma journée
  ///
  /// In fr, this message translates to:
  /// **'Afficher dans le calendrier'**
  String get noteShowInCalendarLabel;

  /// Sous-titre du switch afficher dans le calendrier
  ///
  /// In fr, this message translates to:
  /// **'Visible dans le Calendrier et Ma journée'**
  String get noteShowInCalendarSubtitle;

  /// Texte court dans le chip rappel lorsque affiché dans le calendrier
  ///
  /// In fr, this message translates to:
  /// **'Affiché dans le calendrier'**
  String get noteShownInCalendarShort;

  /// SnackBar après enregistrement du rappel de note
  ///
  /// In fr, this message translates to:
  /// **'Rappel enregistré'**
  String get noteReminderSavedMessage;

  /// SnackBar après suppression du rappel de note
  ///
  /// In fr, this message translates to:
  /// **'Rappel supprimé'**
  String get noteReminderDeletedMessage;

  /// Option menu pour lier la note à un événement ou une date
  ///
  /// In fr, this message translates to:
  /// **'Lier à un événement ou une date'**
  String get noteLinkCalendarAction;

  /// Titre du bottom sheet lien calendrier
  ///
  /// In fr, this message translates to:
  /// **'Lien avec le calendrier'**
  String get noteLinkCalendarTitle;

  /// Onglet lier à un événement
  ///
  /// In fr, this message translates to:
  /// **'Événement'**
  String get noteLinkToEventTab;

  /// Onglet lier à une date
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get noteLinkToDateTab;

  /// Placeholder recherche d'événement à lier
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un événement…'**
  String get noteLinkSearchEventHint;

  /// État vide sélecteur d'événement
  ///
  /// In fr, this message translates to:
  /// **'Aucun événement disponible'**
  String get noteLinkNoEvents;

  /// Action choisir une date liée
  ///
  /// In fr, this message translates to:
  /// **'Choisir une date'**
  String get noteLinkPickDate;

  /// Bouton supprimer le lien calendrier d'une note
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le lien'**
  String get noteLinkRemove;

  /// SnackBar confirmation lien calendrier enregistré
  ///
  /// In fr, this message translates to:
  /// **'Lien calendrier enregistré'**
  String get noteLinkSavedMessage;

  /// SnackBar confirmation lien calendrier supprimé
  ///
  /// In fr, this message translates to:
  /// **'Lien calendrier supprimé'**
  String get noteLinkRemovedMessage;

  /// Label sémantique du bouton Calendrier dans l'AppBar de Ma journée
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le calendrier'**
  String get myDayGoCalendarSemantic;

  /// Action menu Actualiser la météo
  ///
  /// In fr, this message translates to:
  /// **'Actualiser la météo'**
  String get myDayRefreshWeather;

  /// Action menu Synchroniser dans Ma journée
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser'**
  String get myDaySyncAction;

  /// Salutation matinale (05:00 - 11:59)
  ///
  /// In fr, this message translates to:
  /// **'Bonjour, passez une bonne journée !'**
  String get myDayGreetingMorning;

  /// Salutation après-midi (12:00 - 17:59)
  ///
  /// In fr, this message translates to:
  /// **'Bon après-midi !'**
  String get myDayGreetingAfternoon;

  /// Salutation soirée (18:00 - 21:59)
  ///
  /// In fr, this message translates to:
  /// **'Bonsoir !'**
  String get myDayGreetingEvening;

  /// Salutation nuit (22:00 - 04:59)
  ///
  /// In fr, this message translates to:
  /// **'Bonne nuit !'**
  String get myDayGreetingNight;

  /// Message principal dans la bannière de la vue Demain
  ///
  /// In fr, this message translates to:
  /// **'Aperçu de votre journée de demain'**
  String get myDayTomorrowSubtitle;

  /// Invite affichée quand la météo n'est pas encore configurée
  ///
  /// In fr, this message translates to:
  /// **'Appuyez pour la météo'**
  String get weatherTapToSetup;

  /// Message hors-ligne sans cache météo disponible
  ///
  /// In fr, this message translates to:
  /// **'Météo indisponible hors ligne'**
  String get weatherOfflineUnavailable;

  /// Message affiché quand la permission GPS est refusée
  ///
  /// In fr, this message translates to:
  /// **'Localisation refusée · Choisir une ville'**
  String get weatherPermissionDeniedShort;

  /// Horodatage de dernière mise à jour météo en cache
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour à {time}'**
  String weatherUpdatedAt(String time);

  /// Libellé de localisation GPS par défaut quand la ville n'est pas résolue
  ///
  /// In fr, this message translates to:
  /// **'Ma position'**
  String get weatherMyLocation;

  /// Titre de la feuille détail météo
  ///
  /// In fr, this message translates to:
  /// **'Météo du jour'**
  String get weatherDetailTitle;

  /// Titre de la feuille détail météo en vue Demain
  ///
  /// In fr, this message translates to:
  /// **'Prévision de demain'**
  String get weatherDetailTomorrowTitle;

  /// Température ressentie dans la feuille détail météo
  ///
  /// In fr, this message translates to:
  /// **'Ressentie {temp}'**
  String weatherFeelsLike(String temp);

  /// Libellé températures minimale et maximale
  ///
  /// In fr, this message translates to:
  /// **'Min / Max'**
  String get weatherMinMaxLabel;

  /// Bouton pour ouvrir la recherche de ville manuelle
  ///
  /// In fr, this message translates to:
  /// **'Changer de ville'**
  String get weatherChangeCity;

  /// Option pour réactiver la géolocalisation GPS
  ///
  /// In fr, this message translates to:
  /// **'Utiliser ma position GPS'**
  String get weatherUseGps;

  /// Lien vers les paramètres météo
  ///
  /// In fr, this message translates to:
  /// **'Paramètres météo'**
  String get weatherSettingsLink;

  /// Titre de la feuille de recherche de ville manuelle
  ///
  /// In fr, this message translates to:
  /// **'Choisir une ville'**
  String get weatherCitySearchTitle;

  /// Placeholder du champ de recherche de ville
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une ville (ex. Paris, Lyon)…'**
  String get weatherCitySearchHint;

  /// Message quand la recherche de ville ne renvoie aucun résultat
  ///
  /// In fr, this message translates to:
  /// **'Aucune ville trouvée'**
  String get weatherCityNoResults;

  /// Message d'erreur lors d'une recherche de ville sans connexion
  ///
  /// In fr, this message translates to:
  /// **'Recherche impossible hors ligne'**
  String get weatherCitySearchError;

  /// Confirmation SnackBar après actualisation météo
  ///
  /// In fr, this message translates to:
  /// **'Météo actualisée'**
  String get weatherRefreshedMessage;

  /// Libellé prévision du lendemain dans la feuille météo
  ///
  /// In fr, this message translates to:
  /// **'Demain'**
  String get weatherTomorrowForecastLabel;

  /// Libellé sélecteur °C / °F
  ///
  /// In fr, this message translates to:
  /// **'Unité de température'**
  String get weatherUnitLabel;

  /// Action rapide pour reporter toutes les tâches en retard à aujourd'hui
  ///
  /// In fr, this message translates to:
  /// **'Tout reporter à aujourd\'hui'**
  String get myDayOverduePostponeAll;

  /// Confirmation après report des tâches en retard
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 tâche reportée à aujourd\'hui} other{{count} tâches reportées à aujourd\'hui}}'**
  String myDayOverduePostponedMessage(int count);

  /// En-tête section chronologique du jour
  ///
  /// In fr, this message translates to:
  /// **'Programme du jour'**
  String get myDaySectionSchedule;

  /// En-tête section chronologique de demain
  ///
  /// In fr, this message translates to:
  /// **'Programme de demain'**
  String get myDaySectionTomorrowSchedule;

  /// Titre état vide de Ma journée
  ///
  /// In fr, this message translates to:
  /// **'Quelle est votre tâche aujourd\'hui ?'**
  String get myDayEmptyTitle;

  /// Sous-titre état vide de Ma journée
  ///
  /// In fr, this message translates to:
  /// **'Appuyez sur \"+\" pour noter vos événements.'**
  String get myDayEmptySubtitle;

  /// Titre état vide de la vue Demain
  ///
  /// In fr, this message translates to:
  /// **'Rien de prévu demain'**
  String get myDayTomorrowEmptyTitle;

  /// Sous-titre état vide de la vue Demain
  ///
  /// In fr, this message translates to:
  /// **'Profitez d\'une journée libre ou appuyez sur \"+\" pour planifier.'**
  String get myDayTomorrowEmptySubtitle;

  /// Indicateur bas d'écran vers la vue Demain
  ///
  /// In fr, this message translates to:
  /// **'Faites glisser votre doigt vers le haut pour voir les événements du lendemain'**
  String get myDaySwipeUpTomorrowHint;

  /// Indicateur haut d'écran dans la vue Demain pour revenir à aujourd'hui
  ///
  /// In fr, this message translates to:
  /// **'Glisser vers le bas pour revenir à aujourd\'hui'**
  String get myDaySwipeDownTodayHint;

  /// Code WMO 0
  ///
  /// In fr, this message translates to:
  /// **'Ciel dégagé'**
  String get weatherWmoClearSky;

  /// Code WMO 1
  ///
  /// In fr, this message translates to:
  /// **'Plutôt dégagé'**
  String get weatherWmoMainlyClear;

  /// Code WMO 2
  ///
  /// In fr, this message translates to:
  /// **'Éclaircies'**
  String get weatherWmoPartlyCloudy;

  /// Code WMO 3
  ///
  /// In fr, this message translates to:
  /// **'Couvert'**
  String get weatherWmoOvercast;

  /// Code WMO 45
  ///
  /// In fr, this message translates to:
  /// **'Brouillard'**
  String get weatherWmoFog;

  /// Code WMO 48
  ///
  /// In fr, this message translates to:
  /// **'Brouillard givrant'**
  String get weatherWmoDepositingRimeFog;

  /// Code WMO 51
  ///
  /// In fr, this message translates to:
  /// **'Bruine légère'**
  String get weatherWmoDrizzleLight;

  /// Code WMO 53
  ///
  /// In fr, this message translates to:
  /// **'Bruine modérée'**
  String get weatherWmoDrizzleModerate;

  /// Code WMO 55
  ///
  /// In fr, this message translates to:
  /// **'Bruine dense'**
  String get weatherWmoDrizzleDense;

  /// Code WMO 56
  ///
  /// In fr, this message translates to:
  /// **'Bruine verglaçante légère'**
  String get weatherWmoFreezingDrizzleLight;

  /// Code WMO 57
  ///
  /// In fr, this message translates to:
  /// **'Bruine verglaçante dense'**
  String get weatherWmoFreezingDrizzleDense;

  /// Code WMO 61
  ///
  /// In fr, this message translates to:
  /// **'Pluie faible'**
  String get weatherWmoRainSlight;

  /// Code WMO 63
  ///
  /// In fr, this message translates to:
  /// **'Pluie modérée'**
  String get weatherWmoRainModerate;

  /// Code WMO 65
  ///
  /// In fr, this message translates to:
  /// **'Pluie forte'**
  String get weatherWmoRainHeavy;

  /// Code WMO 66
  ///
  /// In fr, this message translates to:
  /// **'Pluie verglaçante légère'**
  String get weatherWmoFreezingRainLight;

  /// Code WMO 67
  ///
  /// In fr, this message translates to:
  /// **'Pluie verglaçante forte'**
  String get weatherWmoFreezingRainHeavy;

  /// Code WMO 71
  ///
  /// In fr, this message translates to:
  /// **'Neige faible'**
  String get weatherWmoSnowSlight;

  /// Code WMO 73
  ///
  /// In fr, this message translates to:
  /// **'Neige modérée'**
  String get weatherWmoSnowModerate;

  /// Code WMO 75
  ///
  /// In fr, this message translates to:
  /// **'Neige forte'**
  String get weatherWmoSnowHeavy;

  /// Code WMO 77
  ///
  /// In fr, this message translates to:
  /// **'Grains de neige'**
  String get weatherWmoSnowGrains;

  /// Code WMO 80
  ///
  /// In fr, this message translates to:
  /// **'Averses faibles'**
  String get weatherWmoRainShowersSlight;

  /// Code WMO 81
  ///
  /// In fr, this message translates to:
  /// **'Averses modérées'**
  String get weatherWmoRainShowersModerate;

  /// Code WMO 82
  ///
  /// In fr, this message translates to:
  /// **'Averses violentes'**
  String get weatherWmoRainShowersViolent;

  /// Code WMO 85
  ///
  /// In fr, this message translates to:
  /// **'Averses de neige faibles'**
  String get weatherWmoSnowShowersSlight;

  /// Code WMO 86
  ///
  /// In fr, this message translates to:
  /// **'Averses de neige fortes'**
  String get weatherWmoSnowShowersHeavy;

  /// Code WMO 95
  ///
  /// In fr, this message translates to:
  /// **'Orage'**
  String get weatherWmoThunderstorm;

  /// Code WMO 96
  ///
  /// In fr, this message translates to:
  /// **'Orage avec grêle'**
  String get weatherWmoThunderstormHailSlight;

  /// Code WMO 99
  ///
  /// In fr, this message translates to:
  /// **'Orage avec forte grêle'**
  String get weatherWmoThunderstormHailHeavy;

  /// Repli pour code WMO inconnu
  ///
  /// In fr, this message translates to:
  /// **'Conditions variables'**
  String get weatherWmoUnknown;

  /// Bouton Continuer dans une boîte explicative de permission
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get permissionContinue;

  /// Bouton pour ouvrir les réglages système OS
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get permissionOpenSettings;

  /// Titre explication permission Calendrier
  ///
  /// In fr, this message translates to:
  /// **'Accès aux agendas'**
  String get permissionCalendarTitle;

  /// Explication préalable avant la demande de permission Calendrier
  ///
  /// In fr, this message translates to:
  /// **'Ok-Agenda peut synchroniser vos agendas Google, iCloud ou Exchange avec l\'appareil.'**
  String get permissionCalendarRationale;

  /// Message de dégradation gracieuse si permission Calendrier refusée
  ///
  /// In fr, this message translates to:
  /// **'L\'application fonctionne à 100 % avec vos agendas locaux (Mon agenda). Vous pouvez activer la synchronisation plus tard dans les réglages.'**
  String get permissionCalendarDeniedFallback;

  /// Titre explication permission Notifications
  ///
  /// In fr, this message translates to:
  /// **'Notifications et rappels'**
  String get permissionNotificationsTitle;

  /// Explication préalable avant la demande de permission Notifications
  ///
  /// In fr, this message translates to:
  /// **'Autorisez les notifications pour recevoir vos rappels d\'événements, de tâches et de notes à l\'heure exacte.'**
  String get permissionNotificationsRationale;

  /// Message de dégradation gracieuse si permission Notifications refusée
  ///
  /// In fr, this message translates to:
  /// **'Vos rappels restent visibles dans le Calendrier et Ma journée. Activez les notifications système pour recevoir des alertes.'**
  String get permissionNotificationsDeniedFallback;

  /// Titre explication permission Localisation
  ///
  /// In fr, this message translates to:
  /// **'Localisation pour la météo'**
  String get permissionLocationTitle;

  /// Explication préalable avant la demande de permission Localisation
  ///
  /// In fr, this message translates to:
  /// **'Votre position approximative permet d\'afficher la météo locale dans Ma journée.'**
  String get permissionLocationRationale;

  /// Message de dégradation gracieuse si permission Localisation refusée
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez choisir une ville manuellement pour afficher la météo.'**
  String get permissionLocationDeniedFallback;

  /// Titre explication permission Contacts
  ///
  /// In fr, this message translates to:
  /// **'Données de contact'**
  String get permissionContactsTitle;

  /// Explication préalable avant la demande de permission Contacts
  ///
  /// In fr, this message translates to:
  /// **'Autorisez l\'accès aux contacts pour afficher les anniversaires dans l\'agenda et suggérer des participants.'**
  String get permissionContactsRationale;

  /// Message de dégradation gracieuse si permission Contacts refusée
  ///
  /// In fr, this message translates to:
  /// **'Les données de contact restent désactivées. Vous pouvez toujours saisir manuellement une adresse e-mail pour les participants.'**
  String get permissionContactsDeniedFallback;

  /// Titre explication permission Photos/Caméra
  ///
  /// In fr, this message translates to:
  /// **'Photos et caméra'**
  String get permissionPhotosTitle;

  /// Explication préalable avant la demande de permission Photos/Caméra
  ///
  /// In fr, this message translates to:
  /// **'Autorisez l\'accès aux photos ou à la caméra pour joindre une image locale à vos événements et notes.'**
  String get permissionPhotosRationale;

  /// Message de dégradation gracieuse si permission Photos/Caméra refusée
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez les réglages système pour autoriser l\'accès. Votre note ou événement reste modifiable sans image.'**
  String get permissionPhotosDeniedFallback;

  /// Placeholder du champ de recherche unifiée
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get searchHint;

  /// Infobulle du bouton effacer dans la recherche
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get searchClear;

  /// Infobulle du bouton retour
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get searchBack;

  /// Onglet Événements dans la recherche unifiée
  ///
  /// In fr, this message translates to:
  /// **'Événements'**
  String get searchTabEvents;

  /// Onglet À faire dans la recherche unifiée
  ///
  /// In fr, this message translates to:
  /// **'À faire'**
  String get searchTabTasks;

  /// Onglet Notes dans la recherche unifiée
  ///
  /// In fr, this message translates to:
  /// **'Notes'**
  String get searchTabNotes;

  /// Libellé d'onglet de recherche avec compteur
  ///
  /// In fr, this message translates to:
  /// **'{label} ({count})'**
  String searchTabWithCount(String label, int count);

  /// Titre section recherches récentes
  ///
  /// In fr, this message translates to:
  /// **'RECHERCHES RÉCENTES'**
  String get searchRecentTitle;

  /// Action effacer toutes les recherches récentes
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get searchClearRecent;

  /// Label accessibilité suppression d'une recherche récente
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette recherche récente'**
  String get searchRemoveRecent;

  /// Titre section prochains éléments avant saisie
  ///
  /// In fr, this message translates to:
  /// **'À VENIR'**
  String get searchUpcomingTitle;

  /// Titre section notes récentes avant saisie
  ///
  /// In fr, this message translates to:
  /// **'NOTES RÉCENTES'**
  String get searchRecentNotesTitle;

  /// Message état vide lorsqu'une requête ne renvoie aucun résultat
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat pour « {query} »'**
  String searchNoResults(String query);

  /// Message d'accueil recherche quand aucun élément à venir
  ///
  /// In fr, this message translates to:
  /// **'Tapez un mot-clé pour rechercher dans vos événements, tâches et notes.'**
  String get searchEmptyUpcoming;

  /// Indication d'une correspondance dans une sous-tâche
  ///
  /// In fr, this message translates to:
  /// **'Sous-tâche : {title}'**
  String searchSubtaskMatch(String title);

  /// Section 1 des Paramètres
  ///
  /// In fr, this message translates to:
  /// **'AGENDAS & JOURS FÉRIÉS'**
  String get settingsSectionCalendarsHolidays;

  /// Section 2 des Paramètres
  ///
  /// In fr, this message translates to:
  /// **'PARAMÈTRES D\'AFFICHAGE DE L\'AGENDA'**
  String get settingsSectionCalendarDisplay;

  /// Section 3 des Paramètres
  ///
  /// In fr, this message translates to:
  /// **'FUSEAU HORAIRE'**
  String get settingsSectionTimezone;

  /// Section 4 des Paramètres
  ///
  /// In fr, this message translates to:
  /// **'PARAMÈTRES DE RAPPEL'**
  String get settingsSectionReminders;

  /// Section 5 des Paramètres
  ///
  /// In fr, this message translates to:
  /// **'CONTACTS & MÉTÉO'**
  String get settingsSectionContactsWeather;

  /// Section 6 des Paramètres
  ///
  /// In fr, this message translates to:
  /// **'APPARENCE & LANGUE'**
  String get settingsSectionAppearanceLanguage;

  /// Section 7 des Paramètres
  ///
  /// In fr, this message translates to:
  /// **'À PROPOS & LICENCE OPEN SOURCE'**
  String get settingsSectionAbout;

  /// Entrée Comptes et agendas dans Paramètres
  ///
  /// In fr, this message translates to:
  /// **'Comptes et agendas'**
  String get settingsAccountsCalendars;

  /// Compteur d'agendas configurés
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 agenda} other{{count} agendas}}'**
  String settingsCalendarsCount(int count);

  /// Entrée Jours fériés dans Paramètres
  ///
  /// In fr, this message translates to:
  /// **'Jours fériés nationaux/régionaux'**
  String get settingsHolidaysTitle;

  /// État jours fériés désactivés
  ///
  /// In fr, this message translates to:
  /// **'Désactivés'**
  String get settingsHolidaysDisabled;

  /// Libellé pays France
  ///
  /// In fr, this message translates to:
  /// **'France'**
  String get settingsHolidaysFrance;

  /// Libellé pays France avec option Alsace-Moselle
  ///
  /// In fr, this message translates to:
  /// **'France (Alsace-Moselle)'**
  String get settingsHolidaysFranceAlsace;

  /// Section agendas natifs dans /settings/calendars
  ///
  /// In fr, this message translates to:
  /// **'AGENDAS NATIFS SYNCHRONISÉS'**
  String get settingsNativeCalendarsSection;

  /// Section agendas locaux dans /settings/calendars
  ///
  /// In fr, this message translates to:
  /// **'AGENDAS LOCAUX'**
  String get settingsLocalCalendarsSection;

  /// Message état vide agendas natifs
  ///
  /// In fr, this message translates to:
  /// **'Aucun agenda natif synchronisé. Vos agendas locaux fonctionnent 100 % hors-ligne.'**
  String get settingsNoNativeCalendars;

  /// Badge agenda par défaut
  ///
  /// In fr, this message translates to:
  /// **'Par défaut'**
  String get settingsCalendarDefaultBadge;

  /// État agenda natif synchronisé
  ///
  /// In fr, this message translates to:
  /// **'Synchronisé'**
  String get settingsCalendarNativeSynced;

  /// Bouton ajout d'un agenda local
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un agenda local'**
  String get settingsAddLocalCalendar;

  /// Titre édition d'un agenda local
  ///
  /// In fr, this message translates to:
  /// **'Modifier l\'agenda local'**
  String get settingsEditLocalCalendar;

  /// Placeholder nom d'agenda local
  ///
  /// In fr, this message translates to:
  /// **'Nom de l\'agenda'**
  String get settingsCalendarNameHint;

  /// Switch définir agenda local par défaut
  ///
  /// In fr, this message translates to:
  /// **'Définir par défaut'**
  String get settingsCalendarSetDefault;

  /// Confirmation suppression agenda local
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l\'agenda local « {name} » ? Ses événements seront également supprimés.'**
  String settingsCalendarDeleteConfirm(String name);

  /// Bouton autoriser permission calendrier
  ///
  /// In fr, this message translates to:
  /// **'Autoriser l\'accès aux agendas'**
  String get settingsAuthorizeCalendarAccess;

  /// Switch activer/désactiver les jours fériés
  ///
  /// In fr, this message translates to:
  /// **'Afficher les jours fériés'**
  String get settingsHolidaysEnableSwitch;

  /// Section choix du pays des jours fériés
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get settingsHolidaysCountryTitle;

  /// Switch option régionale Alsace-Moselle
  ///
  /// In fr, this message translates to:
  /// **'Option Alsace-Moselle'**
  String get settingsHolidaysAlsaceTitle;

  /// Description option régionale Alsace-Moselle
  ///
  /// In fr, this message translates to:
  /// **'Ajoute le Vendredi saint et la Saint-Étienne (26 décembre).'**
  String get settingsHolidaysAlsaceSubtitle;

  /// En-tête aperçu des jours fériés de l'année
  ///
  /// In fr, this message translates to:
  /// **'JOURS FÉRIÉS {year}'**
  String settingsHolidaysPreviewSection(int year);

  /// Switch affichage numéro de semaine
  ///
  /// In fr, this message translates to:
  /// **'Affichage du numéro de semaine'**
  String get settingsShowWeekNumbers;

  /// Sous-titre affichage numéro de semaine
  ///
  /// In fr, this message translates to:
  /// **'Affiche la colonne des semaines ISO en vue Mois.'**
  String get settingsShowWeekNumbersSubtitle;

  /// Switch dates importantes en vue mensuelle
  ///
  /// In fr, this message translates to:
  /// **'Afficher les dates importantes en vue mensuelle'**
  String get settingsShowImportantDates;

  /// Option premier jour de la semaine
  ///
  /// In fr, this message translates to:
  /// **'Premier jour de la semaine'**
  String get settingsFirstDayOfWeek;

  /// Option personnalisation du week-end
  ///
  /// In fr, this message translates to:
  /// **'Personnaliser le week-end'**
  String get settingsCustomWeekend;

  /// Résumé week-end quand 0 jour sélectionné
  ///
  /// In fr, this message translates to:
  /// **'Aucun jour sélectionné'**
  String get settingsWeekendNone;

  /// Indication nombre de jours sélectionnables pour le week-end
  ///
  /// In fr, this message translates to:
  /// **'Sélectionnez de 0 à 3 jours teintés dans le calendrier.'**
  String get settingsWeekendHelper;

  /// Message si l'utilisateur tente de sélectionner plus de 3 jours
  ///
  /// In fr, this message translates to:
  /// **'3 jours maximum'**
  String get settingsWeekendMaxReached;

  /// Lundi
  ///
  /// In fr, this message translates to:
  /// **'Lundi'**
  String get weekdayMonday;

  /// Mardi
  ///
  /// In fr, this message translates to:
  /// **'Mardi'**
  String get weekdayTuesday;

  /// Mercredi
  ///
  /// In fr, this message translates to:
  /// **'Mercredi'**
  String get weekdayWednesday;

  /// Jeudi
  ///
  /// In fr, this message translates to:
  /// **'Jeudi'**
  String get weekdayThursday;

  /// Vendredi
  ///
  /// In fr, this message translates to:
  /// **'Vendredi'**
  String get weekdayFriday;

  /// Samedi
  ///
  /// In fr, this message translates to:
  /// **'Samedi'**
  String get weekdaySaturday;

  /// Dimanche
  ///
  /// In fr, this message translates to:
  /// **'Dimanche'**
  String get weekdaySunday;

  /// Switch verrouillage fuseau horaire
  ///
  /// In fr, this message translates to:
  /// **'Verrouillage fuseau horaire'**
  String get settingsLockTimezone;

  /// Sous-titre verrouillage fuseau horaire
  ///
  /// In fr, this message translates to:
  /// **'Toujours afficher l\'heure et la date de l\'événement dans le fuseau horaire sélectionné.'**
  String get settingsLockTimezoneSubtitle;

  /// Ligne secondaire de sélection du fuseau IANA
  ///
  /// In fr, this message translates to:
  /// **'Fuseau horaire sélectionné'**
  String get settingsLockedTimezoneLabel;

  /// Switch global Notifications
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsTitle;

  /// Bandeau notifications bloquées par l'OS
  ///
  /// In fr, this message translates to:
  /// **'Les notifications sont bloquées par le système. Vos rappels restent visibles dans l\'application.'**
  String get settingsNotificationsBlockedBanner;

  /// Option rappel par défaut
  ///
  /// In fr, this message translates to:
  /// **'Rappel par défaut'**
  String get settingsDefaultReminder;

  /// Option aucun rappel par défaut
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get settingsReminderNone;

  /// Option heure de rappel événements journée entière
  ///
  /// In fr, this message translates to:
  /// **'Heure de rappel pour les événements d\'une journée entière'**
  String get settingsAllDayReminder;

  /// Rappel journée entière le jour même
  ///
  /// In fr, this message translates to:
  /// **'Le jour même'**
  String get settingsAllDaySameDay;

  /// Rappel journée entière 1 jour avant
  ///
  /// In fr, this message translates to:
  /// **'1 jour avant'**
  String get settingsAllDayOneDayBefore;

  /// Rappel journée entière 2 jours avant
  ///
  /// In fr, this message translates to:
  /// **'2 jours avant'**
  String get settingsAllDayTwoDaysBefore;

  /// Résumé rappel journée entière
  ///
  /// In fr, this message translates to:
  /// **'{dayLabel} ({time})'**
  String settingsAllDayReminderSummary(String dayLabel, String time);

  /// Libellé sélecteur d'heure de rappel journée entière
  ///
  /// In fr, this message translates to:
  /// **'Heure du rappel'**
  String get settingsAllDayReminderTimeLabel;

  /// Switch Données de contact
  ///
  /// In fr, this message translates to:
  /// **'Données de contact'**
  String get settingsContactsData;

  /// Sous-titre Données de contact
  ///
  /// In fr, this message translates to:
  /// **'Affiche les anniversaires des contacts et les détails des participants dans les événements de l\'Agenda.'**
  String get settingsContactsDataSubtitle;

  /// Entrée Météo dans Paramètres
  ///
  /// In fr, this message translates to:
  /// **'Météo (Ma journée)'**
  String get settingsWeatherTitle;

  /// Option météo GPS
  ///
  /// In fr, this message translates to:
  /// **'Position automatique (GPS)'**
  String get settingsWeatherGpsMode;

  /// Sous-titre option météo GPS
  ///
  /// In fr, this message translates to:
  /// **'Utilise votre position approximative pour afficher la météo locale.'**
  String get settingsWeatherGpsSubtitle;

  /// Option météo ville manuelle
  ///
  /// In fr, this message translates to:
  /// **'Ville manuelle'**
  String get settingsWeatherManualMode;

  /// Ville manuelle non configurée
  ///
  /// In fr, this message translates to:
  /// **'Aucune ville configurée'**
  String get settingsWeatherManualUnset;

  /// En-tête section localisation météo
  ///
  /// In fr, this message translates to:
  /// **'LOCALISATION MÉTÉO'**
  String get settingsWeatherModeSection;

  /// En-tête section unité de température
  ///
  /// In fr, this message translates to:
  /// **'UNITÉ DE TEMPÉRATURE'**
  String get settingsWeatherUnitSection;

  /// Bandeau repli ville manuelle si GPS refusé
  ///
  /// In fr, this message translates to:
  /// **'Localisation refusée — choisissez une ville manuellement ci-dessous.'**
  String get settingsWeatherGpsDeniedHint;

  /// Résumé météo GPS dans Paramètres
  ///
  /// In fr, this message translates to:
  /// **'GPS · {unit}'**
  String settingsWeatherSummaryGps(String unit);

  /// Résumé météo ville manuelle dans Paramètres
  ///
  /// In fr, this message translates to:
  /// **'{city} · {unit}'**
  String settingsWeatherSummaryCity(String city, String unit);

  /// Option Thème
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsThemeTitle;

  /// Thème Système
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get settingsThemeSystem;

  /// Thème Clair
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get settingsThemeLight;

  /// Thème Sombre
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get settingsThemeDark;

  /// Option Langue
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguageTitle;

  /// Langue Français
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get settingsLanguageFrench;

  /// Langue English
  ///
  /// In fr, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// Libellé version dans À propos
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get settingsAboutVersion;

  /// Valeur version de l'application
  ///
  /// In fr, this message translates to:
  /// **'Ok-Agenda v1.0.0'**
  String get settingsAboutVersionValue;

  /// Libellé Licence dans À propos
  ///
  /// In fr, this message translates to:
  /// **'Licence'**
  String get settingsAboutLicenseTitle;

  /// Valeur Licence EUPL-1.2
  ///
  /// In fr, this message translates to:
  /// **'Open Source — EUPL-1.2'**
  String get settingsAboutLicenseValue;

  /// Sous-titre Licence EUPL-1.2
  ///
  /// In fr, this message translates to:
  /// **'European Union Public Licence v1.2'**
  String get settingsAboutLicenseSubtitle;

  /// Libellé lien vers le dépôt source
  ///
  /// In fr, this message translates to:
  /// **'Dépôt source public'**
  String get settingsAboutSourceRepoTitle;

  /// Confirmation copie URL du dépôt
  ///
  /// In fr, this message translates to:
  /// **'URL du dépôt copiée'**
  String get settingsAboutSourceRepoCopied;

  /// Titre attribution Open-Meteo
  ///
  /// In fr, this message translates to:
  /// **'Attribution Open-Meteo'**
  String get settingsAboutOpenMeteoTitle;

  /// Texte attribution Open-Meteo CC BY 4.0
  ///
  /// In fr, this message translates to:
  /// **'Données météo fournies par Open-Meteo.com sous licence CC BY 4.0.'**
  String get settingsAboutOpenMeteoSubtitle;

  /// Entrée showLicensePage
  ///
  /// In fr, this message translates to:
  /// **'Licences tierces'**
  String get settingsAboutThirdPartyLicenses;

  /// Sous-titre showLicensePage
  ///
  /// In fr, this message translates to:
  /// **'Packages open-source intégrés dans Ok-Agenda'**
  String get settingsAboutThirdPartySubtitle;

  /// Titre de l'écran affichant le texte complet EUPL-1.2
  ///
  /// In fr, this message translates to:
  /// **'Licence EUPL-1.2'**
  String get settingsEuplViewerTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
