# Ok-Agenda

Application mobile **Flutter** (Android & iOS) **Open Source sous licence EUPL-1.2**, combinant **Calendrier**, **Ma journée**, **À faire (To-do list)** et **Notes riches avec rappels intégrés au calendrier**, inspirée de l'esthétique épurée MagicOS / Honor.

## Fonctionnalités clés (V1)

- **Calendrier** : 5 vues (`Année`, `Mois`, `Semaine` + mode paysage détaillé, `Jour`, `Événements`), synchronisation hybride bidirectionnelle avec les calendriers natifs (Google Calendar / iCloud / Exchange) + agendas locaux, récurrences RFC 5545 (RRULE), jours fériés FR hors-ligne, anniversaires & participants Contacts.
- **Ma journée** : dashboard quotidien unifié, météo Open-Meteo (sans clé API, cache 30 min), geste *swipe vers le haut* pour le lendemain.
- **À faire** : listes personnalisées, groupes repliables, ajout rapide en bottom sheet, sous-tâches, récurrence, swipe gauche, affichage optionnel dans le calendrier.
- **Notes** : éditeur riche structuré (`NoteBlock`), checklists interactives, images jointes, dossiers & étiquettes colorées, **rappels locaux affichés dans le Calendrier et Ma journée**.
- **Design & Accessibilité** : thème MagicOS clair & sombre adaptatif, i18n FR (défaut) / EN.

## Architecture & Documentation

- Spécifications modulaires : [docs/specs/00-INDEX.md](./docs/specs/00-INDEX.md)
- Architecture Decision Records (ADR) : [docs/adr/README.md](./docs/adr/README.md)
- Règles de développement assisté par IA : [AGENTS.md](./AGENTS.md)
- Guide de contribution : [CONTRIBUTING.md](./CONTRIBUTING.md)
- Tester sur un appareil Android : [docs/TESTING-ANDROID.md](./docs/TESTING-ANDROID.md)

## Démarrage rapide

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## Vérifications qualité & tests

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test --coverage
flutter test integration_test
```

## Licence & Attributions

- **Code source** : distribué sous licence **EUPL-1.2** (*European Union Public Licence v1.2*) — voir [LICENSE](./LICENSE).
- **Données météo** : fournies par [Open-Meteo](https://open-meteo.com/) sous licence **CC BY 4.0**.
