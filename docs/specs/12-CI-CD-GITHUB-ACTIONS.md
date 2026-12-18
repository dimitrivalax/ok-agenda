# 12 — Spécification CI/CD GitHub Actions

> **Références liées** : [01-ARCHITECTURE-TECHNIQUE.md](./01-ARCHITECTURE-TECHNIQUE.md) · [02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md](./02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md) · [10-STRATEGIE-TESTS.md](./10-STRATEGIE-TESTS.md) · [ADR-0009](../adr/0009-ci-cd-github-actions.md)

---

## 1. Objectifs de la CI/CD

Mettre en place une chaîne **GitHub Actions** automatisée, rapide et adaptée à un projet **Flutter Android & iOS Open Source (EUPL-1.2)** permettant de :
1. Bloquer toute régression de formatage, d'analyse statique, de génération de code (`build_runner`), de tests unitaires/widgets ou de couverture sur chaque PR.
2. Vérifier la conformité open-source (**en-têtes `SPDX-License-Identifier: EUPL-1.2`**).
3. Garantir que les builds **Android** et **iOS** compilent en continu.
4. Exécuter automatiquement les **12 tests E2E (`integration_test/`)** sur émulateur Android et simulateur iOS.
5. Automatiser les **GitHub Releases** lors de la publication d'un tag `v*.*.*`.

---

## 2. Arborescence `.github/`

```text
.github/
├── workflows/
│   ├── ci.yml                  # Qualité, tests unitaires/widgets, couverture, checks build Android & iOS
│   ├── e2e.yml                 # Suite E2E (E2E-01 à E2E-12) sur émulateur Android & simulateur iOS
│   └── release.yml             # Build release & publication GitHub Release sur tag v*.*.*
├── dependabot.yml              # Mises à jour automatiques `pub` et `github-actions`
├── PULL_REQUEST_TEMPLATE.md    # Checklist PR (specs, ADR, tests, EUPL-1.2)
└── ISSUE_TEMPLATE/
    ├── bug_report.yml
    └── feature_request.yml
```

> **Note de chemin** : si le dépôt Git est initialisé à la racine de `sources/`, `.github/` se situe dans `sources/.github/` (et `working-directory` par défaut `.`). Si le dépôt Git est à la racine parente (`Ok-Agenda/`), définir `defaults.run.working-directory: sources` dans chaque workflow.

---

## 3. Workflow 1 — CI Principale (`.github/workflows/ci.yml`)

### Déclencheurs
- `push` sur `main` et `develop`
- `pull_request` vers `main` et `develop`
- `concurrency` activé (`cancel-in-progress: true` sur les PR) pour économiser les minutes CI.

### Jobs obligatoires

