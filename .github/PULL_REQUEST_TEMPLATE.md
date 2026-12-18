## Description

Décrivez brièvement les changements apportés et le lot/spécification concerné.

- **Spec / Lot** : `docs/specs/...`
- **Issue liée** : #

## Checklist obligatoire

- [ ] Conforme aux spécifications (`docs/specs/`) et aux ADR acceptés (`docs/adr/`)
- [ ] En-tête `// SPDX-License-Identifier: EUPL-1.2` présent sur tous les nouveaux fichiers `.dart`
- [ ] Toute nouvelle dépendance `pub.dev` vérifiée compatible **EUPL-1.2**
- [ ] `dart format --output=none --set-exit-if-changed .` passe sans erreur
- [ ] `flutter analyze --fatal-infos --fatal-warnings` retourne 0 erreur / 0 warning
- [ ] `flutter test` passe à 100 % avec nouveaux tests unitaires / widgets
- [ ] `ValueKey` contractuelles (`docs/specs/10-STRATEGIE-TESTS.md`) posées si applicable
