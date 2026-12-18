# ADR-0005 — Modélisation des notes riches par blocs JSON structurés (`NoteBlock`)

- **Statut** : Accepté
- **Date** : 2026-12-18
- **Décideurs** : Propriétaire du projet Ok-Agenda
- **Specs associées** : [04-MODELE-DONNEES.md](../specs/04-MODELE-DONNEES.md) · [08-SPEC-NOTES.md](../specs/08-SPEC-NOTES.md)

---

## Contexte et problématique

Le module Notes doit offrir une mise en forme légère (titres, gras, italique, souligné, listes à puces/numérotées), des **checklists interactives**, des images jointes, une recherche plein texte instantanée, la conversion d'une checklist en tâche/sous-tâches et l'export en Markdown — le tout de manière stable, maintenable et facilement testable sur Android & iOS.

## Options envisagées

1. **Modèle de blocs JSON structurés (`sealed class NoteBlock` dans `content_json`) + champ dénormalisé `plain_text`**
2. **Éditeur riche tiers complet (`flutter_quill` / `appflowy_editor`)** — puissant mais API volumineuse sujette à des breaking changes fréquents sur Flutter, plus complexe à thématiser fidèlement MagicOS et plus difficile à piloter dans les tests widgets/E2E.
3. **Markdown brut dans un simple `TextField`** — pas de checklists cochables directement ni de rendu WYSIWYG accessible au grand public.

## Décision retenue

**Option retenue : Modèle de blocs JSON structurés (`List<NoteBlock>`) + `plain_text` maintenu automatiquement à la sauvegarde.**

- 5 types de blocs scellés : `HeadingBlock`, `ParagraphBlock` (avec `List<TextSpanRun>` pour gras/italique/souligné), `BulletListBlock`, `NumberedListBlock`, `ChecklistBlock` (`{id, text, isChecked}`).
- Images jointes stockées en table dédiée `note_attachments` (fichiers copiés dans `LocalMediaStorage`).
- Désérialisation défensive : si un bloc inconnu ou JSON malformé est rencontré, repli propre vers un `ParagraphBlock` brut sans crash.

## Conséquences

### Positives
- Zéro dépendance à un éditeur tiers lourd ou fragile ; maîtrise totale du design MagicOS clair/sombre.
- Conversion triviale d'un `ChecklistBlock` en `TaskItem` + `List<SubTask>`, et export Markdown/texte pur déterministe.
- Recherche SQL rapide et fiable sur `plain_text`.
- Tests unitaires, widgets et E2E simples et déterministes.

### Négatives / Risques & Mitigations
- **Limite** : pas d'édition collaborative temps réel ni de tableaux complexes en V1.
  - **Mitigation** : le modèle `NoteBlock` versionné en JSON permet d'ajouter facilement de nouveaux types de blocs (tableaux, citations, code, audio) en V2+ sans migration destructive.