#### Job 1 : `analyze_and_test` (`ubuntu-latest`)
1. `actions/checkout@v4`
2. `subosito/flutter-action@v2` (`channel: stable`, `cache: true`, version Flutter épinglée via variable `FLUTTER_VERSION` ou `.fvmrc` / `pubspec.yaml`).
3. `flutter pub get`
4. **Vérification génération de code** :
   - `dart run build_runner build --delete-conflicting-outputs`
   - `git diff --exit-code` (échoue si des fichiers `*.g.dart` ou `*.freezed.dart` générés n'ont pas été commités à jour).
5. **Formatage** : `dart format --output=none --set-exit-if-changed .`
6. **Analyse statique** : `flutter analyze --fatal-infos --fatal-warnings`
7. **Conformité EUPL-1.2 (SPDX)** :
   - Vérifie que chaque fichier `.dart` sous `lib/` (hors `*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) contient `// SPDX-License-Identifier: EUPL-1.2` dans ses 5 premières lignes.
8. **Tests unitaires & widgets + Couverture** :
   - `flutter test --coverage --reporter expanded`
   - Filtrage des fichiers générés (`*.g.dart`, `*.freezed.dart`, `l10n/app_localizations*.dart`) dans `coverage/lcov.info` via `lcov --remove`.
   - Vérification automatique des seuils définis dans [10-STRATEGIE-TESTS.md](./10-STRATEGIE-TESTS.md) (≥ 75 % global dès que les lots fonctionnels sont en place ; configurable via seuil progressif).
   - Upload de l'artefact `coverage/lcov.info` (`actions/upload-artifact@v4`).

#### Job 2 : `build_android_check` (`ubuntu-latest`, `needs: analyze_and_test`)
- `actions/setup-java@v4` (Java 17, distribution `temurin`, cache Gradle).
- `subosito/flutter-action@v2` (`cache: true`).
- `flutter build apk --debug` — valide la configuration Gradle, `AndroidManifest.xml`, icônes et splash screen Android.

#### Job 3 : `build_ios_check` (`macos-latest`, `needs: analyze_and_test`)
- `subosito/flutter-action@v2` (`cache: true`).
- Cache CocoaPods (`ios/Pods`).
- `flutter build ios --debug --no-codesign` — valide la configuration Xcode, `Info.plist`, CocoaPods, icônes et `LaunchScreen.storyboard`.

---

## 4. Workflow 2 — Tests E2E (`.github/workflows/e2e.yml`)

Les tests E2E étant plus longs (~5 à 12 min), ils sont isolés dans un workflow dédié afin de garder `ci.yml` rapide (< 5 min).

### Déclencheurs
- `pull_request` vers `main` (ou label `run-e2e` sur les autres PR)
- `push` sur `main`
- `schedule` nocturne (`0 3 * * *` UTC)
- `workflow_dispatch` (déclenchement manuel)

### Jobs

#### Job 1 : `e2e_android` (`ubuntu-latest` avec KVM ou `macos-latest`)
- Utilise `reactivecircus/android-emulator-runner@v2` (`api-level: 34`, `arch: x86_64`, `profile: pixel_7`, animations désactivées `--no-window -gpu swiftshader_indirect`).
- Exécute :
  ```bash
  flutter test integration_test/app_test.dart
  ```
- En cas d'échec (`if: failure()`), sauvegarde les logs et éventuelles captures d'écran en artefact CI.

#### Job 2 : `e2e_ios` (`macos-latest`)
- Démarre un simulateur iOS disponible (`xcrun simctl boot` sur un iPhone récent).
- Exécute :
  ```bash
  flutter test integration_test/app_test.dart -d "$SIMULATOR_ID"
  ```
- En cas d'échec (`if: failure()`), upload des logs simulateur.

---

## 5. Workflow 3 — Release Open Source (`.github/workflows/release.yml`)

### Déclencheurs
- Push d'un tag sémantique `v*.*.*` (ex. `v1.0.0`).

### Étapes
1. Ré-exécute `analyze_and_test` (garde-fou obligatoire avant toute release).
2. **Build Android Release** (`ubuntu-latest`) :
   - Si les secrets de signature Android (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) sont configurés, signe l'APK/AAB ; sinon génère un build unsigned pour pré-release / test.
   - Produit `flutter build apk --release --split-per-abi` + `flutter build appbundle --release` + `sha256sum`.
3. **Build iOS Archive** (`macos-latest`) :
   - `flutter build ios --release --no-codesign` (ou `flutter build ipa` si certificats App Store Connect présents dans les GitHub Secrets).
4. **Publication GitHub Release** (`softprops/action-gh-release@v2`) :
   - Génère automatiquement les notes de version depuis les commits/PR, attache les APKs, checksums SHA-256 et rappelle la licence **EUPL-1.2**.

---

## 6. Hygiène Open Source & Protection de branche

### Dependabot (`.github/dependabot.yml`)
- `package-ecosystem: "pub"` (fréquence hebdomadaire, limite 5 PR ouvertes)
- `package-ecosystem: "github-actions"` (fréquence hebdomadaire, limite 5 PR ouvertes)

### Protection de branche recommandée sur `main`
- Require a pull request before merging.
- Require status checks to pass before merging :
  - `analyze_and_test`
  - `build_android_check`
  - `build_ios_check`
  - `e2e_android` (recommandé avant release / merge sur `main`).
- Require linear history ou squash merge propre.

### Modèle de PR (`.github/PULL_REQUEST_TEMPLATE.md`)
Checklist obligatoire sur chaque PR :
- [ ] Spécification / Lot référencé (`docs/specs/...`)
- [ ] Aucun ADR accepté contredit (ou nouvel ADR ajouté dans `docs/adr/`)
- [ ] En-tête `// SPDX-License-Identifier: EUPL-1.2` présent sur les nouveaux fichiers Dart & dépendances compatibles EUPL-1.2
- [ ] `dart format`, `flutter analyze` (0 warning) et `flutter test` passent en local
- [ ] `ValueKey` contractuelles et tests unitaires/widgets/E2E ajoutés ou mis à jour
