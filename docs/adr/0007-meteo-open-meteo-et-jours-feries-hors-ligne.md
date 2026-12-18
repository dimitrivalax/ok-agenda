# ADR-0007 — Météo via Open-Meteo (sans clé API) et jours fériés calculés hors-ligne

- **Statut** : Accepté
- **Date** : 2026-12-18
- **Décideurs** : Propriétaire du projet Ok-Agenda
- **Specs associées** : [05-SPEC-CALENDRIER.md](../specs/05-SPEC-CALENDRIER.md) · [06-SPEC-MA-JOURNEE.md](../specs/06-SPEC-MA-JOURNEE.md) · [09-SPEC-TRANSVERSAL.md](../specs/09-SPEC-TRANSVERSAL.md)

---

## Contexte et problématique

Ok-Agenda étant une application **open source (EUPL-1.2)** sans backend propre :
1. La carte météo de *Ma journée* ne doit pas embarquer de clé API payante/secrète dans le code source public.
2. Les jours fériés nationaux/régionaux (France par défaut) doivent s'afficher de manière fiable même totalement hors-ligne, sur n'importe quelle année passée ou future.

## Options envisagées

### Météo
1. **Open-Meteo** (Forecast + Geocoding API : gratuit, sans clé API, respectueux de la vie privée, licence données CC BY 4.0) + cache Drift 30 min.
2. **OpenWeatherMap / WeatherAPI** — nécessite une clé API personnelle (problématique en open source client-side et quotas stricts).

### Jours fériés
1. **Calcul algorithmique hors-ligne intégré** (jours fixes + algorithme de Meeus/Butcher pour Pâques, Ascension, Pentecôte, + option Alsace-Moselle) avec table `holiday_cache` extensible par pays.
2. **API externe (ex. Nager.Date / API gouv.fr)** uniquement — échoue au premier lancement hors-ligne.

## Décision retenue

**Options retenues : Open-Meteo (avec cache local 30 min et mode ville manuelle si GPS refusé) + calcul algorithmique hors-ligne des jours fériés.**

- Aucun secret ni clé API dans le dépôt public.
- Attribution visible **Open-Meteo (CC BY 4.0)** dans *Paramètres > À propos*.
- Les jours fériés FR fonctionnent instantanément sans réseau pour toute année ; l'architecture `HolidayService` + `holiday_cache` permet d'ajouter d'autres pays facilement.

## Conséquences

### Positives
- Build open-source 100 % reproductible dès le `git clone` sans configuration de clés secrètes.
- Respect de la vie privée (localisation approximative uniquement, désactivable au profit d'une ville manuelle).
- Disponibilité 100 % hors-ligne des jours fériés et repli sur cache pour la météo.

### Négatives / Risques & Mitigations
- **Risque** : limitation de débit ou changement de schéma sur Open-Meteo.
  - **Mitigation** : TTL de cache de 30 minutes + seuil de déplacement de 5 km + parsing JSON défensif + interface `WeatherGateway` facilement remplaçable.
