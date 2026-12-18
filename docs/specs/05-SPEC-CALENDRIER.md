# 05 — Spécification Fonctionnelle : Calendrier (Onglet « Événements »)

> **Références captures Honor** : `082452`, `082547`, `082551`, `082603`, `082607`, `082616`, `082621`, `082628`, `082647`, `082657`, `082741`.
> **Références liées** : [03-DESIGN-SYSTEM.md](./03-DESIGN-SYSTEM.md) · [04-MODELE-DONNEES.md](./04-MODELE-DONNEES.md) · [10-STRATEGIE-TESTS.md](./10-STRATEGIE-TESTS.md)

---

## 1. Structure générale de l'écran Calendrier (`/calendar`)

### 1.1 Barre supérieure (AppBar)
- **Gauche** : Titre dynamique de la période active (ex. `Déc. 2026` en vues Mois/Semaine/Jour/Événements ; `2026` en vue Année). Un tap sur le titre ouvre un sélecteur rapide mois/année.
- **Droite** (3 icônes tactiles ≥ 48 × 48 dp) :
  1. **Recherche** (`Icons.search`, `ValueKey('calendar_search_button')`) → ouvre `/search` sur l'onglet `Événements`.
  2. **Filtre** (`Icons.filter_alt_outlined`, `ValueKey('calendar_filter_button')`) → ouvre le menu flottant `OkFilterMenu`.
  3. **Menu `⋮`** (`Icons.more_vert`, `ValueKey('calendar_more_button')`) → menu contextuel : *Aller à aujourd'hui*, *Synchroniser maintenant*, *Gérer les agendas*, *Paramètres* (`/settings`).
- **Bouton contextuel « Aujourd'hui »** : dès que la période affichée n'inclut plus la date courante, une pilule discrète ou une icône calendrier avec le jour courant apparaît à gauche de la loupe pour revenir instantanément à aujourd'hui.

### 1.2 Sélecteur de vues en pilule (`OkSegmentedPill`)
5 onglets de vue horizontaux dans une pilule `surfaceVariant` :
1. `Année` (`ValueKey('calendar_view_year')`)
2. `Mois` (`ValueKey('calendar_view_month')`) — **vue par défaut au premier lancement**
3. `Semaine` (`ValueKey('calendar_view_week')`)
4. `Jour` (`ValueKey('calendar_view_day')`)
5. `Événements` (`ValueKey('calendar_view_agenda')`)

La dernière vue sélectionnée est mémorisée en session.

### 1.3 Menu Filtre (`OkFilterMenu`)
Fidèle à la capture `082741`, enrichi du filtre pour les notes avec rappel :
- **Bloc 1 — Événements** :
  - `Afficher tous les événements` / `Masquer les événements ignorés`
- **Bloc 2 — Tâches** :
  - `Afficher les tâches` (`ValueKey('filter_show_tasks')`) / `Masquer les tâches` (`ValueKey('filter_hide_tasks')`)
- **Bloc 3 — Notes avec rappel** :
  - `Afficher les notes` (`ValueKey('filter_show_notes')`) / `Masquer les notes` (`ValueKey('filter_hide_notes')`)
- **Bloc 4 — Agendas / Comptes** :
  - Liste des agendas (locaux + natifs synchronisés) avec pastille colorée et case à cocher pour afficher/masquer individuellement chaque agenda.

---

## 2. Spécification des 5 vues

### 2.1 Vue `Année`
- **Mise en page** : Grille 3 colonnes × 4 lignes affichant les 12 mois de l'année active dans une grande carte blanche `surface` arrondie `24 dp` (cf. capture `082616`).
- **Navigation** : Swipe horizontal (ou défilement vertical paginé) pour changer d'année (`2025`, `2026`, `2027`…).
- **Rendu d'un mini-mois** :
  - Titre du mois (`Janvier`…`Décembre`), en `brandPrimary` (`#F2542D`) pour le mois courant.
  - En-tête 1 lettre des jours de la semaine (`L M M J V S D`) respectant `first_day_of_week`.
  - Numéros de jours en `yearMiniDay` (`11 sp`). Le jour courant est entouré d'un petit cercle plein `brandPrimary` texte blanc.
  - Les jours de week-end configurés sont teintés `textSecondary`.
