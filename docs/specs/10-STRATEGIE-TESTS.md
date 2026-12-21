# 10 — Stratégie de Tests : Unitaires, Widgets & E2E

> **Références liées** : [01-ARCHITECTURE-TECHNIQUE.md](./01-ARCHITECTURE-TECHNIQUE.md) · [02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md](./02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md) · [11-FEUILLE-DE-ROUTE-PROMPTS.md](./11-FEUILLE-DE-ROUTE-PROMPTS.md)

---

## 1. Pyramide de tests & Objectifs qualité

Ok-Agenda impose une pyramide de tests complète exécutable en local, via le **Dart and Flutter MCP Server** et en CI :

| Niveau | Répertoire | Outils | Objectif de couverture / portée |
| :--- | :--- | :--- | :--- |
| **Tests unitaires** | `test/core/`, `test/features/<f>/domain/`, `test/features/<f>/data/` | `flutter_test`, `mockito` (`@GenerateNiceMocks`), Drift `NativeDatabase.memory()`, Riverpod `ProviderContainer` | **≥ 85 %** sur `domain/` et moteurs critiques (RRULE, sync hybride, rappels, jours fériés, météo, sérialisation notes) |
| **Tests de widgets** | `test/features/<f>/presentation/`, `test/core/widgets/` | `flutter_test` (`WidgetTester`), `ProviderScope(overrides: [...])` | Tous les écrans et composants clés, mode clair/sombre, portrait/paysage Semaine, sémantique a11y |
| **Tests E2E (Intégration)** | `integration_test/` + `test_driver/integration_test.dart` | `integration_test`, `flutter_driver`, `lib/main_test.dart` (`enableFlutterDriverExtension()`) | **13 scénarios critiques (`E2E-01` à `E2E-13`)** + test natif `native_notifications_e2e_test.dart` |
| **Couverture globale** | `coverage/lcov.info` | `flutter test --coverage` | **≥ 75 %** de couverture lignes hors fichiers générés (`*.g.dart`, `*.freezed.dart`) |

---

## 2. Tests Unitaires (`test/`)

### 2.1 Conventions
- L'arborescence `test/` est le **miroir exact** de `lib/` avec le suffixe `_test.dart` (ex. `lib/features/calendar/domain/rrule_engine.dart` → `test/features/calendar/domain/rrule_engine_test.dart`).
- Toute dépendance temporelle passe par un `FakeClock` injecté (aucun `DateTime.now()` non injectable dans la logique métier).
- Les DAOs et repositories Drift sont testés contre une vraie base SQLite en mémoire (`NativeDatabase.memory()`), garantissant la validité réelle des requêtes SQL, contraintes FK et migrations.
- Les contrôleurs Riverpod sont testés isolément via `ProviderContainer(overrides: [...])` avec `addTearDown(container.dispose)`.

### 2.2 Matrice obligatoire des tests unitaires par module

