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
- Sous Flutter 3.50+, importer `package:material_ui/material_ui.dart` au lieu de l'ancien `package:flutter/material.dart` déprécié.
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