- **Interaction** : Tap sur un mois → bascule directement sur la vue `Mois` positionnée sur ce mois.

### 2.2 Vue `Mois` (vue principale)
- **Mise en page** :
  - En-tête des jours de la semaine (`LUN. MAR. MER. JEU. VEN. SAM. DIM.`), respectant `first_day_of_week`, week-ends en `textSecondary`.
  - Colonne optionnelle à gauche affichant les **numéros de semaine ISO** si `show_week_numbers == true`.
  - Grille mensuelle de 6 semaines (42 cellules) avec swipe horizontal fluide (`PageView`) entre les mois.
  - Jours hors mois courant affichés en `textTertiary` (cliquables pour naviguer).
  - **Jour courant / sélectionné** :
    - Jour sélectionné = cercle plein `brandPrimary` (`#F2542D`), chiffre blanc gras.
    - Si un autre jour est sélectionné, le jour courant garde un contour ou chiffre `brandPrimary`.
  - **Indicateurs sous le numéro de jour** :
    - Mode compact (défaut) : jusqu'à 3 pastilles colorées (`4 dp`) représentant les agendas/items du jour (événement, tâche, note avec rappel) + étiquette discrète pour un jour férié ou une *Date importante* si `show_important_dates_in_month == true`.
    - **Tiroir inférieur redimensionnable** : séparé par une poignée `OkSheetHandle` centrée.
      - Glisser vers le haut étend la liste du jour et réduit la grille mensuelle à une seule ligne (bandeau de la semaine active).
      - Glisser vers le bas agrandit la grille mensuelle (mode étendu affichant des mini-pilules de titre directement dans chaque cellule).
  - **Liste du jour sélectionné** :
    - En-tête contextuel (`Aujourd'hui`, `Demain`, `Hier` ou `Vendredi 18 décembre`).
    - Affiche les `CalendarItem` filtrés du jour : jours fériés en bandeau discret, anniversaires avec icône gâteau, événements (barre colorée verticale gauche + emoji éventuel + titre + horaire ou `Journée entière`), tâches cochables inline (cercle à cocher), notes avec rappel (icône note + cloche + heure du rappel).
    - État vide : icône calendrier grise épurée + texte `Aucun événement` (cf. capture `082452`).

### 2.3 Vue `Semaine` (Portrait + Mode Paysage)
- **Bandeau supérieur** :
  - Cellule gauche : numéro de semaine (`51 S`, cf. capture `082628`).
  - 7 colonnes de jours (`LUN. 14` … `DIM. 20`) avec cercle `brandPrimary` sur le jour courant/sélectionné.
  - Bandeau `Journée entière` repliable sous les dates (affichant fériés, anniversaires, événements journée entière, tâches sans heure).
