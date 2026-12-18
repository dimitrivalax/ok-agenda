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
