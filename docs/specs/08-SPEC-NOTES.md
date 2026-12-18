# 08 — Spécification Fonctionnelle : Notes (Onglet « Notes »)

> **Exigences spécifiques validées** : 4e onglet de la barre inférieure · Notes riches structurées (texte formaté léger, listes, checklists) · Images jointes · Dossiers & étiquettes colorées · Épinglage · Lien optionnel vers un événement ou une date · **Rappel de note déclenchant une notification locale ET affichant la note dans le Calendrier et *Ma journée***.
> **Références liées** : [03-DESIGN-SYSTEM.md](./03-DESIGN-SYSTEM.md) · [04-MODELE-DONNEES.md](./04-MODELE-DONNEES.md) · [05-SPEC-CALENDRIER.md](./05-SPEC-CALENDRIER.md)

---

## 1. Structure générale de l'écran Notes (`/notes`)

### 1.1 Barre supérieure (AppBar)
Cohérente avec l'esthétique Honor/MagicOS :
- **Gauche** :
  - Bouton tiroir des dossiers (`>≡`, `ValueKey('notes_drawer_button')`) + titre courant (`Toutes les notes`, nom d'un dossier, `Avec rappel` ou `Archives`).
- **Droite** (3 icônes ≥ 48 × 48 dp) :
  1. **Basculer Liste / Grille** (`Icons.grid_view` / `Icons.view_agenda_outlined`, `ValueKey('notes_layout_toggle')`).
  2. **Recherche** (`ValueKey('notes_search_button')`) → ouvre `/search` sur l'onglet `Notes`.
  3. **Tri / Options** (`⋮`) : trier par *Date de modification* (défaut), *Date de création*, *Date de rappel*, *Titre* ; gérer les étiquettes.

### 1.2 Tiroir latéral des dossiers & filtres (`NotesFolderDrawer`)
- **Vues intelligentes** :
  - `Toutes les notes`
  - `Épinglées`
  - `Avec rappel` (notes ayant un `reminder_at` actif ou futur)
  - `Liées au calendrier` (notes liées à un événement ou une date)
- **Dossiers** (`note_folders`) :
  - Liste des dossiers personnalisés (icône dossier colorée + nom + compteur) + bouton `+ Nouveau dossier`.
- **Étiquettes (Tags)** (`note_tags`) :
  - Chips colorées cliquables pour filtrer rapidement (multi-sélection possible) + bouton `+ Nouvelle étiquette`.

### 1.3 Barre horizontale de filtres rapides (Tags)
Sous l'AppBar, un bandeau horizontal scrollable de pilules permet de filtrer instantanément par étiquette colorée ou par statut *Avec rappel*.

### 1.4 Liste / Grille des notes (`NoteCard`)
- **Section « Épinglées »** en tête (si au moins une note est épinglée), suivie de la section « Autres notes ».
- **Modes d'affichage** :
  - **Grille (2 colonnes masonry / équilibrée)** ou **Liste (cartes pleine largeur)**.
- **Contenu d'une `NoteCard`** (carte `surface` arrondie `20 dp`, liseré ou léger fond teinté si `color_hex` défini) :
  - En-tête : titre en `cardTitle` SemiBold + icône épingle (`Icons.push_pin`) si épinglée.
  - Aperçu : 3 à 4 lignes extraites du contenu (affiche les cases cochées/non cochées en miniature si la note contient une checklist, et une miniature de la première image jointe si présente).
  - Pied de carte :
    - **Badge Rappel** (pilule `brandPrimaryContainer` avec icône cloche + date/heure, ex. `🔔 19 déc. 14:00`) si `reminder_at != null`.
    - **Badge Lien calendrier** (icône calendrier + titre événement ou date) si liée.
    - Chips des étiquettes associées (max 2 + `+N`) et date de dernière modification.
- **Appui long / Swipe** : épingler/désépingler, déplacer vers un dossier, dupliquer, supprimer (avec `SnackBar` `Annuler`).
- **FAB `+`** (`ValueKey('fab_add')`) : ouvre `/notes/new`.

---

## 2. Éditeur de note riche structurée (`/notes/new` & `/notes/:id`)

### 2.1 Format de document structuré (`content_json`)
Pour garantir une édition fluide, fiable, sans dépendance lourde fragile et facile à tester unitairement, le corps d'une note est modélisé par une liste ordonnée de blocs (`List<NoteBlock>` sérialisée en JSON) :

```dart
sealed class NoteBlock {
  String get id;
}

final class HeadingBlock extends NoteBlock { int level; String text; } // H1, H2
final class ParagraphBlock extends NoteBlock { List<TextSpanRun> spans; } // bold, italic, underline
final class BulletListBlock extends NoteBlock { List<String> items; }
final class NumberedListBlock extends NoteBlock { List<String> items; }
final class ChecklistBlock extends NoteBlock { List<ChecklistItem> items; } // {id, text, isChecked}
```

- À chaque sauvegarde (auto-save débouncé à `500 ms` + sauvegarde immédiate à la fermeture), `plain_text` est recalculé automatiquement à partir des blocs pour alimenter les aperçus et la recherche plein texte.

### 2.2 Barre supérieure de l'éditeur
- Bouton retour (sauvegarde automatique).
- **Bouton Épingler** (`ValueKey('note_pin_button')`).
- **Bouton Rappel** (`Icons.notifications_active_outlined`, `ValueKey('note_reminder_button')`) — coloré en `brandPrimary` lorsqu'un rappel est actif.
- **Menu `⋮`** :
  - *Lier à un événement ou une date*
  - *Changer de dossier*
  - *Gérer les étiquettes*
  - *Couleur de la note*
  - *Convertir en tâche (À faire)* (crée une tâche avec titre, description ou sous-tâches issues de la checklist)
  - *Partager / Exporter (Texte ou Markdown)*
  - *Supprimer la note*

### 2.3 Zone d'édition & Bandeau de métadonnées
- **Champ Titre** (`ValueKey('note_title_input')`, grande taille `20 sp` SemiBold).
- **Bandeau de chips contextuelles** (affiché sous le titre si renseignées) :
  - Chip **Dossier** (cliquable pour changer).
  - Chip **Rappel** (`🔔 19 déc. à 14:00 · Affiché dans le calendrier`, cliquable pour modifier ou supprimer).
  - Chip **Événement / Date liée** (cliquable pour ouvrir l'événement ou modifier le lien).
  - Chips **Étiquettes colorées**.
- **Galerie d'images jointes** (`note_attachments`) : miniatures horizontales cliquables (visualiseur plein écran avec zoom) + bouton `×` pour détacher/supprimer une image.
- **Corps éditable** (`ValueKey('note_body_input')`) : édition fluide par blocs avec cases à cocher interactives pour les checklists.

### 2.4 Barre d'outils de mise en forme (au-dessus du clavier)
Barre horizontale compacte (`48 dp` de hauteur) offrant :
- **Gras (`B`)**, **Italique (`I`)**, **Souligné (`U`)**
- **Titre (`H1`/`H2`)**
- **Checklist** (`Icons.check_box_outlined`, `ValueKey('note_toolbar_checklist')`)
- **Liste à puces** & **Liste numérotée**
- **Ajouter une image** (`Icons.image_outlined`, Galerie ou Caméra via `image_picker` → stockage local dans `LocalMediaStorage`)

---

## 3. Rappel de note & Intégration dans le Calendrier (Exigence clé)

### 3.1 Bottom sheet « Rappel de note » (`NoteReminderSheet`)
Ouvert via le bouton cloche (`ValueKey('note_reminder_button')`) :
- **Raccourcis rapides** : *Dans 1 heure*, *Ce soir (18:00)*, *Demain matin (09:00)*, *Semaine prochaine*, *Date & heure personnalisées*.
- **Sélecteur Date & Heure** précis (`reminder_at`).
- **Récurrence optionnelle** (`reminder_rrule`) : *Jamais*, *Tous les jours*, *Toutes les semaines*, *Tous les mois*, *Tous les ans*.
- **Switch « Afficher dans le calendrier »** (`show_in_calendar`, **activé par défaut à `true`** lorsque l'utilisateur ajoute un rappel, `ValueKey('note_show_in_calendar_switch')`).
- Boutons : `Supprimer le rappel` (si existant) et `Enregistrer` (`ValueKey('note_reminder_save_button')`).

### 3.2 Notification locale
- Enregistrer un rappel planifie une notification locale via `LocalNotificationService` (canal `ok_agenda_notes`) contenant le titre de la note et un extrait de `plain_text`.
- Le tap sur la notification ouvre directement `/notes/<id>`.
- Si le rappel est supprimé ou la note supprimée/archivée, la notification est immédiatement annulée.

### 3.3 Affichage de la note dans le Calendrier & *Ma journée*
Lorsqu'une note possède un `reminder_at != null` (ou une `linked_date != null`) et que `show_in_calendar == true` :
- Elle est projetée en `NoteReminderCalendarItem` dans le flux unifié `CalendarItem`.
- **Rendu distinctif** :
  - Icône dédiée (bloc-notes + cloche) et couleur de la note / de son dossier (ou couleur par défaut Ambre `#F59E0B`).
  - **Vue Mois** : pastille colorée sous la date + ligne dédiée dans la liste du jour sélectionné (avec heure du rappel et aperçu).
  - **Vue Semaine / Jour** : bloc positionné à l'heure du rappel (durée visuelle 30 min) ou dans *Journée entière* s'il s'agit uniquement d'une `linked_date` sans heure.
  - **Vue Événements (Agenda)** : carte chronologique à la date du rappel.
  - **Ma journée** : carte intégrée au programme du jour à son heure de rappel.
- **Filtrage** : l'utilisateur peut à tout moment afficher ou masquer toutes les notes du calendrier via le menu `OkFilterMenu` (`Afficher les notes` / `Masquer les notes`).
- **Navigation** : un tap sur une note affichée dans le Calendrier ou *Ma journée* ouvre directement son éditeur `/notes/:id`.

### 3.4 Lien optionnel vers un événement ou une date
- Depuis le menu `⋮` de l'éditeur (ou depuis la fiche détail d'un événement via *Ajouter une note liée*), une note peut être rattachée à :
  - un **événement précis** (`linked_event_id`) : la note apparaît alors dans la section *Notes liées* de la fiche détail de l'événement (ex. compte-rendu de réunion, liste de préparation).
  - une **date** (`linked_date`) : la note apparaît ce jour-là dans le calendrier sans déclencher forcément d'alarme sonore.
