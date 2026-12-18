// SPDX-License-Identifier: EUPL-1.2

import 'package:flutter_test/flutter_test.dart';
import 'package:ok_agenda/features/search/domain/text_normalizer.dart';

void main() {
  group('SearchTextNormalizer', () {
    test('folds case, French accents, ligatures, and combining diacritics', () {
      expect(
        SearchTextNormalizer.normalize('Réunion Équipe'),
        'reunion equipe',
      );
      expect(SearchTextNormalizer.normalize('NOËL à Cœur'), 'noel a coeur');
      expect(
        SearchTextNormalizer.normalize('Ça été très sûr'),
        'ca ete tres sur',
      );
      expect(
        SearchTextNormalizer.normalize('Æther & Straße'),
        'aether & strasse',
      );
      // NFD decomposed e + combining acute accent
      expect(SearchTextNormalizer.normalize('Cafe\u0301'), 'cafe');
      expect(
        SearchTextNormalizer.normalize('   Multi\t\n  espaces  '),
        'multi espaces',
      );
    });

    test('tokenizes normalized queries cleanly', () {
      expect(SearchTextNormalizer.tokenize('  Réunion   PARIS  '), <String>[
        'reunion',
        'paris',
      ]);
      expect(SearchTextNormalizer.tokenize('   '), isEmpty);
    });

    test(
      'findMatchRanges locates accented substrings accurately in original text',
      () {
        const source = 'Réunion d’équipe à Noël';
        final ranges = SearchTextNormalizer.findMatchRanges(
          source,
          'reunion noel',
        );

        expect(ranges, <TextMatchRange>[
          const TextMatchRange(0, 7),
          const TextMatchRange(19, 23),
        ]);
        expect(source.substring(ranges[0].start, ranges[0].end), 'Réunion');
        expect(source.substring(ranges[1].start, ranges[1].end), 'Noël');
      },
    );

    test('findMatchRanges handles ligatures and merges overlapping tokens', () {
      const source = 'Cœur de Lion';
      final ranges = SearchTextNormalizer.findMatchRanges(source, 'coeur');
      expect(ranges, <TextMatchRange>[const TextMatchRange(0, 4)]);
      expect(source.substring(ranges.first.start, ranges.first.end), 'Cœur');

      const mergedSource = 'Présentation projet';
      final merged = SearchTextNormalizer.findMatchRanges(
        mergedSource,
        'pres sent',
      );
      expect(merged, <TextMatchRange>[const TextMatchRange(0, 7)]);
    });
  });
}