| Module | Sujets critiques à tester unitairement |
| :--- | :--- |
| **Core / Base Drift** | Création du schéma, migrations, contraintes `ON DELETE CASCADE` / `SET NULL`, valeurs par défaut `app_settings` et `Mon agenda`. |
| **Core / Notifications** | Calcul des dates de déclenchement (rappel X min avant, événement journée entière à 09:00), fenêtre glissante ≤ 60 notifications (limite iOS 64), non-duplication pour événements natifs, annulation à la suppression. |
| **Calendrier — RRULE** | Expansion bornée `DAILY`, `WEEKLY` (multi-jours `BYDAY`), `MONTHLY` (fin de mois 31 → 28/29 fév.), `YEARLY` (années bissextiles), `INTERVAL`, `COUNT`, `UNTIL`, exclusion `exdates_json`, scission de série (« cette occurrence », « cet événement et suivants »). |
| **Calendrier — Sync hybride** | Fusion événements locaux + natifs, rattachement et préservation des `event_extensions` (`priority`, `emoji`, `imagePath`, `eventType`), nettoyage des orphelins lors d'une suppression côté OS, résilience quand la permission calendrier est refusée. |
| **Calendrier — Fériés & Contacts** | Calcul exact de Pâques, Ascension, Pentecôte et jours fixes FR sur plusieurs années (bissextiles et non bissextiles), option Alsace-Moselle ; calcul d'âge des anniversaires Contacts (avec et sans année de naissance). |
| **Calendrier — Fuseaux** | Affichage fuseau local vs mode *Verrouillage fuseau horaire* (`lock_timezone = true`). |
| **Ma journée — Météo** | Parsing DTO Open-Meteo (cas nominaux + champs manquants / JSON malformé), mapping complet codes WMO → libellés/icônes, conversion °C ↔ °F, validité du cache 30 min, repli hors-ligne. |
| **Ma journée — Agrégateur** | Combinaison ordonnée `CalendarItem` (tâches en retard + journée entière + événements + tâches + notes rappel), respect strict des filtres actifs, salutation selon l'heure (`FakeClock`). |
| **À faire** | Groupement exact (`En retard`, `Aujourd'hui`, `Demain`, `À venir`, `Aucune date`, `Terminées`), tris multiples, cochage d'une tâche récurrente générant la prochaine occurrence, progression des sous-tâches, suppression de liste sans perte des tâches. |
| **Notes** | Sérialisation / désérialisation `List<NoteBlock>` (`content_json`), génération automatique de `plain_text`, tolérance aux JSON corrompus, projection `NoteReminderCalendarItem` quand `reminder_at != null && show_in_calendar == true`, conversion note/checklist → tâche + sous-tâches, export Markdown. |
| **Recherche unifiée** | Normalisation accents/casse (`é` = `e`), recherche sur les 3 onglets, dédoublonnage et tri par pertinence/date. |

---

## 3. Tests de Widgets (`test/features/.../presentation/`)

Chaque écran et composant réutilisable dispose de tests `testWidgets` avec `ProviderScope(overrides: [...])` couvrant :
- **Design System (`test/core/widgets/`)** : `OkBottomNavBar` (4 onglets + sélection), `OkSegmentedPill` (changement de segment), `OkFilterMenu`, rendu sans erreur en **mode clair et mode sombre**.
- **Calendrier** : bascule entre les 5 vues (`Année`, `Mois`, `Semaine`, `Jour`, `Événements`), affichage de la colonne numéro de semaine quand activée, bascule en taille paysage (`tester.view.physicalSize = const Size(2400, 1080)`) sur la vue Semaine sans `RenderFlex overflowed`, validation du formulaire *Ajouter un événement* (désactivation de `✓` si titre vide, ajustement automatique `fin >= début`).
- **Ma journée** : état vide illustré vs état rempli, affichage de la carte météo (cache / non configurée / chargée), déclenchement de la vue *Demain* par swipe ou tap.
- **À faire** : ouverture du bottom sheet d'ajout rapide, ajout d'une tâche, cochage + SnackBar `Annuler`, swipe gauche révélant les actions.
- **Notes** : bascule Liste/Grille, création d'une checklist interactive, ouverture du bottom sheet Rappel avec switch *Afficher dans le calendrier* activé par défaut.
- **Accessibilité** : vérification de la présence des labels `Semantics` et des tailles tactiles minimales (`≥ 48 × 48 dp`) sur les boutons icônes.

---

## 4. Tests E2E / Intégration (`integration_test/`)

### 4.1 Architecture officielle Flutter E2E (compatible MCP)
Conformément aux bonnes pratiques Flutter (`integration_test` + Flutter Driver) :
1. **Dépendances `dev_dependencies`** :
   - `integration_test: { sdk: flutter }`
   - `flutter_driver: { sdk: flutter }`
   - `flutter_test: { sdk: flutter }`
2. **Point d'entrée dédié `lib/main_test.dart`** :
   - Appelle `enableFlutterDriverExtension();` avant `runApp(...)` afin de permettre l'exploration interactive via Dart/Flutter MCP (`launch_app`, `get_widget_tree`, `tap`, `enter_text`).
   - Injecte une base Drift isolée (ou réinitialisée au lancement) et des **gateways fakes déterministes** (`FakeNativeCalendarGateway`, `FakeContactsGateway`, `FakeWeatherGateway`, `FakeLocationService`, `FakeNotificationService`, `FixedClock`) afin que les tests E2E ne dépendent ni du réseau, ni du GPS, ni des popups système OS.
