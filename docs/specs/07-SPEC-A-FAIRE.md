# 07 — Spécification Fonctionnelle : À faire (Onglet « À faire »)

> **Références captures Honor** : `082519`, `082529`.
> **Références liées** : [03-DESIGN-SYSTEM.md](./03-DESIGN-SYSTEM.md) · [04-MODELE-DONNEES.md](./04-MODELE-DONNEES.md) · [05-SPEC-CALENDRIER.md](./05-SPEC-CALENDRIER.md)

---

## 1. Structure générale de l'écran À faire (`/tasks`)

### 1.1 Barre supérieure (AppBar)
Fidèle à la capture `082519` :
- **Gauche** :
  - Bouton tiroir de listes (`Icons.menu_open` / `>≡`, `ValueKey('tasks_drawer_button')`) + titre de la liste active (par défaut `Tout`).
- **Droite** (3 icônes ≥ 48 × 48 dp) :
  1. **Affichage / Tri** (`ValueKey('tasks_sort_button')`) : bottom sheet ou menu flottant permettant de choisir le **Groupement** (*Par date* [défaut], *Par liste*, *Par priorité*, *Aucun*) et le **Tri** (*Date d'échéance*, *Priorité*, *Date de création*, *Alphabétique*, *Ordre manuel*).
  2. **Recherche** (`ValueKey('tasks_search_button')`) → ouvre `/search` pré-positionné sur l'onglet `À faire`.
  3. **Filtre** (`ValueKey('tasks_filter_button')`) → *Afficher/Masquer les tâches terminées*, *Filtrer par priorité*, *Avec/sans échéance*.

### 1.2 Tiroir latéral des listes / catégories (`TaskListsDrawer`)
Ouvert via le bouton `>≡` (ou swipe depuis le bord gauche) :
- **Vues intelligentes** :
  - `Tout` (toutes les tâches non terminées, compteur total)
  - `Aujourd'hui` (échéance aujourd'hui ou en retard)
  - `Planifiées` (tâches avec `due_at != null`)
  - `Terminées`
- **Listes personnalisées** (`task_lists`) :
  - Chaque liste affiche son icône colorée, son nom et le compteur de tâches actives.
  - Listes créées au premier lancement : `Personnel` (bleu), `Travail` (violet), `Courses` (vert) — modifiables/supprimables.
  - Bouton `+ Nouvelle liste` ouvrant une boîte de dialogue (nom, choix parmi 8 couleurs, choix d'icône).
  - Appui long sur une liste personnalisée : *Renommer / Changer la couleur*, *Supprimer* (les tâches associées passent en « Non classées » plutôt que d'être détruites, sauf confirmation explicite).

---

## 2. Liste des tâches & Groupes repliables

### 2.1 Groupement par date (mode par défaut)
Sections repliables (chevron `^` / `v` à droite, état mémorisé) affichant le compteur entre parenthèses (cf. capture `082519`) :
1. `En retard (N)` — titre en couleur `danger` (affiché seulement si N > 0)
2. `Aujourd'hui (N)`
3. `Demain (N)`
4. `À venir (N)`
5. `Aucune date (N)`
6. `Terminées (N)` (repliée par défaut, affichée si filtre activé)

### 2.2 Carte de tâche (`TaskCard`)
- Carte blanche `surface` arrondie `20 dp` sur fond `background`.
- **Gauche** : bouton cercle à cocher (`24 dp`, cible tactile `48 × 48 dp`, `ValueKey('task_checkbox_<id>')`), bordure teintée selon la priorité (`danger` Haute, `warning` Moyenne, `textSecondary` Basse).
  - Au tap : animation de coche + titre barré grisé → déplacement vers `Terminées` + `SnackBar` avec action `Annuler` (`Undo`).
  - **Tâche récurrente cochée** : marque l'occurrence terminée et crée automatiquement la prochaine occurrence calculée par `RruleEngine` (avec son rappel replanifié).
- **Centre** :
  - Titre (1–2 lignes max avec ellipsis).
  - Métadonnées discrètes si renseignées : date/heure d'échéance (en `danger` si en retard), icône récurrence, compteur de sous-tâches (`2/4`), pastille de liste colorée.
- **Interaction Swipe vers la gauche** (cf. texte d'aide dans capture `082519` : *« Faites glisser vers la gauche sur une tâche... »*) :
  - Révèle 3 actions rapides colorées :
    1. **Reporter** (icône calendrier — choix rapide : *Demain*, *Semaine prochaine*, *Choisir date*).
    2. **Liste / Catégorie** (icône dossier — déplace vers une autre liste).
    3. **Supprimer** (icône corbeille rouge — supprime avec `SnackBar` `Annuler`).

### 2.3 Tâches d'accueil (Onboarding optionnel)
Au tout premier lancement, si la base est vide, l'application peut afficher soit un état vide épuré, soit 3 tâches de découverte non intrusives (cochables/supprimables immédiatement) alignées sur l'esprit Honor (configurable via un flag d'initialisation, désactivé en mode test E2E pour garantir une base propre).

---

## 3. Ajout rapide en bottom sheet (`TaskQuickAddSheet`)

Ouvert au tap sur le FAB `+` (`ValueKey('fab_add')`) de l'onglet `À faire` (cf. capture `082529`) :
- Apparaît collé juste au-dessus du clavier virtuel, fond `surface`, coins supérieurs arrondis `24 dp`.
- **Champ 1** (`ValueKey('task_quick_add_input')`, autofocus actif) : `À faire` (titre obligatoire).
- **Champ 2** (`ValueKey('task_quick_add_desc')`) : `Décrire cette tâche ou ce plan` (description optionnelle).
- **Barre d'actions inférieure** :
  - Pilule `🕐 Définir l'heure` (`ValueKey('task_quick_add_due_button')`) : ouvre un sélecteur rapide de date/heure + raccourcis (*Aujourd'hui*, *Demain*, *Ce week-end*, *Heure* + *Rappel*). Une fois défini, la pilule affiche la date/heure choisie avec un `×` pour effacer.
  - Pilule `•••` (`ValueKey('task_quick_add_more_button')`) : ouvre les options complémentaires inline ou bascule vers le formulaire complet (Liste/Catégorie, Priorité, Récurrence, Sous-tâches).
  - Bouton circulaire à droite `✓` (`ValueKey('task_quick_add_submit')`) : couleur `brandPrimary` (atténuée tant que le titre est vide), enregistre la tâche immédiatement et planifie son rappel local si une heure est définie.

---

## 4. Écran de détail complet d'une tâche (`/tasks/:id`)

Ouvert au tap sur une `TaskCard` :
- **En-tête** : bouton retour, case à cocher d'état, menu actions (*Dupliquer*, *Convertir en événement*, *Supprimer*).
- **Champs éditables** (sauvegarde automatique fluide ou bouton `✓`) :
  - Titre & Description multi-ligne.
  - **Sous-tâches** : liste ordonnée de sous-tâches cochables (`subtasks`) + champ `+ Ajouter une sous-tâche` + réordonnancement par glisser-déposer + suppression individuelle.
  - **Date & Heure d'échéance** (`due_at`, `has_due_time`).
  - **Rappel** (`reminder_at`) : notification locale déclenchée sur le canal `ok_agenda_tasks`.
  - **Fréquence / Récurrence** (`rrule`) : *Jamais*, *Tous les jours*, *Jours ouvrés*, *Toutes les semaines*, *Tous les mois*, *Tous les ans*, *Personnalisée*.
  - **Liste / Catégorie** (`list_id`).
  - **Priorité** (`Basse`, `Moyenne`, `Haute`).

---

## 5. Intégration avec le Calendrier et *Ma journée*

- Toute tâche ayant une date d'échéance (`due_at != null`) est automatiquement projetée en `TaskCalendarItem` :
  - Visible dans les 5 vues du **Calendrier** si le filtre `show_tasks_in_calendar == true` (activé par défaut, basculable depuis `OkFilterMenu`).
  - Visible dans **Ma journée** si elle est due aujourd'hui ou en retard.
- Cocher une tâche depuis le Calendrier ou *Ma journée* met à jour immédiatement la base Drift et se reflète en temps réel dans l'onglet `À faire`.
- Si une tâche porte un `due_at` avec `has_due_time == false`, elle apparaît dans la section *Journée entière* des vues Semaine/Jour et dans la liste du jour de la vue Mois. Si `has_due_time == true`, elle apparaît au créneau horaire correspondant (durée visuelle par défaut : 30 min).
