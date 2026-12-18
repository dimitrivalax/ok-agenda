# Ok-Agenda — Index des Spécifications

> **Application** : Ok-Agenda (Flutter — Android & iOS)
> **Licence** : Open Source — **EUPL-1.2** (*European Union Public Licence v1.2*, identifiant SPDX : `EUPL-1.2`)
> **Référence UI/UX** : Application Calendrier Honor 600 Smart (MagicOS), enrichie d'un module Notes avec rappels intégrés au calendrier
> **Langue par défaut** : Français (`fr`), internationalisation prête (`en`)
> **Dernière mise à jour** : 2026-12-18

---

## 1. Vision produit

**Ok-Agenda** est une application mobile Flutter tout-en-un combinant **Calendrier**, **Ma journée**, **À faire (To-do list)** et **Notes riches avec rappels**, dans une interface épurée, fluide et fidèle à l'esthétique MagicOS / Honor (fond gris clair, cartes blanches très arrondies, accent orange-corail `#F2542D`, mode sombre complet).

L'application fonctionne en **offline-first** (base locale SQLite via Drift) tout en offrant une **synchronisation bidirectionnelle avec les calendriers natifs du smartphone** (Google Calendar, iCloud, Exchange via l'API calendrier système) et l'import des **anniversaires et participants** depuis les Contacts du téléphone.

---

## 2. Périmètre V1 vs V2+

### Inclus dans la V1 (MVP complet)
- **Plateformes & Identité** : Android et iOS (mode portrait principal + mode paysage détaillé pour la vue *Semaine*), **logo applicatif** (icône iOS + Adaptive/Monochrome Android) et **splash screen natif** adaptatif (clair & sombre).
- **Navigation à 4 onglets** : `Événements` | `Ma journée` | `À faire` | `Notes`.
- **Calendrier complet** :
  - 5 vues : `Année`, `Mois`, `Semaine` (avec rotation paysage), `Jour`, `Événements` (liste agenda).
  - Types d'événements Honor : `Par défaut`, `Anniversaires`, `Jours importants` (+ raccourci de création `À faire`).
  - Métadonnées enrichies : emoji/icône, priorité (`Basse`, `Moyenne`, `Haute`), image jointe, lieu, description, multi-rappels, récurrence RFC 5545 (RRULE), fuseau horaire, participants.
  - Synchronisation hybride bidirectionnelle avec les calendriers natifs + agendas 100 % locaux colorés.
  - Jours fériés nationaux/régionaux (France par défaut, extensible par pays).
  - Anniversaires et participants issus des Contacts du téléphone.
- **Ma journée** :
  - Dashboard quotidien unifié (événements + tâches du jour/en retard + notes avec rappel du jour).
  - Carte Météo réelle (géolocalisation + API gratuite Open-Meteo, fallback ville manuelle et cache hors-ligne).
  - Geste *swipe vers le haut* pour basculer / prévisualiser le lendemain.
- **À faire (To-do list)** :
  - Listes/catégories personnalisées colorées (tiroir latéral `Tout`, etc.).
  - Groupes repliables (`En retard`, `Aujourd'hui`, `Demain`, `À venir`, `Aucune date`, `Terminées`).
  - Ajout rapide en bottom sheet au-dessus du clavier + fiche complète (sous-tâches, récurrence, priorité, rappels locaux).
  - Geste *swipe vers la gauche* (reporter, changer de liste, supprimer) et annulation (`Undo`).
  - Affichage/masquage des tâches datées dans le Calendrier et *Ma journée*.
- **Notes riches structurées** :
  - Titre, texte formaté léger (gras, italique, souligné, titres, listes à puces/numérotées), checklists interactives, images jointes.
  - Dossiers, étiquettes colorées, épinglage, vue liste/grille.
  - **Rappels de notes** avec notification locale et **affichage intégré dans le Calendrier et *Ma journée*** (filtrable comme les tâches).
  - Lien optionnel vers un événement ou une date du calendrier, conversion en tâche, export texte/Markdown.
- **Transversal** :
  - Recherche unifiée plein texte sur 3 onglets (`Événements` | `À faire` | `Notes`).
  - Paramètres complets inspirés d'Honor (numéro de semaine, dates importantes en vue mensuelle, 1er jour de la semaine, week-end personnalisable, verrouillage fuseau horaire, rappels par défaut, heure de rappel journée entière, contacts, météo, thème Clair/Sombre/Système, langue FR/EN).
- **Qualité, Open Source, Dev IA & Tests** :
  - Projet **Open Source sous licence EUPL-1.2** (`LICENSE`, `README.md`, `CONTRIBUTING.md`, en-têtes `SPDX-License-Identifier: EUPL-1.2`, dépendances `pub.dev` strictement open-source compatibles EUPL-1.2).
  - Préconisations officielles Flutter AI & Dart AI (`dart mcp-server`, `AGENTS.md`, skills, garde-fous).
  - Tests unitaires, tests de widgets, tests E2E (`integration_test` + `test_driver`) et **CI/CD GitHub Actions** (`ci.yml`, `e2e.yml`, `release.yml`).

### Hors périmètre V1 (documenté pour V2+)
- Calendriers alternatifs (lunaire, hébraïque, hégirien, etc.).
- Gestion des contacts VIP et gestion des horaires de travail.
- Synchronisation cloud multi-appareils propre à Ok-Agenda (Firebase / Supabase) pour les tâches et notes.
- Enregistrement audio, dessin au doigt et verrouillage biométrique des notes.
- Widgets d'écran d'accueil Android / iOS et support Desktop / Web.

---