3. **Host driver `test_driver/integration_test.dart`** :
   ```dart
   import 'package:integration_test/integration_test_driver.dart';

   Future<void> main() => integrationDriver();
   ```
4. **Tests E2E dans `integration_test/`** :
   - Initialisation obligatoire : `IntegrationTestWidgetsFlutterBinding.ensureInitialized();`
   - Utilisation de `tester.pumpAndSettle()` (avec précaution si animation infinie) et `tester.scrollUntilVisible(...)` pour les listes paresseuses.

### 4.2 Catalogue contractuel des `ValueKey` obligatoires

Tous les agents implémentant l'UI **doivent poser exactement ces `ValueKey`** afin de garantir la stabilité des tests widgets et E2E :

| Domaine | `ValueKey` obligatoire | Élément ciblé |
| :--- | :--- | :--- |
| **Navigation globale** | `nav_tab_calendar`, `nav_tab_my_day`, `nav_tab_tasks`, `nav_tab_notes` | 4 onglets de `OkBottomNavBar` |
| **Action globale** | `fab_add` | Bouton flottant `+` de l'onglet actif |
| **Calendrier — En-tête** | `calendar_search_button`, `calendar_filter_button`, `calendar_more_button` | Boutons AppBar Calendrier |
| **Calendrier — Vues** | `calendar_view_year`, `calendar_view_month`, `calendar_view_week`, `calendar_view_day`, `calendar_view_agenda` | 5 segments de `OkSegmentedPill` |
| **Calendrier — Filtres** | `filter_show_tasks`, `filter_hide_tasks`, `filter_show_notes`, `filter_hide_notes` | Options du menu `OkFilterMenu` |
| **Formulaire Événement** | `event_title_input`, `event_all_day_switch`, `event_location_input`, `event_save_button`, `event_type_default`, `event_type_birthday`, `event_type_important`, `event_type_task` | Champs et actions du formulaire Ajouter/Modifier |
| **Ma journée** | `my_day_weather_card`, `my_day_go_calendar`, `my_day_filter_button`, `my_day_tomorrow_hint` | Composants principaux de *Ma journée* |
| **À faire** | `tasks_drawer_button`, `tasks_sort_button`, `tasks_search_button`, `tasks_filter_button`, `task_quick_add_input`, `task_quick_add_desc`, `task_quick_add_due_button`, `task_quick_add_more_button`, `task_quick_add_submit` | Écran À faire & bottom sheet d'ajout rapide |
| **Notes** | `notes_drawer_button`, `notes_layout_toggle`, `notes_search_button`, `note_title_input`, `note_body_input`, `note_pin_button`, `note_reminder_button`, `note_toolbar_checklist`, `note_show_in_calendar_switch`, `note_reminder_save_button` | Écran Notes, éditeur & feuille Rappel |
| **Recherche** | `search_input`, `search_tab_events`, `search_tab_tasks`, `search_tab_notes` | Écran Recherche unifiée |
| **Paramètres** | `settings_week_numbers_switch`, `settings_first_day_tile`, `settings_theme_tile`, `settings_locale_tile` | Options clés de l'écran Paramètres |

### 4.3 Catalogue des 13 scénarios E2E critiques (`integration_test/`)

