# ADR-0004 — Navigation à 4 onglets et projection unifiée `CalendarItem`

- **Statut** : Accepté
- **Date** : 2026-12-18
- **Décideurs** : Propriétaire du projet Ok-Agenda
- **Specs associées** : [03-DESIGN-SYSTEM.md](../specs/03-DESIGN-SYSTEM.md) · [04-MODELE-DONNEES.md](../specs/04-MODELE-DONNEES.md) · [05-SPEC-CALENDRIER.md](../specs/05-SPEC-CALENDRIER.md) · [08-SPEC-NOTES.md](../specs/08-SPEC-NOTES.md)

---

## Contexte et problématique

L'application Calendrier Honor 600 Smart dispose de 3 onglets (`Événements`, `Ma journée`, `À faire`). Ok-Agenda ajoute un module **Notes riches** de premier plan, avec l'exigence forte qu'une note portant un **rappel** puisse s'afficher directement dans le **Calendrier** et dans **Ma journée**, au même titre que les événements et les tâches datées.

## Options envisagées

1. **Barre inférieure à 4 onglets (`Événements` | `Ma journée` | `À faire` | `Notes`) + modèle de domaine unifié `sealed class CalendarItem`**
2. **Remplacer `Ma journée` par `Notes`** (perte d'un écran phare d'Honor)
3. **Nicher les Notes dans un sous-onglet d'`À faire`** (accès moins direct et confusion entre tâches et documents)

## Décision retenue

**Option retenue : 4 onglets de premier niveau + `sealed class CalendarItem`.**

- Les 4 onglets conservent une ergonomie mobile optimale (4 destinations dans la `NavigationBar`, cibles ≥ 48 dp, libellés courts).
- Un modèle scellé Dart 3 `CalendarItem` projette 5 sources hétérogènes dans les vues Calendrier et *Ma journée* :
  1. `EventCalendarItem`
  2. `TaskCalendarItem` (tâches avec `due_at != null`)
  3. `NoteReminderCalendarItem` (notes avec `reminder_at != null` ou `linked_date != null` et `show_in_calendar == true`)
  4. `HolidayCalendarItem`
  5. `ContactBirthdayCalendarItem`
- Le menu `OkFilterMenu` du Calendrier permet d'afficher ou masquer indépendamment les tâches (`show_tasks_in_calendar`) et les notes (`show_notes_in_calendar`).

## Conséquences

### Positives
- Un seul pipeline d'affichage pour les 5 vues calendrier et *Ma journée*, sans duplication de code entre événements, tâches et notes.
- Exhaustivité garantie à la compilation grâce au pattern matching Dart 3 sur `sealed class CalendarItem`.
- Accès direct en 1 tap aux 4 piliers de l'application.

### Négatives / Risques & Mitigations
- **Risque** : surcharge visuelle en vue Mois/Jour si un utilisateur accumule beaucoup d'événements, tâches et notes rappel le même jour.
  - **Mitigation** : filtres rapides en 1 tap dans `OkFilterMenu` + pastilles plafonnées à 3 indicateurs en vue Mois compacte + distinction visuelle par icône (calendrier, cercle à cocher, bloc-notes + cloche).
