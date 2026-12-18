# ADR-0001 — Choix de la licence Open Source EUPL-1.2 et gouvernance des dépendances

- **Statut** : Accepté
- **Date** : 2026-12-18
- **Décideurs** : Propriétaire du projet Ok-Agenda
- **Specs associées** : [00-INDEX.md](../specs/00-INDEX.md) · [01-ARCHITECTURE-TECHNIQUE.md](../specs/01-ARCHITECTURE-TECHNIQUE.md) · [09-SPEC-TRANSVERSAL.md](../specs/09-SPEC-TRANSVERSAL.md)

---

## Contexte et problématique

Ok-Agenda a vocation à être distribué en **open source** tout en garantissant que les améliorations apportées au code source restent ouvertes à la communauté, dans un cadre juridique européen clair (droit d'auteur européen, compatibilité explicite avec d'autres licences copyleft et permissives).

## Options envisagées

1. **EUPL-1.2** (*European Union Public Licence v1.2*) — Licence copyleft européenne officielle, multilingue (valeur juridique en français et dans toutes les langues de l'UE), avec clause de compatibilité explicite (GPLv2/v3, AGPL, LGPL, MPL-2.0, etc.) et couverture SaaS/distribution réseau.
2. **MIT / Apache-2.0** — Licences permissives sans réciprocité (un fork propriétaire fermé est autorisé).
3. **GPLv3 / AGPLv3** — Copyleft fort mais juridiquement conçu autour du droit américain, sans équivalence officielle multilingue UE et plus contraignant pour l'interopérabilité de licences.

## Décision retenue

**Option retenue : EUPL-1.2** (`SPDX-License-Identifier: EUPL-1.2`).

- Le texte intégral officiel de la licence EUPL-1.2 est placé dans `sources/LICENSE`.
- Tous les fichiers source Dart (hors fichiers générés) portent l'en-tête `// SPDX-License-Identifier: EUPL-1.2`.
- Toute dépendance `pub.dev` ajoutée doit être sous licence open-source compatible (MIT, BSD-2/3-Clause, Apache-2.0, MPL-2.0, LGPL, EUPL).
- L'application expose la licence EUPL-1.2, le lien vers le dépôt source, l'attribution Open-Meteo (CC BY 4.0) et `showLicensePage` dans *Paramètres > À propos*.

## Conséquences

### Positives
- Sécurité juridique optimale en Europe (texte officiel en français).
- Préservation du caractère open source des dérivés tout en restant compatible avec l'écosystème Flutter/Dart (`BSD-3-Clause`, `MIT`, `Apache-2.0`).

### Négatives / Risques & Mitigations
- **Risque** : ajout accidentel d'un package `pub.dev` propriétaire ou incompatible par un contributeur ou agent IA.
  - **Mitigation** : règle explicite inscrite dans `AGENTS.md` et vérification systématique de la licence dans `pubspec.yaml` / `pub.dev` lors de chaque ajout de dépendance.
