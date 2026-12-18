# ADR-0003 — Persistance hybride Drift (SQLite) & synchronisation calendriers natifs

- **Statut** : Accepté
- **Date** : 2026-12-18
- **Décideurs** : Propriétaire du projet Ok-Agenda
- **Specs associées** : [01-ARCHITECTURE-TECHNIQUE.md](../specs/01-ARCHITECTURE-TECHNIQUE.md) · [04-MODELE-DONNEES.md](../specs/04-MODELE-DONNEES.md)

---

## Contexte et problématique

L'utilisateur souhaite synchroniser ses agendas existants (Google Calendar, iCloud, Exchange configurés sur Android/iOS) tout en bénéficiant :
- d'un fonctionnement rapide **offline-first**,
- des métadonnées enrichies Honor absentes d'EventKit et CalendarContract (**priorité**, **emoji/icône**, **image jointe**, type `importantDay` / `birthday`),
- d'une base relationnelle robuste pour les **tâches**, **sous-tâches**, **notes riches**, **dossiers/tags** et la **recherche plein texte**.

## Options envisagées

1. **Hybride Drift (SQLite) + Passerelle native (`NativeCalendarGateway` via `device_calendar`) + table `event_extensions`**
2. **100 % local SQLite sans synchronisation native** (ne répond pas au besoin de synchroniser Google/iCloud)
3. **Backend cloud propriétaire (Firebase / Supabase)** (ajoute authentification, coûts d'hébergement, gestion RGPD serveur et complexité hors périmètre V1)
4. **Stockage NoSQL clé-valeur (Hive / SharedPreferences)** (inadapté aux requêtes relationnelles, filtres combinés et recherche multi-entités)

## Décision retenue

**Option retenue : Modèle hybride Drift (SQLite) + `NativeCalendarGateway` + `event_extensions`.**

- Les événements des agendas natifs sont lus/écrits via `NativeCalendarGateway` et mis en cache localement dans Drift.
- Les métadonnées Honor non supportées par Android/iOS sont stockées dans `event_extensions` et rattachées par la clé composite `<nativeCalendarId>::<nativeEventId>`.
- Les agendas 100 % locaux (`Mon agenda`), les tâches, les notes, les caches (météo, fériés) et les paramètres résident intégralement dans Drift.
- Pour éviter les doubles notifications, les rappels des événements natifs sont délégués à l'agenda OS, tandis que `LocalNotificationService` gère les événements locaux, anniversaires, tâches et notes.

## Conséquences

### Positives
- Zéro serveur à héberger, respect total de la vie privée, 100 % fonctionnel hors-ligne.
- Synchronisation transparente avec les comptes déjà configurés sur le téléphone.
- Résilience totale si la permission Calendrier est refusée (repli transparent sur les agendas locaux).
- Tests rapides et fiables via `NativeDatabase.memory()` et `FakeNativeCalendarGateway`.

### Négatives / Risques & Mitigations
- **Risque** : divergences ou orphelins si un événement natif est supprimé depuis une autre app.
  - **Mitigation** : passe de réconciliation à chaque synchro (au démarrage, retour foreground et refresh manuel) nettoyant les entrées disparues et leurs images locales associées.
- **Risque** : différences de comportement entre `CalendarContract` (Android) et `EventKit` (iOS).
  - **Mitigation** : encapsulation stricte derrière `NativeCalendarGateway` afin d'isoler toute spécificité plateforme.
