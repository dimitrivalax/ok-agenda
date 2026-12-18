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
