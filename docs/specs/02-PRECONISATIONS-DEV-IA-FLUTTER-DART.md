# 02 — Préconisations Développement IA (Flutter & Dart)

> **Sources officielles** : [docs.flutter.dev/ai/get-started](https://docs.flutter.dev/ai/get-started) · [dart.dev/ai](https://dart.dev/ai) · [dart.dev/tools/mcp-server](https://dart.dev/tools/mcp-server)
> **Références liées** : [01-ARCHITECTURE-TECHNIQUE.md](./01-ARCHITECTURE-TECHNIQUE.md) · [10-STRATEGIE-TESTS.md](./10-STRATEGIE-TESTS.md) · [11-FEUILLE-DE-ROUTE-PROMPTS.md](./11-FEUILLE-DE-ROUTE-PROMPTS.md)

---

## 1. Objectif

Ce document définit les règles, outils et garde-fous officiels de l'écosystème **Flutter & Dart** que tout agent IA (Antigravity, Claude Code, Cursor, Gemini CLI, etc.) **doit appliquer** lors de l'implémentation d'Ok-Agenda. Il garantit :
- l'utilisation d'API Flutter/Dart à jour (zéro hallucination, zéro API dépréciée),
- un code strictement idiomatique conforme à *Effective Dart*,
- une boucle de vérification automatisée fiable à chaque itération.

---

## 2. Outillage officiel Flutter & Dart pour agents IA

### 2.1 Dart and Flutter MCP Server (`dart mcp-server`)
L'assistant de code doit être connecté au **Dart and Flutter MCP Server** (intégré au SDK Dart / fourni par le plugin officiel `Dart and Flutter`). Avant d'improviser des commandes shell ou de deviner une signature d'API, l'agent privilégie les capacités MCP suivantes :

| Capacité MCP | Usage attendu sur Ok-Agenda |
| :--- | :--- |
| **Analyse statique & diagnostics** | Vérifier les erreurs et warnings du compilateur/linter en temps réel après chaque édition. |
| **Résolution de symboles & docs** | Résoudre les types, signatures et documentations exactes des packages (Drift, Riverpod, GoRouter, `device_calendar`) avant de les invoquer. |
| **Gestion de packages (`pub.dev`)** | Rechercher les versions compatibles et ajouter proprement les dépendances via `flutter pub add`. |
| **Exécution de tests & formatage** | Lancer `flutter test`, analyser les stack traces d'échec et formater avec `dart format`. |
| **Introspection runtime & Hot Reload** | Sur une instance `flutter run -t lib/main_test.dart`, inspecter l'arbre de widgets (`get_widget_tree`), capturer les erreurs runtime (`get_runtime_errors`), tester les parcours UI et déclencher le **Hot Reload** après modification de widgets. |

### 2.2 Developer Knowledge MCP Server
Lorsque l'agent a un doute sur une API récente de Flutter, Dart, Material 3 ou des intégrations plateforme, il interroge la documentation officielle (`docs.flutter.dev`, `dart.dev`) via le serveur **Developer Knowledge MCP** plutôt que de se fier uniquement à sa mémoire d'entraînement.

### 2.3 Agent Skills & Package Skills (`package:skills`)
Conformément aux recommandations `docs.flutter.dev/ai` et `dart.dev/ai` :
- **Progressive Disclosure** : ne charger une skill (`SKILL.md`) que lorsque la tâche courante correspond à son domaine, afin de préserver la fenêtre de contexte.
- **Skills officielles à mobiliser sur Ok-Agenda** :
  - `flutter-apply-architecture-best-practices` (Lot 0 / Lot 1)
  - `flutter-setup-declarative-routing` (Lot 1 — GoRouter)
  - `flutter-setup-localization` (Lot 1 — ARB FR/EN)
  - `flutter-build-responsive-layout` (Lot 4 — Vue Semaine portrait/paysage)
  - `flutter-fix-layout-issues` (dès qu'un overflow ou contrainte non bornée apparaît)
  - `dart-run-static-analysis` (fin de chaque lot)
  - `dart-add-unit-test` & `dart-generate-test-mocks` (tests unitaires)
  - `flutter-add-widget-test` (tests de widgets)
  - `flutter-add-integration-test` (tests E2E `integration_test`)
  - `dart-collect-coverage` (rapport LCOV)
  - `flutter_a11y_agent` (audit d'accessibilité WCAG)
- **Package Skills (`pub.dev`)** : après ajout des dépendances dans `pubspec.yaml` (Lot 0), exécuter si disponible :
  ```bash
  dart run skills get
  ```
  afin de synchroniser les skills embarquées par les packages tiers du projet.

---

## 3. Agent Rules concises (`sources/AGENTS.md`)

Les recommandations officielles insistent sur la **concision des règles persistantes** (ne pas noyer la fenêtre de contexte). Dès le **Lot 0**, un fichier `sources/AGENTS.md` doit être créé à la racine du code source avec le modèle suivant :

```markdown
# AGENTS.md — Ok-Agenda (Flutter)

## Source de vérité
- Spécifications modulaires : `docs/specs/00-INDEX.md` à `12-CI-CD-GITHUB-ACTIONS.md`.
- Décisions d'architecture : `docs/adr/README.md` (`ADR-0001` à `ADR-0009`). Ne pas contredire un ADR accepté sans créer un nouvel ADR de remplacement.
- Ne jamais modifier un contrat de schéma (`04-MODELE-DONNEES.md`), une route (`01-ARCHITECTURE-TECHNIQUE.md`) ou une `ValueKey` (`10-STRATEGIE-TESTS.md`) sans mettre à jour la spec correspondante.

## Architecture & Stack
- Feature-first Clean Architecture (`lib/features/<feature>/{domain,data,presentation}`).
- State: Riverpod (`flutter_riverpod` + `riverpod_annotation`) · DB: Drift (SQLite) · Routing: GoRouter · Models: Freezed.
- Aucun import Flutter UI dans `domain/`. Aucun accès plugin natif hors de son adaptateur `data/` ou `core/`.

## Idiomes Flutter & Dart & Licence
- Projet Open Source sous licence **EUPL-1.2** : inclure `// SPDX-License-Identifier: EUPL-1.2` en tête des nouveaux fichiers Dart (hors fichiers générés) et vérifier la compatibilité open-source de toute nouvelle dépendance `pub.dev`.
- Suivre strictement *Effective Dart* et `analysis_options.yaml` (0 warning).
- Utiliser `const` partout où possible ; privilégier la composition.
- Découper les `build()` complexes en petites classes privées `StatelessWidget`/`ConsumerWidget` (jamais de méthodes helper `_buildX()` retournant un `Widget`).
- Poser les `ValueKey` définies dans `docs/specs/10-STRATEGIE-TESTS.md` sur tous les éléments interactifs critiques.
- Toute chaîne visible par l'utilisateur passe par `AppLocalizations` (ARB FR/EN), jamais en dur.

## Boucle de vérification obligatoire (Guardrails)
Avant de déclarer une tâche terminée :
1. Régénérer le code si nécessaire : `dart run build_runner build --delete-conflicting-outputs`
2. Formater : `dart format .`
3. Analyser : `flutter analyze` (0 erreur, 0 warning)
4. Tester : `flutter test` (100 % vert)
5. Si l'app tourne sous MCP : déclencher Hot Reload et vérifier `get_runtime_errors`.
```

---

## 4. Règles de codage idiomatique Flutter & Dart

### 4.1 Analyse statique (`analysis_options.yaml`)
Utiliser `package:flutter_lints/flutter.yaml` complété par des règles strictes :
- `language: strict-casts: true`, `strict-inference: true`, `strict-raw-types: true`
- Règles obligatoires :
  - `prefer_const_constructors`
  - `prefer_const_declarations`
  - `prefer_const_literals_to_create_immutables`
  - `prefer_final_locals`
  - `always_declare_return_types`
  - `avoid_dynamic_calls`
  - `cancel_subscriptions`
  - `close_sinks`
  - `unawaited_futures`
  - `use_build_context_synchronously`
  - `use_super_parameters`
  - `require_trailing_commas`

### 4.2 Composition de widgets & Performance
- **Interdiction des méthodes helper de widgets** (`Widget _buildHeader(BuildContext context)`): toujours extraire une petite classe `class _CalendarHeader extends ConsumerWidget` pour permettre le `const`, limiter les reconstructions Riverpod (via `ref.watch(provider.select(...))`) et garder l'arbre inspectable via DevTools/MCP.
- **Listes virtuelles** : utiliser `ListView.builder` / `SliverList.builder` / `GridView.builder` pour la liste *Événements*, la grille *Mois/Année*, les listes *À faire* et *Notes*.
- **Aucune logique métier ni requête asynchrone dans `build()`** : tout passe par des `Notifier` / `AsyncNotifier` Riverpod.

### 4.3 Dart 3 idiomatique
- Modéliser les états fermés et types d'erreurs via `sealed class` + `switch` exhaustif (pattern matching Dart 3), notamment pour :
  - `CalendarItem` (`EventCalendarItem`, `TaskCalendarItem`, `NoteReminderCalendarItem`, `HolidayCalendarItem`, `ContactBirthdayCalendarItem`),
  - `AppFailure`,
  - `NoteBlock` (blocs structurés de l'éditeur de notes).

### 4.4 Accessibilité (a11y)
- Taille minimale des cibles tactiles : **48 × 48 dp** (Material / WCAG).
- Labels `Semantics` explicites sur les boutons icône seule (Recherche, Filtre, Menu `⋮`, FAB `+`, cases à cocher des tâches/checklists, indicateurs colorés d'agenda).
- Respect du `textScaler` système sans troncature ni `RenderFlex overflowed`.

---

## 5. Boucle de garde-fous (Guardrails) par lot

À la fin de chaque prompt d'implémentation, l'agent applique le pipeline suivant **sans exception** :

```mermaid
flowchart LR
    CODE["Édition code\n+ ValueKeys + Tests"] --> GEN["build_runner\n(si Freezed/Drift/Riverpod)"]
    GEN --> FMT["dart format ."]
    FMT --> ANA["flutter analyze\n(0 erreur / 0 warning)"]
    ANA --> UNIT["flutter test\n(unitaires + widgets)"]
    UNIT --> E2E["integration_test\n(lots concernés / Lot 11)"]
    E2E --> DONE["Lot validé"]

    ANA -- "Erreur/Warning" --> CODE
    UNIT -- "Échec" --> CODE
    E2E -- "Échec" --> CODE
```

- En cas d'échec à une étape, l'agent **corrige immédiatement la cause racine** (jamais d'ajout de `// ignore:` injustifié ni de suppression d'assertion de test) et relance la boucle complète.
- **Loi de Morgan (fiabilité)** : toute entrée externe (JSON Open-Meteo, RRULE provenant d'un calendrier natif tiers, date de naissance partielle d'un contact Android/iOS, bloc JSON d'une note) doit être validée défensivement avec repli gracieux afin qu'une donnée malformée ne provoque jamais de crash UI.
