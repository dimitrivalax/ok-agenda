# ADR-0008 — Préconisations Dev IA Flutter/Dart & Pyramide de tests (Unitaires, Widgets, E2E)

- **Statut** : Accepté
- **Date** : 2026-12-18
- **Décideurs** : Propriétaire du projet Ok-Agenda
- **Specs associées** : [02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md](../specs/02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md) · [10-STRATEGIE-TESTS.md](../specs/10-STRATEGIE-TESTS.md) · [11-FEUILLE-DE-ROUTE-PROMPTS.md](../specs/11-FEUILLE-DE-ROUTE-PROMPTS.md)

---

## Contexte et problématique

Le développement d'Ok-Agenda sera majoritairement assisté par des agents IA à partir des spécifications modulaires. Sans garde-fous techniques et contractuels stricts, les agents IA risquent d'introduire des API obsolètes, des régressions silencieuses entre lots, des widgets non idiomatiques ou des tests fragiles dépendants du réseau/OS.

## Options envisagées

1. **Outillage officiel Flutter/Dart AI (`dart mcp-server`, Developer Knowledge MCP, `package:skills`, `AGENTS.md` concis) + pyramide complète Unitaires + Widgets + E2E (`integration_test` / `main_test.dart` + `ValueKey` contractuelles)**
2. **Génération sans MCP ni tests E2E** (vérification manuelle uniquement — risque élevé de régression sur 12 lots)
3. **Framework E2E tiers lourd (ex. Appium / Maestro externe)** — complexité d'installation supplémentaire alors que Flutter fournit `integration_test` + `flutter_driver` directement intégré au Dart/Flutter MCP Server.

## Décision retenue

**Option retenue : Écosystème officiel Flutter/Dart AI + pyramide complète Unitaires / Widgets / E2E (`integration_test`).**

- `AGENTS.md` concis à la racine du dépôt + `analysis_options.yaml` strict (`strict-casts`, `strict-inference`, `strict-raw-types`, `prefer_const_constructors`, pas de méthodes `_buildX` retournant un `Widget`).
- Usage du **Dart and Flutter MCP Server** (`dart mcp-server`) et des skills officielles (`flutter/agent-plugins`, `dart-lang/skills`, `dart run skills get`).
- Boucle de garde-fous obligatoire en fin de chaque lot : `build_runner` → `dart format` → `flutter analyze` (0 warning) → `flutter test`.
- Suite E2E officielle dans `integration_test/` avec `lib/main_test.dart` (`enableFlutterDriverExtension()`), gateways fakes déterministes (`FakeNativeCalendarGateway`, `FakeWeatherGateway`, `FixedClock`…) et **catalogue contractuel de `ValueKey`** couvrant les 12 scénarios `E2E-01` à `E2E-12`.

## Conséquences

### Positives
- Fiabilité élevée entre les 12 lots d'implémentation : toute régression fonctionnelle ou visuelle est détectée immédiatement.
- Tests E2E 100 % déterministes en local comme en CI, sans dépendance réseau ni popups système.
- Exploration interactive et débogage runtime directement exploitables par le serveur Dart/Flutter MCP.

### Négatives / Risques & Mitigations
- **Coût** : discipline supplémentaire à maintenir sur les `ValueKey` et la mise à jour des fakes lors de l'ajout de nouvelles features.
  - **Mitigation** : catalogue centralisé dans `10-STRATEGIE-TESTS.md` et rappel explicite dans chaque prompt de `11-FEUILLE-DE-ROUTE-PROMPTS.md`.
