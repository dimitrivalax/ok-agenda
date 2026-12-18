# Architecture Decision Records (ADR) — Ok-Agenda

Ce dossier recense les **Architecture Decision Records (ADR)** du projet open-source **Ok-Agenda** (licence **EUPL-1.2**), au format **MADR** (*Markdown Architectural Decision Records*).

Chaque ADR documente une décision structurante (contexte, options envisagées, choix retenu et conséquences) afin que les contributeurs humains comme les agents IA comprennent le **pourquoi** des choix d'architecture et évitent de les remettre en cause involontairement.

---

## Index des ADR

| ID | Titre | Statut | Date |
| :--- | :--- | :--- | :--- |
| [0001](./0001-licence-open-source-eupl-1-2.md) | Choix de la licence Open Source EUPL-1.2 et gouvernance des dépendances | Accepté | 2026-12-18 |
| [0002](./0002-architecture-flutter-feature-first-riverpod-gorouter.md) | Architecture Flutter Feature-first Clean Architecture, Riverpod & GoRouter | Accepté | 2026-12-18 |
| [0003](./0003-stockage-hybride-drift-et-sync-calendrier-natif.md) | Persistance hybride Drift (SQLite) & synchronisation calendriers natifs | Accepté | 2026-12-18 |
| [0004](./0004-navigation-4-onglets-et-notes-integrees-calendrier.md) | Navigation à 4 onglets et projection unifiée `CalendarItem` (incl. Notes à rappel) | Accepté | 2026-12-18 |
| [0005](./0005-format-notes-riches-blocs-json-structures.md) | Modélisation des notes riches par blocs JSON structurés (`NoteBlock`) | Accepté | 2026-12-18 |
| [0006](./0006-moteur-recurrence-rrule-et-expansion-bornee.md) | Récurrences RFC 5545 (RRULE) par expansion dynamique bornée | Accepté | 2026-12-18 |
| [0007](./0007-meteo-open-meteo-et-jours-feries-hors-ligne.md) | Météo via Open-Meteo (sans clé API) et jours fériés calculés hors-ligne | Accepté | 2026-12-18 |
| [0008](./0008-workflow-dev-ia-flutter-dart-et-pyramide-tests.md) | Préconisations Dev IA Flutter/Dart (MCP, Skills) & pyramide de tests (Unitaires/E2E) | Accepté | 2026-12-18 |
| [0009](./0009-ci-cd-github-actions.md) | Pipeline CI/CD GitHub Actions (Qualité, Builds Android/iOS, E2E & Releases) | Accepté | 2026-12-18 |

---

## Comment ajouter un nouvel ADR

1. Copier [0000-template.md](./0000-template.md) vers `NNNN-titre-court-en-kebab-case.md`.
2. Renseigner le statut (`Proposé`, `Accepté`, `Déprécié`, `Remplacé par ADR-XXXX`).
3. Ne jamais réécrire l'historique d'un ADR accepté pour changer une décision : créer un nouvel ADR qui remplace l'ancien et mettre à jour son statut.
4. Ajouter la nouvelle entrée dans le tableau ci-dessus.
