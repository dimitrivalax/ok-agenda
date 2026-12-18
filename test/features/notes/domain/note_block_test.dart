// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/notes/domain/note_block.dart';

void main() {
  group('NoteDocumentCodec — serialization, plain_text & Markdown', () {
    test('round-trips all 5 NoteBlock types faithfully through JSON', () {
      final blocks = <NoteBlock>[
        const HeadingBlock(id: 'b1', level: 1, text: 'Sprint Planning'),
        const HeadingBlock(id: 'b2', level: 2, text: 'Objectifs'),
        const ParagraphBlock(
          id: 'b3',
          spans: <TextSpanRun>[
            TextSpanRun(text: 'Livrer '),
            TextSpanRun(text: 'Notes', bold: true),
            TextSpanRun(text: ' avec '),
            TextSpanRun(text: 'style', italic: true, underline: true),
          ],
        ),
        const BulletListBlock(
          id: 'b4',
          items: <String>['Architecture propre', 'Tests verts'],
        ),
        const NumberedListBlock(id: 'b5', items: <String>['Coder', 'Tester']),
        const ChecklistBlock(
          id: 'b6',
          items: <ChecklistItem>[
            ChecklistItem(id: 'c1', text: 'Schéma Drift', isChecked: true),
            ChecklistItem(id: 'c2', text: 'Éditeur riche', isChecked: false),
          ],
        ),
      ];

      final encoded = NoteDocumentCodec.encode(blocks);
      final decoded = NoteDocumentCodec.decode(encoded);

      expect(decoded, equals(blocks));

      final plain = NoteDocumentCodec.extractPlainText(decoded);
      expect(plain, contains('Sprint Planning'));
      expect(plain, contains('Livrer Notes avec style'));
      expect(plain, contains('• Architecture propre'));
      expect(plain, contains('1. Coder'));
      expect(plain, contains('[x] Schéma Drift'));
      expect(plain, contains('[ ] Éditeur riche'));

      final nonChecklist = NoteDocumentCodec.extractNonChecklistPlainText(
        decoded,
      );
      expect(nonChecklist, contains('Sprint Planning'));
      expect(nonChecklist, isNot(contains('Schéma Drift')));

      final checklist = NoteDocumentCodec.extractChecklistItems(decoded);
      expect(checklist.length, 2);
      expect(checklist.first.isChecked, isTrue);
      expect(checklist.last.isChecked, isFalse);

      final markdown = NoteDocumentCodec.toMarkdown(
        title: 'Réunion produit',
        blocks: decoded,
      );
      expect(markdown, startsWith('# Réunion produit\n\n# Sprint Planning'));
      expect(markdown, contains('## Objectifs'));
      expect(markdown, contains('Livrer **Notes** avec <u>*style*</u>'));
      expect(markdown, contains('- Architecture propre\n- Tests verts'));
      expect(markdown, contains('1. Coder\n2. Tester'));
      expect(markdown, contains('- [x] Schéma Drift\n- [ ] Éditeur riche'));
    });

    test('defensively recovers from corrupted, malformed, or unknown JSON', () {
      // Malformed JSON falls back to plainText when provided.
      final fromCorrupted = NoteDocumentCodec.decode(
        '{not valid json!!!',
        fallbackPlainText: 'Texte sauvegardé',
      );
      expect(fromCorrupted.length, 1);
      expect(fromCorrupted.single, isA<ParagraphBlock>());
      expect(
        (fromCorrupted.single as ParagraphBlock).plainText,
        'Texte sauvegardé',
      );

      // Wrapper object `{"blocks": [...]}` and unknown block type with text.
      final fromWrapper = NoteDocumentCodec.decode(
        '{"blocks":[{"type":"unknown_widget","text":"Rescapé"},{"type":"heading","level":99,"text":"Clamped"},{"type":"checklist","items":[{"text":"Achat","checked":true}]}]}',
      );
      expect(fromWrapper.length, 3);
      expect((fromWrapper[0] as ParagraphBlock).plainText, 'Rescapé');
      expect((fromWrapper[1] as HeadingBlock).level, 2);
      expect((fromWrapper[2] as ChecklistBlock).items.single.isChecked, isTrue);

      // Empty JSON + empty fallback yields empty list without throwing.
      expect(NoteDocumentCodec.decode(''), isEmpty);
      expect(NoteDocumentCodec.decode('[]'), isEmpty);
    });
  });
}