| ID | Fichier | Parcours utilisateur vérifié de bout en bout |
| :--- | :--- | :--- |
| **E2E-01** | `navigation_shell_test.dart` | Navigation entre les 4 onglets (`Événements` → `Ma journée` → `À faire` → `Notes` → `Événements`) et vérification de la conservation d'état (vue Semaine conservée). |
| **E2E-02** | `calendar_views_test.dart` | Parcours des 5 vues (`Année` → tap sur un mois → `Mois` → `Semaine` → `Jour` → `Événements`), affichage des jours fériés FR et absence d'erreur layout. |
| **E2E-03** | `event_crud_test.dart` | Création d'un événement complet (type `Jours importants`, emoji, titre, lieu, priorité Haute, rappel), vérification dans les vues `Mois` et `Événements`, modification puis suppression. |
| **E2E-04** | `event_recurrence_test.dart` | Création d'un anniversaire récurrent annuel (`Happy birthday!`), vérification de ses occurrences sur l'année N et N+1 dans la vue `Événements`, suppression d'une seule occurrence (`exdate`). |
| **E2E-05** | `native_sync_hybrid_test.dart` | Synchronisation avec `FakeNativeCalendarGateway` : affichage d'un événement natif, ajout d'une priorité/emoji locale (`event_extension`), re-sync et vérification que les métadonnées locales sont conservées. |
| **E2E-06** | `my_day_weather_tomorrow_test.dart` | Ouverture de `Ma journée`, vérification de la carte météo mockée et de la liste unifiée du jour, swipe vers le haut (ou tap indicateur) vers la vue *Demain* et retour. |
| **E2E-07** | `tasks_quick_add_and_swipe_test.dart` | Ajout rapide d'une tâche datée aujourd'hui via bottom sheet, ouverture de la fiche pour ajouter 2 sous-tâches, cochage avec vérification de l'état, swipe gauche pour reporter/supprimer avec `Undo`. |
| **E2E-08** | `tasks_calendar_filter_test.dart` | Création d'une tâche datée aujourd'hui → vérification qu'elle apparaît dans l'onglet `Événements` → ouverture du filtre `Masquer les tâches` → disparition → `Afficher les tâches` → réapparition. |
| **E2E-09** | `notes_rich_editor_test.dart` | Création d'une note avec titre, checklist interactive, attribution d'un dossier et d'une étiquette, épinglage et vérification dans la section *Épinglées* en mode liste et grille. |
| **E2E-10** | `note_reminder_in_calendar_test.dart` | **Parcours clé** : ajout d'un rappel sur une note avec `Afficher dans le calendrier = ON` → vérification de son apparition dans `Événements` (vue Mois & Jour) et dans `Ma journée` → tap depuis le calendrier ouvrant l'éditeur de la note → masquage via le filtre `Masquer les notes`. |
| **E2E-11** | `unified_search_test.dart` | Recherche d'un mot-clé commun sur les 3 onglets `Événements`, `À faire` et `Notes` dans `/search`, puis ouverture d'un résultat de chaque type. |
| **E2E-12** | `settings_theme_locale_offline_test.dart` | Ouverture de `/settings` : activation du numéro de semaine (vérifié en vue Mois), changement du 1er jour de semaine (`Dimanche`), bascule thème Sombre, changement de langue `FR → EN`, et vérification de résilience en mode hors-ligne / permission GPS refusée. |
| **E2E-13** | `notifications_reminders_test.dart` | Chaîne complète des notifications locales : demande de permission just-in-time lors du 1er rappel, planification sur les 3 canaux (`events`, `tasks`, `notes`), annulation automatique à la complétion d'une tâche, et routage au tap vers la fiche cible via GoRouter. |

> **Test E2E natif réel (`native_notifications_e2e_test.dart`)** : exécutable sur émulateur Android ou simulateur iOS connecté (`flutter test integration_test/native_notifications_e2e_test.dart -d <device_id>`), vérifie la création réelle des canaux, `zonedSchedule`, `pendingNotificationRequests()` côté OS et l'annulation.

---

## 5. Commandes d'exécution (Local & CI)

```bash
# 1. Analyse statique & formatage
dart format --output=none --set-exit-if-changed .
flutter analyze

# 2. Tests unitaires + widgets + couverture LCOV
flutter test --coverage

# 3. Tests E2E sur émulateur Android / simulateur iOS connecté
flutter test integration_test

# 4. Exécution E2E via Flutter Driver (compatible profilage / CI)
flutter drive \
  --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart
```

> Pour l'automatisation complète de ces commandes sur GitHub (analyse, couverture, builds Android/iOS, E2E émulateur/simulateur et releases), voir [12-CI-CD-GITHUB-ACTIONS.md](./12-CI-CD-GITHUB-ACTIONS.md).
