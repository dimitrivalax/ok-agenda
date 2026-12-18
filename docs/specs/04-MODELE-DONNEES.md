# 04 — Modèle de Données & Schéma Drift (SQLite)

> **Références liées** : [01-ARCHITECTURE-TECHNIQUE.md](./01-ARCHITECTURE-TECHNIQUE.md) · [05-SPEC-CALENDRIER.md](./05-SPEC-CALENDRIER.md) · [07-SPEC-A-FAIRE.md](./07-SPEC-A-FAIRE.md) · [08-SPEC-NOTES.md](./08-SPEC-NOTES.md)

---

## 1. Vue d'ensemble relationnelle

```mermaid
erDiagram
    local_calendars ||--o{ events : "contient (local)"
    events ||--o{ reminders : "possède"
    event_extensions ||--o{ reminders : "enrichit natif"
    task_lists ||--o{ tasks : "contient"
    tasks ||--o{ subtasks : "décompose"
    note_folders ||--o{ notes : "classe"
    notes ||--o{ note_tag_links : "étiquetée"
    note_tags ||--o{ note_tag_links : "référencée"
    notes ||--o{ note_attachments : "joint"
    events ||--o{ notes : "lien optionnel"
```

Toutes les clés primaires métier utilisent des **UUID v4 (`TEXT`)**, et tous les horodatages sont stockés en **epoch milliseconds UTC (`INTEGER`)** accompagnés si nécessaire d'un identifiant de fuseau horaire IANA (`TEXT`, ex. `Europe/Paris`).

---

## 2. Tables Drift (`lib/core/database/tables/`)

### 2.1 `local_calendars` (Agendas locaux & préférences d'agendas natifs)
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID local ou `native:<nativeCalendarId>` |
| `name` | TEXT | NOT NULL | Nom affiché (défaut : `Mon agenda`) |
| `color_hex` | INTEGER | NOT NULL | Couleur ARGB (ex. `0xFF2F7CF6`) |
| `source_type` | TEXT | NOT NULL | `local` \| `native` |
| `native_calendar_id` | TEXT | NULLABLE | ID renvoyé par Android/iOS si `native` |
| `account_name` | TEXT | NULLABLE | Ex. `user@gmail.com` si `native` |
| `is_visible` | BOOLEAN | DEFAULT true | Affiché ou masqué dans les vues calendrier |
| `is_default` | BOOLEAN | DEFAULT false | Agenda sélectionné par défaut à la création |
| `is_read_only` | BOOLEAN | DEFAULT false | Vrai pour calendriers natifs en lecture seule |
| `created_at` | INTEGER | NOT NULL | Epoch ms UTC |

### 2.2 `events` (Événements locaux + cache miroir des événements natifs)
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID local |
| `calendar_id` | TEXT | FK → `local_calendars.id` | Agenda parent |
| `native_event_id` | TEXT | NULLABLE, INDEX | ID événement côté OS si synchronisé |
| `event_type` | TEXT | NOT NULL | `defaultEvent` \| `birthday` \| `importantDay` |
| `title` | TEXT | NOT NULL | Intitulé de l'événement |
| `emoji` | TEXT | NULLABLE | Emoji / icône choisi dans le champ intitulé |
| `description` | TEXT | NULLABLE | Texte libre |
| `location` | TEXT | NULLABLE | Lieu / adresse |
| `is_all_day` | BOOLEAN | DEFAULT false | Journée entière |
| `start_at` | INTEGER | NOT NULL, INDEX | Epoch ms UTC de début |
| `end_at` | INTEGER | NOT NULL, INDEX | Epoch ms UTC de fin |
| `timezone_id` | TEXT | NOT NULL | Identifiant IANA (ex. `Europe/Paris`) |
| `rrule` | TEXT | NULLABLE | Règle de récurrence RFC 5545 (ex. `FREQ=YEARLY;INTERVAL=1`) |
| `exdates_json` | TEXT | NULLABLE | Liste JSON des dates d'exceptions supprimées (ISO `YYYY-MM-DD`) |
| `priority` | TEXT | DEFAULT `'medium'` | `low` \| `medium` \| `high` |
| `image_path` | TEXT | NULLABLE | Chemin relatif vers l'image jointe dans le stockage applicatif |
| `attendees_json` | TEXT | NULLABLE | Liste JSON des participants `[{name, email, status}]` |
| `is_ignored` | BOOLEAN | DEFAULT false | Événement refusé/ignoré (filtrable via « Masquer les événements ignorés ») |
| `is_deleted` | BOOLEAN | DEFAULT false | Soft-delete pour réconciliation sync |
| `updated_at` | INTEGER | NOT NULL | Epoch ms UTC |