## 3. Cartographie des spécifications

| # | Document | Contenu principal |
| :--- | :--- | :--- |
| 00 | [00-INDEX.md](./00-INDEX.md) | Vision produit, périmètre V1/V2+, conventions et cartographie |
| 01 | [01-ARCHITECTURE-TECHNIQUE.md](./01-ARCHITECTURE-TECHNIQUE.md) | Clean Architecture feature-first, packages, GoRouter, Sync hybride, Notifications, Android/iOS |
| 02 | [02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md](./02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md) | Outillage officiel Flutter/Dart AI (MCP, Skills, `AGENTS.md`), idiomes *Effective Dart*, garde-fous |
| 03 | [03-DESIGN-SYSTEM.md](./03-DESIGN-SYSTEM.md) | Tokens MagicOS/Honor (clair & sombre), typographie, composants partagés, i18n (`l10n`) |
| 04 | [04-MODELE-DONNEES.md](./04-MODELE-DONNEES.md) | Schéma SQLite/Drift complet, entités de domaine, `CalendarItem` unifié, RRULE, fuseaux |
| 05 | [05-SPEC-CALENDRIER.md](./05-SPEC-CALENDRIER.md) | 5 vues calendrier, mode paysage Semaine, filtres, formulaire événement, jours fériés, contacts |
| 06 | [06-SPEC-MA-JOURNEE.md](./06-SPEC-MA-JOURNEE.md) | Dashboard quotidien, carte météo Open-Meteo, liste unifiée, swipe lendemain |
| 07 | [07-SPEC-A-FAIRE.md](./07-SPEC-A-FAIRE.md) | Listes personnalisées, groupes repliables, ajout rapide, sous-tâches, récurrence, swipe gauche |
| 08 | [08-SPEC-NOTES.md](./08-SPEC-NOTES.md) | Éditeur riche structuré, checklists, images, dossiers/tags, rappels affichés dans le calendrier |
| 09 | [09-SPEC-TRANSVERSAL.md](./09-SPEC-TRANSVERSAL.md) | Recherche unifiée (3 onglets), Paramètres complets, matrice des permissions & offline |
| 10 | [10-STRATEGIE-TESTS.md](./10-STRATEGIE-TESTS.md) | Tests unitaires, tests de widgets, E2E `integration_test`, `ValueKey` contractuelles, couverture |
| 11 | [11-FEUILLE-DE-ROUTE-PROMPTS.md](./11-FEUILLE-DE-ROUTE-PROMPTS.md) | 12 lots d'implémentation séquentiels et prompts prêts à copier-coller |
| 12 | [12-CI-CD-GITHUB-ACTIONS.md](./12-CI-CD-GITHUB-ACTIONS.md) | Workflows GitHub Actions (`ci.yml`, `e2e.yml`, `release.yml`), Dependabot & règles PR |
| ADR | [../adr/README.md](../adr/README.md) | Architecture Decision Records (ADR-0001 à ADR-0009 au format MADR) |

---

## 4. Règles d'utilisation pour les prompts d'implémentation

1. **Toujours partir de la feuille de route** ([11-FEUILLE-DE-ROUTE-PROMPTS.md](./11-FEUILLE-DE-ROUTE-PROMPTS.md)) et exécuter les lots dans l'ordre (`Lot 0` → `Lot 11`).
2. **Ne jamais dévier des contrats** définis dans :
   - [01-ARCHITECTURE-TECHNIQUE.md](./01-ARCHITECTURE-TECHNIQUE.md) (arborescence, packages, routes GoRouter),
   - [02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md](./02-PRECONISATIONS-DEV-IA-FLUTTER-DART.md) (MCP, lints, idiomes, guardrails),
   - [04-MODELE-DONNEES.md](./04-MODELE-DONNEES.md) (noms exacts de tables, colonnes et entités),
   - [10-STRATEGIE-TESTS.md](./10-STRATEGIE-TESTS.md) (`ValueKey` contractuelles et tests obligatoires).
3. **Un lot n'est considéré terminé** que lorsque :
   - `dart format --output=none --set-exit-if-changed .` passe sans diff,
   - `flutter analyze` retourne **0 erreur et 0 warning**,
   - `flutter test` (unitaires + widgets) passe à 100 %,
   - les critères d'acceptation du lot (et les tests E2E concernés) sont validés.

---

## 5. Glossaire

| Terme | Définition dans Ok-Agenda |
| :--- | :--- |
| **Agenda / Compte** | Conteneur coloré d'événements : soit un agenda natif synchronisé (Google, iCloud, Exchange), soit un agenda 100 % local créé dans Ok-Agenda. |
| **Événement** | Entrée planifiée dans le calendrier (`defaultEvent`, `birthday`, `importantDay`). Peut être natif ou local, ponctuel ou récurrent (RRULE). |
| **Extension d'événement** | Métadonnées locales enrichies (priorité, emoji, image jointe, type Honor) rattachées à un événement natif via son couple `(nativeCalendarId, nativeEventId)`. |
| **Tâche (À faire)** | Élément actionnable appartenant à une liste, avec état coché/non coché, échéance optionnelle, sous-tâches, récurrence et rappel. Affichable dans le calendrier si datée. |
| **Note** | Document riche structuré (texte formaté, checklists, images) classé par dossier et étiquettes. Peut porter un **rappel** qui l'affiche dans le Calendrier et *Ma journée*. |
| **CalendarItem** | Projection de domaine unifiée agrégeant sur une plage de dates : Événements + Anniversaires Contacts + Jours fériés + Tâches datées + Notes avec rappel. |
