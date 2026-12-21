# 01 — Architecture Technique

> **Références liées** : [00-INDEX.md](./00-INDEX.md) · [02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md](./02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md) · [04-MODELE-DONNEES.md](./04-MODELE-DONNEES.md) · [10-STRATEGIE-TESTS.md](./10-STRATEGIE-TESTS.md)

---

## 1. Principes architecturaux

1. **Feature-first Clean Architecture** : chaque domaine fonctionnel est isolé dans `lib/features/<feature>/` avec trois couches strictes :
   - `domain/` : entités immuables (Freezed), contrats de repositories/gateways (interfaces abstraites), services métier purs (RRULE, fusion, jours fériés). **Aucune dépendance Flutter UI ni SQLite/HTTP.**
   - `data/` : implémentations des repositories, DAOs Drift, DTOs API (Open-Meteo), passerelles natives (`NativeCalendarGateway`, `ContactsGateway`, `WeatherRemoteDataSource`).
   - `presentation/` : écrans, widgets privés composables, contrôleurs Riverpod (`AsyncNotifier` / `Notifier`).
2. **Offline-first & Réactivité** : toute lecture UI s'appuie sur des `Stream` réactifs exposés par Drift et combinés via Riverpod. Les actions utilisateur écrivent immédiatement en local avant (ou en parallèle de) la synchronisation native.
3. **Inversion de dépendances pour la testabilité** : tous les accès matériels/système (calendrier natif, contacts, localisation, notifications, horloge `Clock`, sélecteur d'images, HTTP) sont encapsulés derrière des interfaces injectées via Riverpod, permettant le remplacement par des *fakes* déterministes dans les tests unitaires, widgets et E2E.

---

## 2. Arborescence du projet Flutter

```text
ok-agenda/
├── .github/
│   ├── workflows/                    # GitHub Actions : ci.yml, e2e.yml, release.yml
│   ├── dependabot.yml                # Mises à jour hebdomadaires pub & actions
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── ISSUE_TEMPLATE/
├── LICENSE                           # Texte intégral officiel EUPL-1.2
├── README.md                         # Présentation, build local, licence EUPL-1.2
├── CONTRIBUTING.md                   # Guide de contribution open-source & garde-fous
├── AGENTS.md                         # Règles IA concises (voir doc 02)
├── analysis_options.yaml             # Lints stricts Effective Dart
├── pubspec.yaml
├── l10n.yaml
├── docs/
│   ├── adr/                          # Architecture Decision Records (MADR : 0001 à 0009)
│   └── specs/                        # Présentes spécifications (00 à 12)
├── assets/
│   ├── branding/                     # Logo (app_icon, adaptive, monochrome) & assets Splash Screen
│   ├── illustrations/                # Illustrations SVG (états vides Ma journée, Calendrier...)
│   └── holidays/                     # Données de secours / règles jours fériés
├── lib/
│   ├── main.dart                     # Point d'entrée production
│   ├── main_test.dart                # Point d'entrée E2E/MCP (enableFlutterDriverExtension)
│   ├── app.dart                      # MaterialApp.router, thème, l10n
│   ├── l10n/                         # Fichiers ARB (app_fr.arb, app_en.arb) + générés
│   ├── core/
│   │   ├── clock/                    # Interface Clock (injection du temps courant)
│   │   ├── database/                 # AppDatabase (Drift), tables, migrations, DAOs
│   │   ├── error/                    # AppFailure sealed class, Result helpers
│   │   ├── notifications/            # LocalNotificationService & scheduler
│   │   ├── permissions/              # PermissionService (calendrier, contacts, GPS, notif)
│   │   ├── router/                   # GoRouter config, routes typées, StatefulShellRoute
│   │   ├── storage/                  # LocalMediaStorage (copie/nettoyage des images jointes)
│   │   ├── theme/                    # AppTheme, AppColors, AppTypography, AppSpacing
│   │   └── widgets/                  # Composants partagés Honor (pill switcher, FAB, sheets...)
│   └── features/
│       ├── calendar/
│       │   ├── data/                 # EventRepositoryImpl, NativeCalendarGateway, HolidayService
│       │   ├── domain/               # CalendarEvent, CalendarItem, RruleEngine, CalendarRepository
│       │   └── presentation/         # CalendarScreen, 5 vues, EventFormSheet, EventDetailScreen
│       ├── my_day/
│       │   ├── data/                 # OpenMeteoService, WeatherRepositoryImpl
│       │   ├── domain/               # WeatherSnapshot, MyDayAgendaUseCase
│       │   └── presentation/         # MyDayScreen, WeatherBannerCard, TomorrowSwipeSheet
│       ├── tasks/
│       │   ├── data/                 # TaskRepositoryImpl, TaskDao
│       │   ├── domain/               # TaskItem, SubTask, TaskList, TaskRepository
│       │   └── presentation/         # TasksScreen, TaskDrawer, TaskQuickAddSheet, TaskDetailScreen
│       ├── notes/
│       │   ├── data/                 # NoteRepositoryImpl, NoteDao
│       │   ├── domain/               # NoteItem, NoteBlock/Document, NoteFolder, NoteTag
│       │   └── presentation/         # NotesScreen, NoteEditorScreen, NoteReminderSheet
│       ├── search/
│       │   ├── domain/               # UnifiedSearchUseCase, SearchFilter
│       │   └── presentation/         # SearchScreen (3 onglets : Événements | À faire | Notes)
│       └── settings/
│           ├── data/                 # SettingsRepositoryImpl
│           ├── domain/               # AppSettings, SettingsRepository
│           └── presentation/         # SettingsScreen et sous-écrans
├── test/                             # Miroir exact de lib/ (unitaires + widgets)
├── integration_test/                 # Tests E2E officiels (E2E-01 à E2E-12)
└── test_driver/
    └── integration_test.dart         # Host driver `integrationDriver()`
```

---

## 3. Stack & Catalogue des packages

| Catégorie | Package recommandé | Rôle précis |
| :--- | :--- | :--- |
| **State Management** | `flutter_riverpod`, `riverpod_annotation` | État réactif, injection de dépendances, overrides de tests |
| **Génération de code** | `riverpod_generator`, `freezed`, `freezed_annotation`, `json_annotation`, `json_serializable`, `build_runner` | Entités immuables, unions scellées, providers générés, sérialisation JSON |
| **Base locale** | `drift`, `drift_flutter`, `drift_dev`, `sqlite3_flutter_libs`, `path_provider`, `path` | SQLite typé, requêtes réactives (`watch`), FTS5 / recherche, tests en mémoire |
| **Navigation** | `go_router` | Routage déclaratif, `StatefulShellRoute.indexedStack` (4 onglets persistants) |
| **Calendrier natif** | `device_calendar` (ou `device_calendar_plus`) derrière `NativeCalendarGateway` | Lecture/écriture Google Calendar / iCloud / Exchange via EventKit & CalendarContract |
| **Notifications** | `flutter_local_notifications`, `timezone`, `flutter_timezone` | Rappels locaux planifiés avec fuseau horaire (événements, tâches, notes) |
| **Contacts** | `flutter_contacts` | Lecture des anniversaires des contacts et sélection de participants |
| **Météo & GPS** | `geolocator`, `dio` | Position utilisateur + requêtes API gratuite **Open-Meteo** (sans clé API) |
| **Permissions** | `permission_handler` | Gestion unifiée des permissions Android/iOS et redirection vers réglages OS |
| **Médias & Images** | `image_picker`, `flutter_svg` | Pièces jointes photo (événements & notes) et illustrations vectorielles |
| **Dates & i18n** | `flutter_localizations` (SDK), `intl` | Formats localisés FR/EN, calculs calendrier, numéros de semaine ISO |
| **UI & Interactions** | `flutter_slidable` (ou `Dismissible` custom) | Gestes *swipe vers la gauche* sur les tâches et actions rapides |
| **Branding (Icône & Splash)** | `flutter_native_splash`, `icons_launcher` (dev) | Génération des icônes Android/iOS (Adaptive + Monochrome) et Splash Screen natif clair/sombre (`preserve`/`remove` sans flash au démarrage) |
| **Tests** | `flutter_test` (SDK), `integration_test` (SDK), `flutter_driver` (SDK), `mockito` (ou `mocktail`) | Tests unitaires, widgets, E2E et exploration interactive MCP |

> **Règle d'isolation** : tout plugin natif (`device_calendar`, `flutter_contacts`, `geolocator`, `flutter_local_notifications`, `image_picker`) ne doit être importé **que** dans son adaptateur dédié sous `data/` ou `core/`.
>
> **Conformité Open Source (EUPL-1.2)** : toute dépendance ajoutée dans `pubspec.yaml` doit être distribuée sous une licence open-source compatible avec l'**EUPL-1.2** (MIT, BSD-2/3-Clause, Apache-2.0, MPL-2.0, LGPL, EUPL). Aucun SDK propriétaire ou à licence restrictive n'est autorisé. Les données météo Open-Meteo (CC BY 4.0) doivent faire l'objet d'une attribution visible dans *Paramètres > À propos*.

---

## 4. Architecture de navigation (GoRouter)

L'application utilise `StatefulShellRoute.indexedStack` pour préserver l'état de scroll, la date sélectionnée et la vue active de chacun des **4 onglets** :

| Onglet (Index) | Route racine | Sous-routes principales |
| :--- | :--- | :--- |
| 0 — **Événements** | `/calendar` | `/calendar/event/:id` (détail) |
| 1 — **Ma journée** | `/my-day` | — (partage les fiches détail événement/tâche/note) |
| 2 — **À faire** | `/tasks` | `/tasks/:id` (détail tâche) |
| 3 — **Notes** | `/notes` | `/notes/new`, `/notes/:id` (éditeur note) |
| **Routes modales / plein écran** (root navigator) | `/search`, `/settings`, `/settings/calendars`, `/settings/holidays`, `/settings/weather`, `/event/new`, `/event/:id/edit` | Couvrent la barre de navigation inférieure |

- **Conservation d'état** : basculer de `Événements` (vue Semaine sur le 18 déc.) vers `Notes` puis revenir sur `Événements` restaure exactement la vue Semaine et la date active.
- **Double tap sur l'onglet actif** :
  - Sur `Événements` : recentre sur *Aujourd'hui*.
  - Sur `Ma journée` : revient en haut de la journée courante.
  - Sur `À faire` / `Notes` : remonte en haut de la liste.

---

## 5. Architecture de synchronisation hybride (Calendrier natif + Drift)

### Principe
Les API système Android (`CalendarContract`) et iOS (`EventKit`) ne supportent pas les métadonnées enrichies propres à Ok-Agenda / Honor (**priorité**, **emoji/icône**, **image jointe**, **type `importantDay`/`birthday`**) ni les **tâches** et **notes**.

Ok-Agenda utilise donc un modèle **hybride** :
1. **Agendas natifs** (Google, iCloud, Exchange présents sur l'appareil) : lus et écrits via `NativeCalendarGateway`. Les champs standards (titre, début, fin, allDay, RRULE, fuseau, rappels, lieu, description, participants) sont stockés dans le calendrier système. Un miroir local + table `event_extensions` dans Drift stocke les métadonnées enrichies, liées par la clé composite `(nativeCalendarId, nativeEventId)`.
2. **Agendas 100 % locaux** (`Mon agenda` par défaut si aucun compte natif n'est connecté ou si l'utilisateur choisit un agenda local) : stockés intégralement dans la table Drift `events`.
3. **Tâches & Notes** : stockées intégralement dans Drift (`tasks`, `subtasks`, `notes`, etc.).

### Séquence de synchronisation

```mermaid
sequenceDiagram
    participant UI as Presentation (Riverpod)
    participant Repo as CalendarRepositoryImpl
    participant DB as Drift (SQLite)
    participant Gate as NativeCalendarGateway (OS)

    UI->>Repo: watchCalendarItems(range, filters)
    Repo->>DB: Stream événements locaux + extensions + tâches + notes rappel
    Repo->>Gate: fetchNativeEvents(range) [au démarrage / pull-to-refresh / retour foreground]
    Gate-->>Repo: Liste événements natifs
    Repo->>DB: Upsert cache natif + réconciliation event_extensions (nettoyage orphelins)
    DB-->>UI: Émission réactive de la liste CalendarItem fusionnée
```

### Stratégie de résolution de conflits
- **Source de vérité pour les champs standards d'un événement natif** : l'API calendrier système (last-write-wins sur la date de modification).
- **Source de vérité pour les champs enrichis** (`priority`, `emoji`, `imagePath`, `eventType`) : Drift (`event_extensions`).
- **Suppression externe** : si un événement natif disparaît lors d'une synchro, son entrée en cache et son `event_extension` sont marqués supprimés (et l'image jointe locale associée est nettoyée).
- **Mode hors-ligne / permission refusée** : les événements natifs déjà mis en cache dans Drift restent lisibles (en lecture seule si la permission a été révoquée), et les agendas locaux restent 100 % fonctionnels.

---

## 6. Architecture des notifications locales

- **Service central** : `LocalNotificationService` dans `core/notifications/`.
- **Canaux Android** :
  - `ok_agenda_events` (Haute importance — rappels d'événements locaux & anniversaires)
  - `ok_agenda_tasks` (Haute importance — rappels de tâches)
  - `ok_agenda_notes` (Haute importance — rappels de notes)
- **Éviter les doublons natifs** : pour un événement stocké dans un calendrier **natif** (Google / iCloud), les rappels sont écrits directement sur l'événement natif (le système OS gère la notification). `LocalNotificationService` planifie les notifications pour :
  1. les événements des **agendas locaux**,
  2. les **anniversaires** importés (si rappel activé),
  3. les **tâches** avec date/heure de rappel,
  4. les **notes** avec rappel actif.
- **Payload de clic** : JSON typé `{"type": "event"|"task"|"note", "id": "<uuid>"}` permettant à GoRouter d'ouvrir directement la fiche correspondante au tap sur la notification.
- **Reprogrammation** : au démarrage de l'application (et via `BOOT_COMPLETED` sur Android), un resynchroniseur replanifie les 60 prochaines occurrences de rappels à venir (limite iOS de 64 notifications locales simultanées respectée par fenêtre glissante).

---

## 7. Configuration plateformes (Android & iOS)

### Android (`android/app/src/main/AndroidManifest.xml`)
- `READ_CALENDAR` et `WRITE_CALENDAR` (sync calendriers natifs)
- `READ_CONTACTS` (anniversaires & participants — optionnel)
- `ACCESS_COARSE_LOCATION` (météo *Ma journée* — précision approximative suffisante)
- `POST_NOTIFICATIONS` (Android 13+)
- `SCHEDULE_EXACT_ALARM` et `USE_EXACT_ALARM` (autorisé sur Play Store pour les applications Calendrier, avec fallback inexact gracieux)
- `RECEIVE_BOOT_COMPLETED` (reprogrammation rappels après redémarrage)
- Receivers `flutter_local_notifications` déclarés dans `<application>` : `ScheduledNotificationReceiver` et `ScheduledNotificationBootReceiver` (`BOOT_COMPLETED`, `MY_PACKAGE_REPLACED`, `QUICKBOOT_POWERON`)
- `INTERNET` (Open-Meteo et téléchargement éventuel de jours fériés)
- **Orientation** : portrait par défaut sur tous les écrans, rotation paysage autorisée dynamiquement lorsque l'utilisateur affiche la vue `Semaine` (`SystemChrome.setPreferredOrientations`).

### iOS (`ios/Runner/Info.plist`)
- `NSCalendarsUsageDescription` & `NSCalendarsFullAccessUsageDescription` (iOS 17+)
- `NSContactsUsageDescription`
- `NSLocationWhenInUseUsageDescription`
- `NSPhotoLibraryUsageDescription` & `NSCameraUsageDescription` (images jointes événements/notes)
- `UISupportedInterfaceOrientations` : Portrait + LandscapeLeft/LandscapeRight (verrouillage dynamique identique à Android hors vue Semaine).
- `AppDelegate.swift` : `UNUserNotificationCenter.current().delegate = self` afin d'afficher les notifications locales même lorsque l'application est au premier plan.