### 2.3 `event_extensions` (Métadonnées enrichies persistantes pour événements natifs)
Permet de conserver les enrichissements Honor lors des resynchronisations natives :
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `native_key` | TEXT | PK | Clé `<nativeCalendarId>::<nativeEventId>` |
| `event_type` | TEXT | DEFAULT `'defaultEvent'` | `defaultEvent` \| `birthday` \| `importantDay` |
| `emoji` | TEXT | NULLABLE | Emoji / icône |
| `priority` | TEXT | DEFAULT `'medium'` | `low` \| `medium` \| `high` |
| `image_path` | TEXT | NULLABLE | Image jointe locale |
| `updated_at` | INTEGER | NOT NULL | Epoch ms UTC |

### 2.4 `reminders` (Multi-rappels rattachés aux événements locaux)
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID |
| `event_id` | TEXT | FK → `events.id` ON DELETE CASCADE | Événement associé |
| `minutes_before` | INTEGER | NOT NULL | `0` (à l'heure), `5`, `10`, `15`, `30`, `60`, `1440` (1 jour), personnalisé |
| `notification_id` | INTEGER | NOT NULL | ID entier unique pour `flutter_local_notifications` |

### 2.5 `task_lists` (Listes / Catégories de tâches)
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID (liste système `inbox` par défaut) |
| `name` | TEXT | NOT NULL | Ex. `Personnel`, `Travail`, `Courses` |
| `color_hex` | INTEGER | NOT NULL | Couleur ARGB |
| `icon_name` | TEXT | NOT NULL | Identifiant d'icône |
| `sort_order` | INTEGER | DEFAULT 0 | Ordre d'affichage dans le tiroir |
| `created_at` | INTEGER | NOT NULL | Epoch ms UTC |

### 2.6 `tasks` (Tâches « À faire »)
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID |
| `list_id` | TEXT | FK → `task_lists.id` ON DELETE SET NULL | Liste/catégorie (null = non classée) |
| `title` | TEXT | NOT NULL | Intitulé de la tâche |
| `description` | TEXT | NULLABLE | Détails / plan |
| `is_completed` | BOOLEAN | DEFAULT false, INDEX | État cochée/à faire |
| `completed_at` | INTEGER | NULLABLE | Epoch ms UTC |
| `due_at` | INTEGER | NULLABLE, INDEX | Date/heure d'échéance (null = groupe « Aucune date ») |
| `has_due_time` | BOOLEAN | DEFAULT false | Vrai si une heure précise a été définie |
| `reminder_at` | INTEGER | NULLABLE | Date/heure du rappel local |
| `notification_id` | INTEGER | NULLABLE | ID notification locale |
| `rrule` | TEXT | NULLABLE | Récurrence optionnelle de la tâche (génère la prochaine occurrence au cochage) |
| `priority` | TEXT | DEFAULT `'medium'` | `low` \| `medium` \| `high` |
| `sort_order` | INTEGER | DEFAULT 0 | Ordre manuel |
| `created_at` | INTEGER | NOT NULL | Epoch ms UTC |
| `updated_at` | INTEGER | NOT NULL | Epoch ms UTC |

### 2.7 `subtasks` (Sous-tâches)
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID |
| `task_id` | TEXT | FK → `tasks.id` ON DELETE CASCADE | Tâche parente |
| `title` | TEXT | NOT NULL | Intitulé de l'étape |
| `is_completed` | BOOLEAN | DEFAULT false | État cochée |
| `sort_order` | INTEGER | DEFAULT 0 | Position |

### 2.8 `note_folders`, `note_tags`, `notes`, `note_tag_links`, `note_attachments`

#### `note_folders`
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID |
| `name` | TEXT | NOT NULL | Nom du dossier |
| `color_hex` | INTEGER | NOT NULL | Couleur ARGB |
| `sort_order` | INTEGER | DEFAULT 0 | Ordre |

#### `note_tags`
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID |
| `name` | TEXT | NOT NULL, UNIQUE | Libellé d'étiquette |
| `color_hex` | INTEGER | NOT NULL | Couleur ARGB |

#### `notes`
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID |
| `folder_id` | TEXT | FK → `note_folders.id` ON DELETE SET NULL | Dossier parent optionnel |
| `title` | TEXT | NOT NULL | Titre de la note |
| `content_json` | TEXT | NOT NULL | Document riche structuré en JSON (liste de blocs : paragraphe avec spans `bold/italic/underline`, titres `h1/h2`, liste à puces, liste numérotée, **checklist** `[{text, checked}]`) |
| `plain_text` | TEXT | NOT NULL | Extraction texte brut maintenue à chaque sauvegarde (pour aperçu carte & recherche rapide) |
| `color_hex` | INTEGER | NULLABLE | Couleur d'accent optionnelle de la note |
| `is_pinned` | BOOLEAN | DEFAULT false, INDEX | Épinglée en haut de la liste |
| `reminder_at` | INTEGER | NULLABLE, INDEX | **Date/heure du rappel de note** (si renseigné → notification locale + affichage dans le Calendrier et *Ma journée*) |
| `reminder_rrule` | TEXT | NULLABLE | Récurrence optionnelle du rappel de note |
| `show_in_calendar` | BOOLEAN | DEFAULT true | Affiche la note dans le calendrier lorsqu'un rappel ou une date liée est défini |
| `notification_id` | INTEGER | NULLABLE | ID notification locale |
| `linked_event_id` | TEXT | NULLABLE | Lien optionnel vers un événement (`events.id`) |
| `linked_date` | INTEGER | NULLABLE | Date liée optionnelle (epoch ms début de journée) sans forcément de rappel sonore |
| `is_archived` | BOOLEAN | DEFAULT false | Archivée / corbeille douce |
| `created_at` | INTEGER | NOT NULL | Epoch ms UTC |
| `updated_at` | INTEGER | NOT NULL, INDEX | Epoch ms UTC |

#### `note_tag_links`
| Colonne | Type SQL | Contraintes |
| :--- | :--- | :--- |
| `note_id` | TEXT | PK, FK → `notes.id` ON DELETE CASCADE |
| `tag_id` | TEXT | PK, FK → `note_tags.id` ON DELETE CASCADE |

#### `note_attachments`
| Colonne | Type SQL | Contraintes | Description |
| :--- | :--- | :--- | :--- |
| `id` | TEXT | PK | UUID |
| `note_id` | TEXT | FK → `notes.id` ON DELETE CASCADE | Note parente |
| `file_path` | TEXT | NOT NULL | Chemin relatif de l'image stockée localement |
| `mime_type` | TEXT | NOT NULL | Ex. `image/jpeg`, `image/png` |
| `sort_order` | INTEGER | DEFAULT 0 | Ordre d'affichage |
| `created_at` | INTEGER | NOT NULL | Epoch ms UTC |

### 2.9 Tables utilitaires (`holiday_cache`, `weather_cache`, `app_settings`)

#### `holiday_cache`
- `id` (`TEXT` PK : `<countryCode>:<region>:<dateIso>:<slug>`), `country_code` (`TEXT`, défaut `'FR'`), `region_code` (`TEXT`, nullable ex. `'FR-ALSACE'`), `date_iso` (`TEXT` `YYYY-MM-DD`, INDEX), `name` (`TEXT`), `year` (`INTEGER`).

#### `weather_cache`
- `id` (`INTEGER` PK = 1, singleton), `latitude` (`REAL`), `longitude` (`REAL`), `city_name` (`TEXT`), `temperature_c` (`REAL`), `weather_code` (`INTEGER` WMO Open-Meteo), `temp_min_c` (`REAL`), `temp_max_c` (`REAL`), `fetched_at` (`INTEGER` epoch ms UTC).

#### `app_settings` (Key-Value ou ligne singleton `id = 1`)
| Champ | Type | Valeur par défaut |
| :--- | :--- | :--- |
| `theme_mode` | TEXT | `'system'` (`light` \| `dark` \| `system`) |
| `locale_code` | TEXT | `'fr'` (`fr` \| `en`) |
| `first_day_of_week` | INTEGER | `1` (`1` = Lundi, `6` = Samedi, `7` = Dimanche) |
| `weekend_days_json` | TEXT | `'[6,7]'` (Samedi & Dimanche) |
| `show_week_numbers` | BOOLEAN | `false` |
| `show_important_dates_in_month` | BOOLEAN | `true` |
| `lock_timezone` | BOOLEAN | `false` |
| `locked_timezone_id` | TEXT | `null` (IANA) |
| `default_reminder_minutes` | INTEGER | `10` |
| `all_day_reminder_minutes` | INTEGER | `540` (`09:00` le jour même) |
| `notifications_enabled` | BOOLEAN | `true` |
| `contacts_sync_enabled` | BOOLEAN | `false` |
| `holiday_country_code` | TEXT | `'FR'` |
| `holidays_enabled` | BOOLEAN | `true` |
| `show_ignored_events` | BOOLEAN | `true` |
| `show_tasks_in_calendar` | BOOLEAN | `true` |
| `show_notes_in_calendar` | BOOLEAN | `true` |
| `weather_use_gps` | BOOLEAN | `true` |
| `weather_manual_city` | TEXT | `null` |
| `weather_manual_lat` | REAL | `null` |
| `weather_manual_lon` | REAL | `null` |
| `weather_unit` | TEXT | `'celsius'` (`celsius` \| `fahrenheit`) |

---

## 3. Modèle de domaine unifié : `CalendarItem`

Pour unifier l'affichage dans les 5 vues du Calendrier et dans *Ma journée*, un `sealed class CalendarItem` projette chaque source sur une plage `[rangeStart, rangeEnd]` :

```dart
sealed class CalendarItem {
  String get id;
  String get title;
  DateTime get startAt;
  DateTime get endAt;
  bool get isAllDay;
  int get colorHex;
}

final class EventCalendarItem extends CalendarItem { /* source: events + occurrenceDate */ }
final class TaskCalendarItem extends CalendarItem { /* source: tasks avec dueAt != null */ }
final class NoteReminderCalendarItem extends CalendarItem { /* source: notes avec reminderAt ou linkedDate */ }
final class HolidayCalendarItem extends CalendarItem { /* source: holiday_cache */ }
final class ContactBirthdayCalendarItem extends CalendarItem { /* source: flutter_contacts */ }
```

---

## 4. Moteur de récurrence (RRULE) & Fuseaux horaires

- **Format supporté** : sous-ensemble standard RFC 5545 :
  - `FREQ=DAILY|WEEKLY|MONTHLY|YEARLY`
  - `INTERVAL=<n>` (ex. toutes les 2 semaines)
  - `BYDAY=MO,TU,WE,TH,FR,SA,SU` (pour hebdomadaire et mensuel ex. `2MO`)
  - `BYMONTHDAY=<1..31>`
  - `COUNT=<n>` ou `UNTIL=<YYYYMMDDTHHMMSSZ>`
- **Expansion bornée** : `RruleEngine.expand(event, rangeStart, rangeEnd)` calcule dynamiquement les occurrences uniquement sur la fenêtre visible (jamais de matérialisation infinie en base), en excluant les dates présentes dans `exdates_json`.
- **Édition d'une série récurrente** :
  - *Cette occurrence uniquement* : ajoute la date à `exdates_json` de la série parente et crée un événement détaché.
  - *Cet événement et les suivants* : borne la série parente avec `UNTIL` la veille, et crée une nouvelle série à partir de la date modifiée.
  - *Tous les événements* : modifie directement l'événement parent.
- **Verrouillage fuseau horaire** :
  - Si `lock_timezone == false` (défaut) : les horaires sont convertis dans le fuseau local courant du téléphone.
  - Si `lock_timezone == true` : tous les événements s'affichent dans `locked_timezone_id`, même en voyage.
