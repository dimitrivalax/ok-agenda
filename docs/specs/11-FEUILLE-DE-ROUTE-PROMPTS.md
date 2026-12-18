# 11 — Feuille de Route & Prompts d'Implémentation

> **Mode d'emploi** : Exécute les lots dans l'ordre (`Lot 0` → `Lot 11`). Chaque prompt ci-dessous est autonome, référence exactement les spécifications pertinentes de `docs/specs/`, impose les préconisations **Flutter/Dart AI** (`02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md`) et exige les **tests unitaires, widgets et E2E** (`10-STRATEGIE-TESTS.md`).

---

## Vue d'ensemble des 12 lots

| Lot        | Intitulé                                                                                                          | Specs clés             | Tests exigés                                                     |
| :--------- | :---------------------------------------------------------------------------------------------------------------- | :--------------------- | :--------------------------------------------------------------- |
| **Lot 0**  | Bootstrap Flutter, Dev IA (`AGENTS.md`, lints, skills), CI GitHub (`ci.yml`) & socle de tests                     | `01`, `02`, `10`, `12` | Smoke test unitaire + `main_test.dart` + `ci.yml` vert           |
| **Lot 1**  | Design System MagicOS (clair/sombre), Logo & Splash iOS/Android, i18n FR/EN & Shell GoRouter 4 onglets            | `01`, `03`, `10`       | Tests widgets composants + navigation 4 onglets                  |
| **Lot 2**  | Base Drift (SQLite) complète & Paramètres (`app_settings`)                                                        | `04`, `09`             | Tests unitaires DAOs en mémoire (`NativeDatabase.memory()`)      |
| **Lot 3**  | Moteur Calendrier : RRULE, Fuseaux, Jours fériés FR, Sync hybride & Notifications                                 | `01`, `04`, `05`       | Tests unitaires exhaustifs RRULE, sync, fériés, rappels          |
| **Lot 4**  | Calendrier UI : les 5 vues (`Année`, `Mois`, `Semaine` + paysage, `Jour`, `Événements`) & Filtres                 | `03`, `05`             | Tests widgets 5 vues + paysage Semaine + filtres                 |
| **Lot 5**  | Formulaire Événement (types Honor, images, contacts) & Fiche Détail                                               | `05`, `09`             | Tests unitaires contrôleur + tests widgets formulaire/détail     |
| **Lot 6**  | Module « À faire » : listes, groupes, ajout rapide, sous-tâches, swipe & lien calendrier                          | `04`, `07`             | Tests unitaires groupement/récurrence + widgets À faire          |
| **Lot 7**  | Module « Notes » : dossiers/tags, éditeur riche structuré, checklists & images                                    | `04`, `08`             | Tests unitaires sérialisation `NoteBlock` + widgets éditeur      |
| **Lot 8**  | Rappels de Notes intégrés au Calendrier & lien Événement/Date                                                     | `05`, `08`             | Tests unitaires projection `NoteReminderCalendarItem` + widgets  |
| **Lot 9**  | Module « Ma journée » : Météo Open-Meteo, liste unifiée & swipe lendemain                                         | `06`                   | Tests unitaires Open-Meteo/cache/WMO + widgets Ma journée        |
| **Lot 10** | Recherche unifiée (3 onglets), Paramètres complets & Permissions                                                  | `09`                   | Tests unitaires recherche/paramètres + widgets                   |
| **Lot 11** | Suite E2E complète (`E2E-01` à `E2E-12`), CI E2E/Release (`e2e.yml`, `release.yml`), audit a11y & couverture LCOV | `02`, `10`, `12`       | 12 tests E2E verts + CI verte + couverture ≥ 75 % + 0 issue a11y |

---

## Prompts prêts à copier-coller

### Lot 0 — Initialisation du projet, Dev IA & socle de tests

> **Prompt à copier-coller :**

