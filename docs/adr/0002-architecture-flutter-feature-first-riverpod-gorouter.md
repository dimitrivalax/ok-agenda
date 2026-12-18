# ADR-0002 — Architecture Flutter Feature-first Clean Architecture, Riverpod & GoRouter

- **Statut** : Accepté
- **Date** : 2026-12-18
- **Décideurs** : Propriétaire du projet Ok-Agenda
- **Specs associées** : [01-ARCHITECTURE-TECHNIQUE.md](../specs/01-ARCHITECTURE-TECHNIQUE.md) · [02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md](../specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md)

---

## Contexte et problématique

Ok-Agenda regroupe 4 domaines riches et interconnectés (`Calendrier`, `Ma journée`, `À faire`, `Notes`), plus la recherche unifiée et les paramètres, et sera implémenté de façon incrémentale par prompts/lots successifs. Il faut une architecture prévisible, modulaire, facilement testable et évitant les divergences entre lots.

## Options envisagées

1. **Feature-first Clean Architecture (`domain` / `data` / `presentation`) + Riverpod + GoRouter (`StatefulShellRoute.indexedStack`)**
2. **Layer-first + BLoC/Cubit + Navigator 2.0**
3. **Architecture légère Provider + Navigator 1.0**

## Décision retenue

**Option retenue : Feature-first Clean Architecture + Riverpod (`flutter_riverpod` / `riverpod_annotation`) + GoRouter (`StatefulShellRoute.indexedStack`) + Freezed.**

- Chaque feature (`calendar`, `my_day`, `tasks`, `notes`, `search`, `settings`) est autonome et facile à cibler dans un prompt d'implémentation.
- Riverpod combine gestion d'état réactive (`StreamProvider` / `AsyncNotifier`) et injection de dépendances typée, rendant les overrides de *fakes* trivials en tests unitaires, widgets et E2E.
- `StatefulShellRoute.indexedStack` de GoRouter préserve nativement l'état de scroll et la vue active de chacun des 4 onglets tout en permettant l'ouverture directe d'une fiche depuis une notification locale.

## Conséquences

### Positives
- Découplage fort entre UI, logique métier et plugins natifs (`device_calendar`, `flutter_contacts`, `geolocator`).
- Excellente ergonomie pour les tests unitaires (`ProviderContainer`) et E2E (`ProviderScope.overrides`).
- Génération de code standardisée limitant le boilerplate sujet aux erreurs.

### Négatives / Risques & Mitigations
- **Coût** : étape `build_runner` nécessaire lors des modifications de modèles Freezed, tables Drift ou providers générés.
  - **Mitigation** : commande `dart run build_runner build --delete-conflicting-outputs` intégrée dans la boucle de garde-fous de `AGENTS.md`.