- **Grille horaire** :
  - Plage `00:00` à `23:59` (scroll initial centré autour de `08:00` ou de l'heure courante).
  - Lignes horizontales fines par heure, colonnes verticales par jour.
  - Ligne d'heure courante `brandPrimary` avec point à gauche sur la colonne du jour courant.
  - Blocs d'événements/tâches/notes positionnés proportionnellement à leur durée, colorés selon leur agenda/source, avec gestion des chevauchements (colonnes côte à côte).
- **Interaction** :
  - Swipe horizontal : semaine précédente / suivante.
  - Tap sur un créneau vide : ouvre le formulaire *Ajouter* pré-rempli à cette date et heure (+1 h par défaut).
  - Tap sur un bloc : ouvre sa fiche détail (événement, tâche ou note).
- **Mode paysage détaillé** (cf. capture `082628`) :
  - Lorsque la vue `Semaine` est active, la rotation de l'appareil en paysage est autorisée (`OrientationBuilder`).
  - En paysage, les colonnes s'élargissent pour afficher confortablement le titre complet, l'heure et le lieu dans chaque bloc horaire.
  - Au premier passage en vue `Semaine` en mode portrait, une modale d'astuce non bloquante (affichée une seule fois, mémorisée) informe : *« Vous pouvez faire pivoter l'appareil pour avoir une vue détaillée de votre semaine. »* + bouton `OK`.

### 2.4 Vue `Jour`
- **Bandeau de la semaine** : 7 jours glissants (`LUN. 14` … `DIM. 20`) swipeable horizontalement, jour sélectionné cerclé `brandPrimary` (cf. capture `082647`).
- **Section « Journée entière »** : pilules horizontales en haut de la grille si le jour comporte des éléments toute la journée (événements, fériés, anniversaires, tâches sans heure).
- **Timeline horaire** :
  - Colonne gauche des heures (`08:00`, `09:00`, …, `23:00`).
  - Badge pilule orange-corail de l'heure exacte (`08:26`) + ligne horizontale `brandPrimary` sur toute la largeur.
  - Blocs d'événements, tâches à heure fixe et notes avec rappel affichés en cartes arrondies colorées avec titre, horaire, lieu et icône de type.
  - Tap sur un créneau vide → création rapide à cette heure.

### 2.5 Vue `Événements` (Agenda chronologique)
- **Mise en page** (cf. capture `082657`) :
  - Liste verticale chronologique infinie (chargée par fenêtre glissante de ±6 mois, extensible à la demande) groupée par date en en-tête majuscule (`VENDREDI 3 JUILLET`, `SAMEDI 3 JUILLET 2027`).
  - Chaque item est une carte blanche arrondie `20 dp` contenant :
    - Une barre verticale colorée (`4 × 24 dp`, arrondie) à gauche.
    - Le titre (+ emoji éventuel). Les items passés sont grisés (`textSecondary`).
    - Sous le titre : icône de récurrence (`Icons.repeat`) + libellé humain (`Tous les ans`, `Toutes les semaines`…) si récurrent, ou le lieu / dossier.
    - À droite : `Journée entière` ou plage horaire (`08:30 - 09:30`), ou heure du rappel pour une note/tâche.
  - **Pagination future** : bouton texte en `brandPrimary` en fin de fenêtre : *« Évènements après le [date] »* qui charge la fenêtre suivante (ex. +2 ans).

---

## 3. Formulaire « Ajouter / Modifier un événement »

Ouvert depuis le FAB `+` de *Événements* ou *Ma journée* (ou via `/event/new`, `/event/:id/edit`), en bottom sheet plein écran (`OkSheetHandle`, barre supérieure `X` Annuler | `Ajouter` ou `Modifier` | `✓` Valider `ValueKey('event_save_button')`).

### 3.1 Sélecteur de type Honor (4 boutons ronds en tête)
1. **par défaut** (icône calendrier) — `eventType = defaultEvent`
2. **Anniversaires** (icône gâteau) — `eventType = birthday` (pré-configure `Journée entière = ON`, `Fréquence = Tous les ans`, rappel le jour même)
3. **Jours importants** (icône étoile) — `eventType = importantDay` (mis en avant dans la vue mensuelle si option activée)
4. **À faire** (icône coche) — raccourci qui bascule vers le formulaire de création de tâche (ou enregistre directement dans `tasks`)

### 3.2 Champs du formulaire (groupés en `OkGroupedCard`, cf. captures `082603` & `082607`)
1. **Carte Intitulé** :
   - Sélecteur d'emoji / icône à gauche (`Icons.sentiment_satisfied_outlined`) ouvrant une petite palette d'emojis contextuels.
   - Champ texte `Intitulé` (`ValueKey('event_title_input')`) — obligatoire pour activer `✓` (ou titre par défaut interdit, validation claire).
2. **Carte Temps & Récurrence** :
   - `Journée entière` (Switch `ValueKey('event_all_day_switch')`). Si activé, masque les pilules d'heure.
   - `Début` : pilule date (`18/12`) + pilule heure (`08:30`) ouvrant les sélecteurs date/heure.
   - `Fin` : pilule date (`18/12`) + pilule heure (`09:30`). Garantit automatiquement `fin >= début` (si début déplacé après fin, fin suit en conservant la durée).
   - `Fréquence` : `Jamais`, `Tous les jours`, `Toutes les semaines`, `Tous les mois`, `Tous les ans`, `Personnalisée…` (intervalle, jours de la semaine, fin par date ou nombre d'occurrences → génère la RRULE).
   - `Fuseau horaire` : fuseau IANA courant par défaut (ex. `GMT+1:00 heure normale d'Europe centrale`), recherchable parmi tous les fuseaux IANA.
3. **Carte Rappels** :
   - Liste des rappels actifs (pré-remplie avec `default_reminder_minutes`, ex. `10 minutes avant`, chacun supprimable via `×`).
   - Bouton texte `brandPrimary` : `Ajouter un rappel` (jusqu'à 5 rappels : *À l'heure*, *5 min*, *10 min*, *15 min*, *30 min*, *1 h*, *1 jour*, *Personnalisé*).
4. **Carte Lieu** :
   - Champ texte `Lieu` (`ValueKey('event_location_input')`).
5. **Carte Compte / Agenda** :
   - Pastille colorée + nom de l'agenda sélectionné (ex. `● Mon agenda >`), ouvrant la liste des agendas locaux et natifs inscriptibles.
6. **Carte Priorité** :
   - `Basse` | `Moyenne` (défaut) | `Haute` (affichée avec indicateur discret dans la fiche et les vues).
7. **Carte Participants** (si permission Contacts accordée ou saisie email libre) :
   - Ajout de participants depuis les Contacts du téléphone ou par saisie d'adresse e-mail.
8. **Carte Description & Pièce jointe** :
   - Champ multi-ligne `Décrire cet événement ou ce plan`.
   - Bouton texte `brandPrimary` : `Ajouter une image` (choix Galerie / Caméra via `image_picker`, copie dans `LocalMediaStorage`, aperçu miniature avec bouton de suppression).

---

## 4. Fiche Détail d'un événement (`/calendar/event/:id`)

- Affiche l'ensemble des métadonnées : badge type + couleur agenda, emoji + titre, date/heure/fuseau, récurrence lisible, lieu (cliquable pour copier/ouvrir carte), rappels, priorité, participants, description, image jointe (cliquable plein écran avec zoom), ainsi que les **Notes liées** à cet événement (avec bouton *Ajouter une note liée*).
- Actions : **Modifier**, **Dupliquer**, **Ignorer / Ne plus ignorer**, **Supprimer** (avec boîte de dialogue de choix pour les événements récurrents : *Cette occurrence uniquement* / *Cet événement et les suivants* / *Tous les événements*).

---

## 5. Jours fériés nationaux/régionaux & Anniversaires Contacts

### 5.1 Jours fériés
- **France (`FR`) activée par défaut** avec calcul algorithmique hors-ligne complet (jours fixes : 1er janv., 1er mai, 8 mai, 14 juil., 15 août, 1er nov., 11 nov., 25 déc. + jours mobiles basés sur Pâques : Lundi de Pâques, Ascension, Lundi de Pentecôte ; option régionale Alsace-Moselle : Vendredi Saint & Saint-Étienne).
- Architecture extensible par code pays (`FR`, `BE`, `CH`, `CA`, `US`, `GB`, etc.) via jeu de règles locales ou cache `holiday_cache` pour fonctionner 100 % hors-ligne.

### 5.2 Anniversaires des Contacts
- Activé via le switch *Données de contact* dans les Paramètres (permission `READ_CONTACTS` / `NSContactsUsageDescription`).
- Lit les dates d'anniversaire des contacts du smartphone, calcule l'âge si l'année de naissance est renseignée (`Anniversaire de Alice (32 ans)`), et les projette en `ContactBirthdayCalendarItem` (type journée entière, icône gâteau, couleur dédiée).
- Si la permission est refusée ou désactivée : aucune erreur bloquante, le calendrier fonctionne normalement sans anniversaires Contacts.