```text
Initialise le projet Flutter "Ok-Agenda" (Android & iOS) dans le dossier courant en suivant strictement :
- docs/specs/01-ARCHITECTURE-TECHNIQUE.md
- docs/specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md
- docs/specs/10-STRATEGIE-TESTS.md
- docs/specs/12-CI-CD-GITHUB-ACTIONS.md (sections 2, 3 & 6)

Tâches :
1. Créer le projet Flutter (`flutter create --platforms=android,ios --org com.ok.agenda ok_agenda .`).
2. Configurer `pubspec.yaml` avec les dépendances et dev_dependencies listées dans `01-ARCHITECTURE-TECHNIQUE.md` et `10-STRATEGIE-TESTS.md` (en vérifiant leur compatibilité open-source EUPL-1.2), puis exécuter `dart run skills get` si `package:skills` est disponible.
3. Mettre en place les fichiers Open Source à la racine : `LICENSE` (texte officiel EUPL-1.2), `README.md`, `CONTRIBUTING.md`, et `AGENTS.md` (selon le modèle exact de `02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md`, incluant l'en-tête `// SPDX-License-Identifier: EUPL-1.2` sur les nouveaux fichiers Dart).
4. Configurer `analysis_options.yaml` avec les lints stricts Effective Dart définis dans `02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md`.
5. Créer l'arborescence feature-first (`lib/core/`, `lib/features/{calendar,my_day,tasks,notes,search,settings}/`, `assets/branding/`), l'interface `Clock` (`core/clock/`), `lib/main_test.dart` (avec `enableFlutterDriverExtension()`), et `test_driver/integration_test.dart`.
6. Configurer les permissions de base dans `AndroidManifest.xml` et `Info.plist`.
7. Créer la CI GitHub de base selon `12-CI-CD-GITHUB-ACTIONS.md` : `.github/workflows/ci.yml` (`analyze_and_test` incluant check `build_runner`, `dart format`, `flutter analyze`, contrôle SPDX `EUPL-1.2`, `flutter test --coverage`, `build_android_check`, `build_ios_check`), `.github/dependabot.yml`, `.github/PULL_REQUEST_TEMPLATE.md` et `.github/ISSUE_TEMPLATE/`.
8. Écrire un smoke test unitaire et un smoke test widget.

Garde-fous obligatoires avant de conclure : `dart format .`, `flutter analyze` (0 warning) et `flutter test` (100 % vert).
```

---

### Lot 1 — Design System MagicOS (clair/sombre), Logo & Splash iOS/Android, i18n FR/EN & Navigation 4 onglets

> **Prompt à copier-coller :**

```text
Implémente le Design System MagicOS/Honor (clair + sombre), le logo & splash screen natifs (iOS & Android), l'internationalisation (FR par défaut + EN) et le shell de navigation GoRouter à 4 onglets en suivant :
- docs/specs/01-ARCHITECTURE-TECHNIQUE.md (section 4)
- docs/specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md
- docs/specs/03-DESIGN-SYSTEM.md (sections 1 à 5, dont Logo & Splash Screen)
- docs/specs/10-STRATEGIE-TESTS.md (ValueKeys obligatoires)

Tâches :
1. Configurer `l10n.yaml`, `lib/l10n/app_fr.arb` et `lib/l10n/app_en.arb` avec les libellés de navigation, vues calendrier, actions communes et paramètres.
2. Implémenter `lib/core/theme/` (`AppColors`, `AppTheme.light()`, `AppTheme.dark()`, `AppSpacing`, `AppRadius`).
3. Configurer le branding Android & iOS selon `03-DESIGN-SYSTEM.md` section 5 :
   - Vérifier/placer les assets sources dans `assets/branding/` (`app_icon.png`, `app_icon_foreground.png`, `app_icon_monochrome.png`, `splash_logo_light.png`, `splash_logo_dark.png`).
   - Configurer `icons_launcher` et exécuter `dart run icons_launcher:create` (icône iOS sans alpha + Adaptive/Monochrome Android).
   - Configurer `flutter_native_splash` (clair `#F5F6F8` / sombre `#0F1115`, Android 12+ & iOS) et exécuter `dart run flutter_native_splash:create`.
   - Intégrer `FlutterNativeSplash.preserve(...)` et `FlutterNativeSplash.remove()` dans `lib/main.dart` pour une transition sans flash.
