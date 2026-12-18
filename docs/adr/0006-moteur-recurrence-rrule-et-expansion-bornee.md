# ADR-0006 — Récurrences RFC 5545 (RRULE) par expansion dynamique bornée

- **Statut** : Accepté
- **Date** : 2026-12-18
- **Décideurs** : Propriétaire du projet Ok-Agenda
- **Specs associées** : [04-MODELE-DONNEES.md](../specs/04-MODELE-DONNEES.md) · [05-SPEC-CALENDRIER.md](../specs/05-SPEC-CALENDRIER.md)

---

## Contexte et problématique

Les événements (anniversaires annuels, réunions hebdomadaires, rappels mensuels) et certaines tâches/notes peuvent se répéter indéfiniment, tout en devant être interopérables avec les calendriers natifs (Google Calendar / iCloud / Exchange) qui suivent le standard iCalendar **RFC 5545**.

## Options envisagées

1. **Stockage d'une règle `rrule` RFC 5545 + `exdates_json` + expansion dynamique bornée sur la fenêtre visible (`RruleEngine.expand`)**
2. **Matérialisation en base de toutes les occurrences futures (ex. sur 5 ans)** — gonfle inutilement la base SQLite, complique les éditions de série et impose un horizon arbitraire.
3. **Format JSON propriétaire de récurrence** — impose une traduction bidirectionnelle supplémentaire avec Android/iOS.

## Décision retenue

**Option retenue : Stockage `rrule` RFC 5545 + `exdates_json` + expansion dynamique bornée.**

- Un événement récurrent occupe une seule ligne dans `events`, avec sa chaîne `rrule` (`FREQ`, `INTERVAL`, `BYDAY`, `BYMONTHDAY`, `COUNT`, `UNTIL`) et la liste des dates exclues (`exdates_json`).
- `RruleEngine.expand(event, rangeStart, rangeEnd)` projette les occurrences uniquement pour la période affichée (mois, semaine, jour, ou fenêtre glissante de la vue *Événements*).
- L'édition d'une série supporte les 3 modes standards : *Cette occurrence uniquement* (`exdate` + événement détaché), *Cet événement et les suivants* (`UNTIL` la veille + nouvelle série), *Tous les événements*.
- Pour les tâches récurrentes, le cochage d'une occurrence génère uniquement l'occurrence suivante (modèle standard GTD/To-do).

## Conséquences

### Positives
- Interopérabilité directe avec Google Calendar / iCloud / Android CalendarContract / iOS EventKit.
- Base SQLite compacte et navigation fluide à des années de distance (ex. *« Évènements après le 17 décembre 2028 »*).
- Moteur pur Dart facilement testable unitairement (années bissextiles, 31 du mois, changements d'heure DST).

### Négatives / Risques & Mitigations
- **Risque** : règles RRULE exotiques venant d'un agenda natif tiers (ex. `BYSETPOS` complexe).
  - **Mitigation** : parsing défensif dans `RruleEngine` (repli sûr sans crash sur l'occurrence courante ou les occurrences déjà étendues par l'OS).
