# 06 — Spécification Fonctionnelle : Ma journée (Onglet « Ma journée »)

> **Référence capture Honor** : `082503`.
> **Références liées** : [03-DESIGN-SYSTEM.md](./03-DESIGN-SYSTEM.md) · [04-MODELE-DONNEES.md](./04-MODELE-DONNEES.md) · [05-SPEC-CALENDRIER.md](./05-SPEC-CALENDRIER.md)

---

## 1. Objectif de l'écran (`/my-day`)

Offrir un tableau de bord chaleureux et focalisé sur la journée en cours (et un accès rapide au lendemain par geste *swipe vers le haut*), regroupant au même endroit :
- la météo locale en temps réel,
- les événements du jour (locaux, natifs, fériés, anniversaires),
- les tâches à faire aujourd'hui (et un rappel discret des tâches en retard),
- les notes possédant un rappel ou une date liée aujourd'hui.

---

## 2. Anatomie de l'écran

### 2.1 Barre supérieure (AppBar)
- **Gauche** :
  - Titre principal : `Ma journée` (`pageTitle`, 22 sp SemiBold)
  - Sous-titre : date courte du jour affiché (ex. `18 décembre`, `textSecondary`)
- **Droite** (3 icônes ≥ 48 × 48 dp) :
  1. **Icône Calendrier** (`ValueKey('my_day_go_calendar')`) : bascule vers l'onglet `Événements` sur la date affichée (ou ouvre un mini sélecteur de date).
  2. **Icône Filtre** (`ValueKey('my_day_filter_button')`) : ouvre `OkFilterMenu` (afficher/masquer événements ignorés, tâches, notes avec rappel, agendas).
  3. **Menu `⋮`** : *Actualiser la météo*, *Synchroniser*, *Paramètres* (`/settings`).

### 2.2 Carte Météo & Salutation (`WeatherBannerCard`, `ValueKey('my_day_weather_card')`)
Fidèle à la capture `082503` :
- **Style** : carte arrondie `20 dp` avec dégradé bleu (`weatherGradientStart` → `weatherGradientEnd`), texte blanc lisible (contraste WCAG ≥ 4.5:1).
- **Ligne supérieure (Météo)** :
  - État non configuré / permission GPS non encore accordée : `–°  Appuyez pour la météo ☀️` (tap déclenche la demande de permission GPS ou ouvre la saisie manuelle d'une ville).
  - État chargé : `<Température>°  <Ville> · <Condition> <Icône météo>  (Min/Max)` — ex. `12°  Paris · Éclaircies ⛅  7°/14°`.
  - État erreur réseau avec cache présent : affiche la dernière météo en cache avec une indication discrète *« Mis à jour à HH:mm »*.
  - Tap sur la carte météo : ouvre une feuille de détail météo du jour (température actuelle, ressentie, min/max, icône WMO, bouton *Actualiser*, lien *Changer de ville / Paramètres météo*).
- **Ligne centrale (Salutation dynamique selon l'heure locale)** :
  - `05:00 – 11:59` : *« Bonjour, passez une bonne journée ! »*
  - `12:00 – 17:59` : *« Bon après-midi ! »*
  - `18:00 – 21:59` : *« Bonsoir ! »*
  - `22:00 – 04:59` : *« Bonne nuit ! »*
- **Ligne inférieure** : date complète localisée (ex. `vendredi 18 décembre`).

### 2.3 Liste unifiée du jour
- **Section « En retard »** (affichée uniquement s'il existe des tâches non cochées dont `due_at < début d'aujourd'hui`) :
  - En-tête compact couleur `danger` avec compteur (ex. `En retard (2)`) et action rapide *Tout reporter à aujourd'hui*.
- **Section « Journée entière »** (si applicable) :
  - Jours fériés, anniversaires, événements journée entière, tâches datées sans heure, notes liées à la date sans heure.
- **Section chronologique « Programme du jour »** :
  - Cartes blanches arrondies `20 dp` triées par heure croissante, combinant :
    - **Événements** : barre colorée gauche, titre, heure (`09:00 - 10:00`), lieu éventuel. Tap → détail événement.
    - **Tâches** : cercle à cocher interactif inline (avec animation + SnackBar `Annuler`), titre, heure d'échéance, nom de liste. Tap → détail tâche.
    - **Notes avec rappel** : icône note + cloche, titre de la note, aperçu 1 ligne, heure du rappel. Tap → éditeur de note.
- **État vide** (cf. capture `082503`) :
  - Lorsque la journée ne contient aucun élément visible :
    - Illustration vectorielle SVG centrée (style épuré bleu/corail).
    - Titre centré : *« Quelle est votre tâche aujourd'hui ? »*
    - Sous-titre : *« Appuyez sur "+" pour noter vos événements. »*

### 2.4 Bas d'écran : Geste « Swipe vers le haut » pour le lendemain
Fidèle à la capture `082503` :
- Indicateur en bas de la vue (`ValueKey('my_day_tomorrow_hint')`) : flèche vers le haut + texte *« Faites glisser votre doigt vers le haut pour voir les événements du lendemain »* (également cliquable pour l'accessibilité / les utilisateurs ne souhaitant pas faire de geste).
- **Comportement** :
  - Un glissement vertical vers le haut depuis le bas de l'écran (ou un tap sur l'indicateur) ouvre une transition fluide vers la **vue « Demain »** (même structure avec date du lendemain, prévision météo du lendemain issue d'Open-Meteo, liste unifiée du lendemain et indicateur en haut *« Glisser vers le bas pour revenir à aujourd'hui »*).
- **FAB `+`** (`ValueKey('fab_add')`) : ouvre le formulaire *Ajouter un événement* (avec onglets `par défaut`, `Anniversaires`, `Jours importants`, `À faire`).

---

## 3. Intégration Météo (Open-Meteo)

### 3.1 API choisie
- **Open-Meteo** (`https://api.open-meteo.com/v1/forecast`) : 100 % gratuit pour usage non commercial, **aucune clé API requise**, faible latence, respectueux de la vie privée.
- **Paramètres de requête** :
  ```text
  ?latitude=<lat>&longitude=<lon>&current=temperature_2m,apparent_temperature,weather_code&daily=temperature_2m_max,temperature_2m_min,weather_code&timezone=auto&forecast_days=2
  ```
- **Recherche de ville manuelle (si GPS refusé ou mode manuel)** :
  - Open-Meteo Geocoding API (`https://geocoding-api.open-meteo.com/v1/search?name=<query>&count=5&language=fr`).

### 3.2 Politique de cache & gestion des erreurs
- **TTL du cache (`weather_cache`)** : 30 minutes. Aucune requête réseau n'est relancée si les données en cache ont moins de 30 minutes et que la localisation n'a pas changé de plus de 5 km (sauf rafraîchissement manuel).
- **Mapping des codes WMO** : table exhaustive traduisant les codes WMO (`0` Ciel dégagé, `1-3` Nuageux, `45-48` Brouillard, `51-67` Pluie, `71-77` Neige, `80-82` Averses, `95-99` Orage) en icône + libellé ARB localisé (FR/EN).
- **Dégradation gracieuse** :
  - Mode hors-ligne : utilise `weather_cache` si disponible, sinon affiche *« Météo indisponible hors ligne »* sans erreur bloquante.
  - Permission GPS refusée : propose un raccourci direct vers la recherche de ville manuelle.