4. Implémenter les composants partagés dans `lib/core/widgets/` en petites classes privées/publiques composables (`const`, zéro méthode helper `_buildX`) : `OkBottomNavBar`, `OkSegmentedPill`, `OkFloatingAddButton`, `OkGroupedCard`, `OkFilterMenu`, `OkSheetHandle`, `CurrentTimeLine`.
5. Configurer `GoRouter` (`StatefulShellRoute.indexedStack`) avec les 4 onglets (`Événements`, `Ma journée`, `À faire`, `Notes`) et les `ValueKey` exactes (`nav_tab_calendar`, `nav_tab_my_day`, `nav_tab_tasks`, `nav_tab_notes`, `fab_add`).
6. Écrire les tests de widgets dans `test/core/widgets/` et `test/core/router/` vérifiant les modes clair/sombre, la conservation d'état des 4 onglets et les labels `Semantics`.

Garde-fous : `dart format .`, `flutter analyze` (0 warning), `flutter test` (100 % vert).
```

---

### Lot 2 — Base de données Drift (SQLite) & Paramètres persistants

> **Prompt à copier-coller :**

```text
Implémente la couche de persistance locale Drift (SQLite) et le repository des paramètres en suivant :
- docs/specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md
- docs/specs/04-MODELE-DONNEES.md (intégralité des tables et colonnes)
- docs/specs/10-STRATEGIE-TESTS.md

Tâches :
1. Définir toutes les tables Drift dans `lib/core/database/tables/` : `local_calendars`, `events`, `event_extensions`, `reminders`, `task_lists`, `tasks`, `subtasks`, `note_folders`, `note_tags`, `notes`, `note_tag_links`, `note_attachments`, `holiday_cache`, `weather_cache`, `app_settings`.
2. Implémenter `AppDatabase` avec initialisation par défaut (agenda local `Mon agenda`, ligne `app_settings`, listes par défaut `Personnel`, `Travail`, `Courses` désactivables en mode test) et les DAOs réactifs (`watch*`).
3. Implémenter `SettingsRepository` + providers Riverpod réactifs (pilote déjà `themeMode` et `locale` dans `App`).
4. Générer le code (`dart run build_runner build --delete-conflicting-outputs`).
5. Écrire des tests unitaires complets sur `NativeDatabase.memory()` vérifiant le schéma, les contraintes FK (`CASCADE` / `SET NULL`), les streams réactifs et `SettingsRepository`.

Garde-fous : `dart format .`, `flutter analyze`, `flutter test`.
```

---

### Lot 3 — Moteur Calendrier (RRULE, Fuseaux, Fériés FR, Sync hybride & Notifications)

> **Prompt à copier-coller :**

```text
Implémente la couche `domain/` et `data/` du module Calendrier ainsi que le service de notifications locales en suivant :
- docs/specs/01-ARCHITECTURE-TECHNIQUE.md (sections 5 & 6)
- docs/specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md
- docs/specs/04-MODELE-DONNEES.md (sections 3 & 4)
- docs/specs/05-SPEC-CALENDRIER.md (section 5)
- docs/specs/10-STRATEGIE-TESTS.md

