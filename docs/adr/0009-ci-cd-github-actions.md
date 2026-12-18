# ADR-0009 — Pipeline CI/CD GitHub Actions (Qualité, Builds Android/iOS, E2E & Releases)

- **Statut** : Accepté
- **Date** : 2026-12-18
- **Décideurs** : Propriétaire du projet Ok-Agenda
- **Specs associées** : [10-STRATEGIE-TESTS.md](../specs/10-STRATEGIE-TESTS.md) · [12-CI-CD-GITHUB-ACTIONS.md](../specs/12-CI-CD-GITHUB-ACTIONS.md)

---

## Contexte et problématique

Ok-Agenda est un projet open-source multi-plateforme (Android & iOS) sous licence EUPL-1.2, développé de manière incrémentale en 12 lots. Sans intégration continue automatisée sur GitHub, les régressions de compilation iOS/Android, les oublis de `build_runner`, les écarts de couverture ou de conformité SPDX pourraient passer inaperçus entre deux lots ou contributions externes.

## Options envisagées

1. **GitHub Actions natif en 3 workflows séparés (`ci.yml`, `e2e.yml`, `release.yml`) + Dependabot**
2. **Service CI tiers spécialisé Flutter (Codemagic / Bitrise)** — puissant mais ajoute un compte externe à maintenir et des limites gratuites plus contraignantes pour un projet open-source hébergé sur GitHub.
3. **Un seul workflow monolithique exécutant les tests E2E à chaque push** — boucle de feedback trop lente (> 15 min) sur chaque commit de PR.

## Décision retenue

**Option retenue : GitHub Actions natif en 3 workflows (`ci.yml`, `e2e.yml`, `release.yml`) + `.github/dependabot.yml`.**

- `ci.yml` (< 5 min) tourne sur chaque push/PR : vérification `build_runner`, `dart format`, `flutter analyze --fatal-infos`, conformité en-têtes `SPDX-License-Identifier: EUPL-1.2`, `flutter test --coverage`, build debug Android (`ubuntu-latest`) et build debug iOS sans signature (`macos-latest`).
- `e2e.yml` exécute la suite `integration_test/` sur émulateur Android et simulateur iOS sur PR vers `main`, sur `main` et en cron nocturne.
- `release.yml` automatise les builds release Android/iOS et la publication GitHub Release avec checksums SHA-256 sur les tags `v*.*.*`.

## Conséquences

### Positives
- Zéro service externe supplémentaire ; intégration native avec les PR, statuts de branche et GitHub Releases (gratuit pour les dépôts publics open-source).
- Feedback rapide sur les PR tout en sécurisant les parcours E2E complets sur Android et iOS.
- Vérification automatique et non contournable de la conformité SPDX EUPL-1.2 et des fichiers générés.

### Négatives / Risques & Mitigations
- **Coût en temps** : les runners `macos-latest` et les émulateurs E2E sont plus lents.
  - **Mitigation** : séparation de `e2e.yml`, activation de `concurrency.cancel-in-progress`, mise en cache agressive de Flutter, `pub`, Gradle et CocoaPods.
