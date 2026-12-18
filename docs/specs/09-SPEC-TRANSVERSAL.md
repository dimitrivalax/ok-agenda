# 09 — Spécifications Transversales : Recherche, Paramètres, Permissions & Hors-ligne

> **Références captures Honor** : `082716`, `082722`, `082734`.
> **Références liées** : [01-ARCHITECTURE-TECHNIQUE.md](./01-ARCHITECTURE-TECHNIQUE.md) · [03-DESIGN-SYSTEM.md](./03-DESIGN-SYSTEM.md) · [04-MODELE-DONNEES.md](./04-MODELE-DONNEES.md)

---

## 1. Recherche unifiée (`/search`)

Fidèle à la capture `082734`, étendue aux **3 modules** :

### 1.1 Interface
- **Barre supérieure** :
  - Bouton retour `<`.
  - Champ de recherche en pilule `surfaceVariant` (`ValueKey('search_input')`, autofocus à l'ouverture), icône loupe à gauche, texte placeholder `Rechercher`, bouton `×` pour effacer la saisie.
- **Sélecteur segmenté en pilule (`OkSegmentedPill`)** à 3 onglets :
  1. `Événements` (`ValueKey('search_tab_events')`)
  2. `À faire` (`ValueKey('search_tab_tasks')`)
  3. `Notes` (`ValueKey('search_tab_notes')`)
  - L'onglet initial est pré-sélectionné selon l'écran d'origine (Calendrier → `Événements`, À faire → `À faire`, Notes → `Notes`).
  - Affiche optionnellement le nombre de résultats par onglet dès qu'une requête est saisie (ex. `Notes (3)`).

### 1.2 Comportement & Pertinence
- **Recherche instantanée** (débouncée à `200 ms`, insensible à la casse et aux accents).
- **Champs indexés** :
  - `Événements` : titre, lieu, description, participants, jours fériés, anniversaires Contacts. Résultats groupés par date (même rendu que la vue *Événements*, occurrences futures et passées avec mise en surbrillance du terme recherché).
  - `À faire` : titre, description, intitulés des sous-tâches, nom de liste.
  - `Notes` : titre, `plain_text` (incluant textes des checklists), noms de dossiers et étiquettes.
- **État avant saisie** : affiche les 5 dernières recherches récentes (effaçables) ou les prochains éléments à venir (comme sur la capture `082734`).
- **Aucun résultat** : icône discrète + message *« Aucun résultat pour « [terme] » »*.

---

## 2. Écran Paramètres (`/settings`)

Fidèle aux captures `082716` & `082722`, enrichi des réglages nécessaires à la V1 (Thème, Langue, Météo, Agendas) et expurgé des éléments V2+ (*Autres calendriers*, *VIP*, *Gestion des horaires*).

Organisé en `OkGroupedCard` séparées par des titres de section en majuscules :

### Section 1 — Agendas & Jours fériés
- **Comptes et agendas** (`/settings/calendars`) :
  - Liste des calendriers natifs synchronisés (Google / iCloud / Exchange) avec état de synchronisation, couleur et visibilité, + bouton *Synchroniser maintenant*.
  - Liste des agendas 100 % locaux + bouton `+ Ajouter un agenda local` (nom, couleur, définir par défaut).
- **Jours fériés nationaux/régionaux** (`/settings/holidays`) :
  - Switch activer/désactiver les jours fériés.
  - Choix du pays (France par défaut) + option régionale (ex. Alsace-Moselle).

### Section 2 — PARAMÈTRES D'AFFICHAGE DE L'AGENDA
- **Affichage du numéro de semaine** (Switch `ValueKey('settings_week_numbers_switch')`, défaut : `OFF`) — affiche la colonne de semaines ISO en vue Mois.
- **Afficher les dates importantes en vue mensuelle** (Switch, défaut : `ON`) — met en évidence les événements de type `importantDay` et les jours fériés dans la grille mensuelle.
- **Premier jour de la semaine** (`ValueKey('settings_first_day_tile')`, défaut : `Lundi`) — choix : `Lundi`, `Dimanche`, `Samedi`.
- **Personnaliser le week-end** (défaut : `Samedi, Dimanche`) — sélection multi-jours (0 à 3 jours) teintés en `textSecondary`.

### Section 3 — Fuseau horaire
- **Verrouillage fuseau horaire** (Switch + sous-titre : *« Toujours afficher l'heure et la date de l'événement dans le fuseau horaire sélectionné. »*, défaut : `OFF`).
  - Lorsqu'activé, une ligne secondaire permet de sélectionner le fuseau IANA verrouillé.

### Section 4 — PARAMÈTRES DE RAPPEL
- **Notifications** : Switch global + lien vers les paramètres système de notifications si bloquées par l'OS.
- **Rappel par défaut** (défaut : `10 minutes avant`) — choix : *Aucun*, *À l'heure*, *5 min*, *10 min*, *15 min*, *30 min*, *1 heure*, *1 jour*.
- **Heure de rappel pour les événements d'une journée entière** (défaut : `Le jour même (9 h 00)`) — choix du jour (*Le jour même*, *1 jour avant*, *2 jours avant*) et de l'heure.

### Section 5 — Contacts & Météo
- **Données de contact** (Switch + sous-titre : *« Affiche les anniversaires des contacts et les détails des participants dans les événements de l'Agenda. »*, défaut : `OFF`). Activer ce switch déclenche la demande de permission Contacts.
- **Météo (Ma journée)** (`/settings/weather`) :
  - Mode : *Position automatique (GPS)* ou *Ville manuelle* (avec champ de recherche Open-Meteo Geocoding).
  - Unité de température : `°C` (défaut) ou `°F`.

### Section 6 — APPARENCE & LANGUE
- **Thème** (`ValueKey('settings_theme_tile')`) : `Système` (défaut) | `Clair` | `Sombre`. Application immédiate sans redémarrage.
- **Langue** (`ValueKey('settings_locale_tile')`) : `Français` (défaut) | `English`. Application immédiate sans redémarrage.

### Section 7 — À propos & Licence Open Source
- Version de l'application (`Ok-Agenda v1.0.0`).
- **Licence** : `Open Source — EUPL-1.2` (*European Union Public Licence v1.2*) avec accès direct au texte complet de la licence embarqué dans l'app et lien vers le dépôt source public.
- **Attributions & Licences tierces** : attribution **Open-Meteo** (CC BY 4.0) et écran natif des licences des packages open-source (`showLicensePage`).

---

## 3. Matrice des permissions & Parcours de dégradation gracieuse

Toutes les permissions sont demandées **au bon moment (just-in-time)** avec une explication claire avant la boîte de dialogue OS — **jamais en rafale au premier démarrage**.

| Permission | Déclencheur | Si accordée | Si refusée / révoquée (dégradation gracieuse) |
| :--- | :--- | :--- | :--- |
| **Calendrier** (Android/iOS) | Bannière discrète d'onboarding ou *Paramètres > Comptes et agendas* | Sync bidirectionnelle Google / iCloud / Exchange | L'app fonctionne à 100 % sur les agendas locaux (`Mon agenda`) ; bannière réversible pour activer plus tard dans les réglages OS |
| **Notifications** (+ Exact Alarms Android) | Création du premier rappel (événement, tâche ou note) ou *Paramètres* | Notifications locales livrées à l'heure exacte | Les rappels restent visibles dans le Calendrier et *Ma journée* ; bandeau discret proposant d'activer les notifications OS |
| **Localisation (approximative)** | Tap sur la carte météo *Ma journée* ou *Paramètres > Météo* | Météo géolocalisée automatique | Redirection fluide vers la sélection d'une **ville manuelle** (Open-Meteo Geocoding) |
| **Contacts** | Activation du switch *Données de contact* ou ajout de participant | Anniversaires Contacts dans le calendrier + autocomplétion participants | Switch reste sur `OFF` ; saisie manuelle d'e-mail toujours possible pour les participants |
| **Photos / Caméra** | Tap sur *Ajouter une image* (événement ou note) | Sélection galerie ou prise de photo locale | Message explicatif avec bouton *Ouvrir les réglages* ; la note/événement reste éditable sans image |

---

## 4. Comportement hors-ligne

- **100 % opérationnel sans connexion internet** pour :
  - Calendrier local, lecture du cache natif, calcul des récurrences et jours fériés.
  - Création, édition, cochage et suppression des événements locaux, tâches, sous-tâches et notes (y compris images locales).
  - Déclenchement des notifications locales planifiées.
  - Recherche unifiée plein texte.
- **Fonctionnalités dépendantes du réseau** :
  - Actualisation météo Open-Meteo → affiche le cache `weather_cache` s'il existe, sinon état hors-ligne discret.
  - Synchronisation cloud des calendriers natifs → gérée par le système OS dès le retour du réseau ; l'écriture locale dans le calendrier système Android/iOS fonctionne même hors-ligne et se synchronisera automatiquement ensuite.