Tâches :
1. Modéliser `CalendarItem` (`sealed class`) et `CalendarEvent` (Freezed) dans `features/calendar/domain/`.
2. Implémenter `RruleEngine` (RFC 5545 : `DAILY`, `WEEKLY`, `MONTHLY`, `YEARLY`, `INTERVAL`, `BYDAY`, `BYMONTHDAY`, `COUNT`, `UNTIL`, `exdates`, scission d'occurrence/série) et la gestion du verrouillage de fuseau horaire.
3. Implémenter `HolidayService` (calcul algorithmique hors-ligne des jours fériés FR + Alsace-Moselle, extensible par pays).
4. Définir les interfaces `NativeCalendarGateway` et `ContactsGateway` et leurs implémentations dans `data/`, plus la réconciliation hybride avec `event_extensions`.
5. Implémenter `LocalNotificationService` dans `core/notifications/` (canaux Android, fenêtre glissante ≤ 60 notifications, non-duplication natif, payload JSON de routage).
6. Écrire tous les tests unitaires définis dans `10-STRATEGIE-TESTS.md` (RRULE, fuseaux, jours fériés, sync hybride, contacts, notifications) avec `FakeClock` et mocks/fakes.

Garde-fous : `build_runner`, `dart format .`, `flutter analyze`, `flutter test`.
```

---

### Lot 4 — Calendrier UI : les 5 vues & Filtres

> **Prompt à copier-coller :**

```text
Implémente l'écran Calendrier (`/calendar`), ses 5 vues fidèles aux captures Honor 600 Smart et le menu Filtre en suivant :
- docs/specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md
- docs/specs/03-DESIGN-SYSTEM.md
- docs/specs/05-SPEC-CALENDRIER.md (sections 1 & 2)
- docs/specs/10-STRATEGIE-TESTS.md (ValueKeys obligatoires)

Tâches :
1. Implémenter l'AppBar dynamique (`Déc. 2026` / `2026`, sélecteur rapide mois/année, bouton Aujourd'hui contextuel, Recherche, Filtre `OkFilterMenu`, Menu `⋮`) et le sélecteur segmenté 5 vues (`Année`, `Mois`, `Semaine`, `Jour`, `Événements`).
2. Implémenter les 5 vues :
   - `YearView` (grille 3×4, mois courant corail, tap → vue Mois)
   - `MonthView` (grille 6 semaines, numéros de semaine optionnels, badges multi-sources, dates importantes/fériés, tiroir inférieur redimensionnable, état vide `Aucun événement`)
   - `WeekView` (numéro de semaine `51 S`, grille horaire 7j, chevauchements, ligne heure courante, autorisation rotation paysage + modale d'astuce rotation unique)
   - `DayView` (bandeau semaine glissant + timeline horaire + pilule/ligne heure courante)
   - `AgendaView` (liste chronologique groupée par date, barre colorée, événements passés grisés, bouton `Évènements après le ...`)
3. Connecter `OkFilterMenu` aux filtres persistants (événements ignorés, tâches, notes avec rappel, visibilité par agenda).
4. Poser toutes les `ValueKey` contractuelles (`calendar_view_*`, `calendar_filter_button`, `filter_*`, etc.).
5. Écrire les tests de widgets couvrant les 5 vues, le mode paysage de la vue Semaine (sans overflow) et le menu Filtre.

Garde-fous : `dart format .`, `flutter analyze`, `flutter test`.
```

---

### Lot 5 — Formulaire Événement, Images jointes, Contacts & Fiche Détail

> **Prompt à copier-coller :**

```text
Implémente le formulaire complet Ajouter/Modifier un événement et la fiche Détail en suivant :
- docs/specs/03-DESIGN-SYSTEM.md
- docs/specs/05-SPEC-CALENDRIER.md (sections 3 & 4)
- docs/specs/10-STRATEGIE-TESTS.md

Tâches :
1. Implémenter `LocalMediaStorage` dans `core/storage/` pour copier/supprimer proprement les images jointes.
2. Implémenter le bottom sheet plein écran `EventFormSheet` (`/event/new`, `/event/:id/edit`) :
   - 4 types Honor (`par défaut`, `Anniversaires`, `Jours importants`, raccourci `À faire`)
   - Sélecteur emoji + `Intitulé` (`event_title_input`)
   - `Journée entière` (`event_all_day_switch`), `Début`/`Fin` avec maintien `fin >= début`, `Fréquence` (RRULE complète), `Fuseau horaire`
   - Multi-rappels (`Ajouter un rappel`, suppression `×`)
   - `Lieu`, `Compte/Agenda` coloré, `Priorité`, `Participants` (Contacts + email libre), `Description` + `Ajouter une image`
3. Implémenter `EventDetailScreen` (`/calendar/event/:id`) : affichage complet, zoom image, section *Notes liées*, actions Modifier / Dupliquer / Ignorer / Supprimer (avec dialogue occurrence unique vs suivants vs tous pour récurrents).
4. Écrire les tests unitaires du contrôleur de formulaire et les tests widgets de création/validation/édition/suppression.

Garde-fous : `dart format .`, `flutter analyze`, `flutter test`.
```

---

### Lot 6 — Module « À faire » (To-do list) & Intégration Calendrier

> **Prompt à copier-coller :**

```text
Implémente l'intégralité du module « À faire » (`/tasks`) et sa projection dans le Calendrier en suivant :
- docs/specs/04-MODELE-DONNEES.md (sections 2.5 à 2.7)
- docs/specs/07-SPEC-A-FAIRE.md
- docs/specs/10-STRATEGIE-TESTS.md

Tâches :
1. Implémenter `TaskRepositoryImpl` (CRUD tâches, sous-tâches, listes personnalisées, cochage avec génération de la prochaine occurrence si récurrente, planification/annulation des rappels locaux).
2. Implémenter `TasksScreen` : AppBar (`>≡ Tout`, tri/groupement, recherche, filtre), tiroir latéral des listes (`TaskListsDrawer` + gestion CRUD listes), sections repliables (`En retard`, `Aujourd'hui`, `Demain`, `À venir`, `Aucune date`, `Terminées`), `TaskCard` avec swipe vers la gauche (Reporter / Liste / Supprimer) et cochage animé avec `Undo`.
3. Implémenter `TaskQuickAddSheet` collé au-dessus du clavier (`task_quick_add_input`, `task_quick_add_desc`, `task_quick_add_due_button`, `task_quick_add_more_button`, `task_quick_add_submit`).
4. Implémenter `TaskDetailScreen` (`/tasks/:id`) avec sous-tâches cochables/réordonnables, récurrence, priorité, rappels et conversion en événement.
5. Brancher la projection `TaskCalendarItem` dans le flux unifié du Calendrier (avec cochage inline synchronisé).
6. Écrire les tests unitaires (groupement, tri, récurrence au cochage, sous-tâches) et tests widgets.

Garde-fous : `dart format .`, `flutter analyze`, `flutter test`.
```

---

### Lot 7 — Module « Notes » : Dossiers, Tags & Éditeur riche structuré

> **Prompt à copier-coller :**

```text
Implémente le module « Notes » (`/notes` et éditeur `/notes/:id`) hors intégration calendrier (traitée au Lot 8) en suivant :
- docs/specs/04-MODELE-DONNEES.md (section 2.8)
- docs/specs/08-SPEC-NOTES.md (sections 1 & 2)
- docs/specs/10-STRATEGIE-TESTS.md

Tâches :
1. Modéliser `NoteBlock` (`sealed class` : `HeadingBlock`, `ParagraphBlock` avec spans bold/italic/underline, `BulletListBlock`, `NumberedListBlock`, `ChecklistBlock`) + sérialisation JSON défensive et extracteur `plain_text` + export Markdown.
2. Implémenter `NoteRepositoryImpl` (CRUD notes, dossiers, étiquettes, pièces jointes images, épinglage, conversion note/checklist en tâche).
3. Implémenter `NotesScreen` : AppBar (`>≡`, toggle Liste/Grille `notes_layout_toggle`, Recherche, Tri), tiroir `NotesFolderDrawer`, barre horizontale de filtres tags, section *Épinglées*, `NoteCard` (aperçu texte/checklist/miniature image/badges).
4. Implémenter `NoteEditorScreen` : auto-save débouncé, champ titre (`note_title_input`), corps riche (`note_body_input`), barre d'outils au-dessus du clavier (`B/I/U`, `H1/H2`, checklist `note_toolbar_checklist`, listes, image), galerie pièces jointes, bouton épingler (`note_pin_button`), menu `⋮` (dossier, tags, couleur, convertir en tâche, exporter, supprimer).
5. Écrire les tests unitaires (sérialisation/désérialisation `NoteBlock`, tolérance JSON corrompu, `plain_text`, conversion en tâche) et tests widgets.

Garde-fous : `dart format .`, `flutter analyze`, `flutter test`.
```

---

### Lot 8 — Rappels de Notes intégrés au Calendrier & Lien Événement/Date

> **Prompt à copier-coller :**

```text
Implémente les rappels de notes avec notification locale et affichage intégré dans le Calendrier (et lien vers événement/date) en suivant :
- docs/specs/04-MODELE-DONNEES.md
- docs/specs/05-SPEC-CALENDRIER.md
- docs/specs/08-SPEC-NOTES.md (section 3)
- docs/specs/10-STRATEGIE-TESTS.md

Tâches :
1. Implémenter `NoteReminderSheet` ouvert depuis `note_reminder_button` : raccourcis rapides, date/heure, récurrence optionnelle, switch `Afficher dans le calendrier` (`note_show_in_calendar_switch`, `true` par défaut), bouton enregistrer (`note_reminder_save_button`) et suppression du rappel.
2. Planifier/annuler la notification locale sur le canal `ok_agenda_notes` (clic → ouvre `/notes/:id`).
3. Projeter les notes avec `reminder_at != null` ou `linked_date != null` (et `show_in_calendar == true`) en `NoteReminderCalendarItem` dans le flux unifié du Calendrier (toutes les 5 vues, avec icône note+cloche et tap ouvrant `/notes/:id`) et connecter le filtre `Afficher les notes / Masquer les notes`.
4. Implémenter le sélecteur *Lier à un événement ou une date* dans l'éditeur de note et afficher les notes liées dans `EventDetailScreen` (avec action *Ajouter une note liée*).
5. Écrire les tests unitaires de projection/filtrage/notifications et les tests widgets vérifiant l'apparition et le masquage d'une note à rappel dans le Calendrier.

Garde-fous : `dart format .`, `flutter analyze`, `flutter test`.
```

---

### Lot 9 — Module « Ma journée » : Météo Open-Meteo, Liste unifiée & Swipe lendemain

> **Prompt à copier-coller :**

```text
Implémente l'onglet « Ma journée » (`/my-day`) avec météo réelle Open-Meteo et navigation vers le lendemain en suivant :
- docs/specs/03-DESIGN-SYSTEM.md
- docs/specs/06-SPEC-MA-JOURNEE.md
- docs/specs/10-STRATEGIE-TESTS.md

Tâches :
1. Implémenter `OpenMeteoService` (forecast 2 jours + geocoding ville manuelle), le mapping complet des codes WMO (FR/EN) et `WeatherRepositoryImpl` avec cache Drift `weather_cache` (TTL 30 min) et repli hors-ligne gracieux.
2. Implémenter `MyDayAgendaUseCase` agrégeant pour un jour donné : tâches en retard (si aujourd'hui), section journée entière et liste chronologique unifiée (événements + tâches + notes avec rappel) respectant les filtres.
3. Implémenter `MyDayScreen` : AppBar (`Ma journée` + date, `my_day_go_calendar`, `my_day_filter_button`, `⋮`), `WeatherBannerCard` (`my_day_weather_card`, dégradé bleu, salutation selon l'heure, feuille détail météo), liste unifiée (cochage inline des tâches, tap ouvrant événement/tâche/note), état vide illustré SVG, et indicateur/geste *swipe vers le haut* (`my_day_tomorrow_hint`) ouvrant la vue *Demain*.
4. Écrire les tests unitaires (Open-Meteo DTO/erreurs, cache 30 min, mapping WMO, °C/°F, agrégateur, salutations via `FakeClock`) et tests widgets.

Garde-fous : `dart format .`, `flutter analyze`, `flutter test`.
```

---

### Lot 10 — Recherche unifiée (3 onglets), Paramètres complets & Permissions

> **Prompt à copier-coller :**

```text
Implémente la Recherche unifiée (`/search`), l'écran Paramètres complet (`/settings` et sous-écrans) et le service de permissions en suivant :
- docs/specs/03-DESIGN-SYSTEM.md
- docs/specs/09-SPEC-TRANSVERSAL.md
- docs/specs/10-STRATEGIE-TESTS.md

Tâches :
1. Implémenter `UnifiedSearchUseCase` (insensible à la casse et aux accents, débouncée 200 ms) et `SearchScreen` (`/search`) avec `search_input`, `OkSegmentedPill` 3 onglets (`search_tab_events`, `search_tab_tasks`, `search_tab_notes`), compteurs, recherches récentes et navigation vers la fiche choisie.
2. Implémenter `SettingsScreen` et ses sous-écrans (`/settings/calendars`, `/settings/holidays`, `/settings/weather`) couvrant toutes les sections de `09-SPEC-TRANSVERSAL.md` (y compris la section *À propos* affichant la licence **EUPL-1.2**, l'attribution Open-Meteo et `showLicensePage`) avec les `ValueKey` requises (`settings_week_numbers_switch`, `settings_first_day_tile`, `settings_theme_tile`, `settings_locale_tile`).
3. Implémenter `PermissionService` avec demandes just-in-time, explications préalables et parcours de dégradation gracieuse en cas de refus ou mode hors-ligne.
4. Écrire les tests unitaires (normalisation recherche, persistance paramètres, gestion refus permissions) et tests widgets.

Garde-fous : `dart format .`, `flutter analyze`, `flutter test`.
```

---

### Lot 11 — Suite E2E complète (`E2E-01` à `E2E-12`), CI E2E/Release, Audit Accessibilité & Couverture LCOV

> **Prompt à copier-coller :**

```text
Implémente la suite complète de tests E2E, finalise les workflows GitHub Actions E2E & Release, réalise l'audit d'accessibilité et vérifie la couverture globale en suivant :
- docs/specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md
- docs/specs/10-STRATEGIE-TESTS.md (sections 4 & 5)
- docs/specs/12-CI-CD-GITHUB-ACTIONS.md (sections 4 & 5)

Tâches :
1. Finaliser les gateways fakes déterministes injectées dans `lib/main_test.dart` (`FakeNativeCalendarGateway`, `FakeContactsGateway`, `FakeWeatherGateway`, `FakeLocationService`, `FakeNotificationService`, `FixedClock`) afin que tous les tests E2E s'exécutent sans dépendance réseau ni popup OS.
2. Implémenter les 12 fichiers de tests E2E dans `integration_test/` couvrant exactement `E2E-01` à `E2E-12` (définis dans `10-STRATEGIE-TESTS.md`), ainsi qu'un point d'entrée agrégé `integration_test/app_test.dart`.
3. Exécuter la suite E2E via `flutter test integration_test` (et/ou `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart`) sur émulateur/simulateur et corriger toute anomalie détectée.
4. Créer `.github/workflows/e2e.yml` (émulateur Android + simulateur iOS) et `.github/workflows/release.yml` (tags `v*.*.*`, builds Android/iOS, checksums SHA-256 et GitHub Release EUPL-1.2), et activer la vérification stricte du seuil de couverture ≥ 75 % dans `.github/workflows/ci.yml`.
5. Lancer l'audit d'accessibilité (cibles tactiles ≥ 48 dp, contrastes clair/sombre, labels `Semantics`, `textScaler`) et corriger les écarts.
6. Exécuter `flutter test --coverage` et vérifier que les seuils de couverture (≥ 85 % sur `domain/`, ≥ 75 % global hors code généré) sont atteints.

Garde-fous finaux : `dart format --output=none --set-exit-if-changed .`, `flutter analyze` (0 erreur, 0 warning), `flutter test --coverage` (100 % vert), `flutter test integration_test` (12/12 verts).
```
