# Contribuer à Ok-Agenda

Merci pour votre intérêt pour **Ok-Agenda** ! Ce projet est distribué sous licence open-source **EUPL-1.2** (*European Union Public Licence v1.2*). En soumettant une contribution, vous acceptez qu'elle soit distribuée sous cette même licence.

## Avant de coder

1. Consultez les spécifications dans [docs/specs/00-INDEX.md](./docs/specs/00-INDEX.md) et les décisions d'architecture dans [docs/adr/README.md](./docs/adr/README.md).
2. Ne remettez pas en cause un ADR accepté sans proposer un nouvel ADR au format MADR ([docs/adr/0000-template.md](./docs/adr/0000-template.md)).
3. Respectez les conventions de [AGENTS.md](./AGENTS.md) et [docs/specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md](./docs/specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md).

## Conformité Open Source (EUPL-1.2)

- Tout nouveau fichier source `.dart` (hors fichiers générés `*.g.dart` / `*.freezed.dart`) **doit** débuter par :
  ```dart
  // SPDX-License-Identifier: EUPL-1.2
  ```
- Toute nouvelle dépendance `pub.dev` doit utiliser une licence open-source compatible avec l'EUPL-1.2 (MIT, BSD-2/3-Clause, Apache-2.0, MPL-2.0, LGPL, EUPL).

## Vérifications locales obligatoires avant Pull Request

```bash
dart run build_runner build --delete-conflicting-outputs
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test --coverage
```

Pour les changements touchant les parcours critiques, exécutez également :

```bash
flutter test integration_test
```

## Soumettre une Pull Request

- Créez une branche dédiée depuis `main` (ex. `feat/calendar-week-view`, `fix/rrule-leap-year`).
- Remplissez la checklist de `.github/PULL_REQUEST_TEMPLATE.md`.
- Assurez-vous que tous les workflows GitHub Actions (`ci.yml`) sont verts avant de demander une revue.
