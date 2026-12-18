// SPDX-License-Identifier: EUPL-1.2

/// Match span `[start, end)` in UTF-16 code unit offsets of the original text.
final class TextMatchRange {
  const TextMatchRange(this.start, this.end);

  final int start;
  final int end;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TextMatchRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'TextMatchRange($start, $end)';
}

/// Pure Dart case- and diacritic-insensitive text normalizer & highlighter
/// for unified search (`09-SPEC-TRANSVERSAL.md` section 1.2).
abstract final class SearchTextNormalizer {
  static const Map<String, String> _foldingMap = <String, String>{
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'ā': 'a',
    'ă': 'a',
    'ą': 'a',
    'æ': 'ae',
    'ç': 'c',
    'ć': 'c',
    'ĉ': 'c',
    'ċ': 'c',
    'č': 'c',
    'ď': 'd',
    'đ': 'd',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ē': 'e',
    'ĕ': 'e',
    'ė': 'e',
    'ę': 'e',
    'ě': 'e',
    'ĝ': 'g',
    'ğ': 'g',
    'ġ': 'g',
    'ģ': 'g',
    'ĥ': 'h',
    'ħ': 'h',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ĩ': 'i',
    'ī': 'i',
    'ĭ': 'i',
    'į': 'i',
    'ı': 'i',
    'ĳ': 'ij',
    'ĵ': 'j',
    'ķ': 'k',
    'ĺ': 'l',
    'ļ': 'l',
    'ľ': 'l',
    'ŀ': 'l',
    'ł': 'l',
    'ñ': 'n',
    'ń': 'n',
    'ņ': 'n',
    'ň': 'n',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ø': 'o',
    'ō': 'o',
    'ŏ': 'o',
    'ő': 'o',
    'œ': 'oe',
    'ŕ': 'r',
    'ŗ': 'r',
    'ř': 'r',
    'ś': 's',
    'ŝ': 's',
    'ş': 's',
    'š': 's',
    'ß': 'ss',
    'ţ': 't',
    'ť': 't',
    'ŧ': 't',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ũ': 'u',
    'ū': 'u',
    'ŭ': 'u',
    'ů': 'u',
    'ű': 'u',
    'ų': 'u',
    'ŵ': 'w',
    'ý': 'y',
    'ÿ': 'y',
    'ŷ': 'y',
    'ź': 'z',
    'ż': 'z',
    'ž': 'z',
    '’': "'",
    '‘': "'",
    'ʼ': "'",
    '–': '-',
    '—': '-',
  };

  /// Normalizes [input] to lowercase, strips accents/diacritics, and collapses
  /// whitespace while preserving single spaces between tokens.
  static String normalize(String input) {
    if (input.isEmpty) {
      return '';
    }
    final buffer = StringBuffer();
    var lastWasSpace = true;

    for (var i = 0; i < input.length; i++) {
      final codeUnit = input.codeUnitAt(i);
      // Skip Unicode combining diacritical marks (NFD decomposed accents).
      if (codeUnit >= 0x0300 && codeUnit <= 0x036F) {
        continue;
      }
      final lowerChar = input[i].toLowerCase();
      final folded = _foldingMap[lowerChar] ?? lowerChar;
      if (_isWhitespace(folded)) {
        if (!lastWasSpace) {
          buffer.write(' ');
          lastWasSpace = true;
        }
      } else {
        buffer.write(folded);
        lastWasSpace = false;
      }
    }

    return buffer.toString().trim();
  }

  /// Splits [query] into non-empty normalized search tokens.
  static List<String> tokenize(String query) {
    final normalized = normalize(query);
    if (normalized.isEmpty) {
      return const <String>[];
    }
    return normalized.split(' ').where((token) => token.isNotEmpty).toList();
  }

  /// Returns `true` when [haystack] contains [needle] ignoring case and accents.
  static bool containsNormalized(String haystack, String needle) {
    final normalizedNeedle = normalize(needle);
    if (normalizedNeedle.isEmpty) {
      return true;
    }
    return normalize(haystack).contains(normalizedNeedle);
  }

  /// Computes non-overlapping, sorted [TextMatchRange]s in [original] matching
  /// any token of [query], insensitive to case and accents.
  static List<TextMatchRange> findMatchRanges(String original, String query) {
    final tokens = tokenize(query);
    if (original.isEmpty || tokens.isEmpty) {
      return const <TextMatchRange>[];
    }

    // Build a normalized string alongside a map from each normalized index back
    // to `[origStart, origEnd)` in [original].
    final normChars = StringBuffer();
    final startMap = <int>[];
    final endMap = <int>[];

    var i = 0;
    while (i < original.length) {
      final codeUnit = original.codeUnitAt(i);
      if (codeUnit >= 0x0300 && codeUnit <= 0x036F) {
        // Attach combining diacritic to the previous character's end offset.
        if (endMap.isNotEmpty) {
          final prevEnd = endMap.last;
          for (var k = endMap.length - 1; k >= 0 && endMap[k] == prevEnd; k--) {
            endMap[k] = i + 1;
          }
        }
        i++;
        continue;
      }

      var charEnd = i + 1;
      // Consume any immediately following combining diacritical marks.
      while (charEnd < original.length &&
          original.codeUnitAt(charEnd) >= 0x0300 &&
          original.codeUnitAt(charEnd) <= 0x036F) {
        charEnd++;
      }

      final lowerChar = original[i].toLowerCase();
      final folded = _foldingMap[lowerChar] ?? lowerChar;
      for (var j = 0; j < folded.length; j++) {
        normChars.write(folded[j]);
        startMap.add(i);
        endMap.add(charEnd);
      }
      i = charEnd;
    }

    final normalizedOriginal = normChars.toString();
    if (normalizedOriginal.isEmpty) {
      return const <TextMatchRange>[];
    }

    final rawRanges = <TextMatchRange>[];
    for (final token in tokens) {
      var searchFrom = 0;
      while (searchFrom < normalizedOriginal.length) {
        final matchIdx = normalizedOriginal.indexOf(token, searchFrom);
        if (matchIdx < 0) {
          break;
        }
        final matchEndIdx = matchIdx + token.length - 1;
        rawRanges.add(TextMatchRange(startMap[matchIdx], endMap[matchEndIdx]));
        searchFrom = matchIdx + token.length;
      }
    }

    if (rawRanges.isEmpty) {
      return const <TextMatchRange>[];
    }

    rawRanges.sort((a, b) {
      final startCmp = a.start.compareTo(b.start);
      return startCmp != 0 ? startCmp : a.end.compareTo(b.end);
    });

    // Merge overlapping or adjacent ranges.
    final merged = <TextMatchRange>[rawRanges.first];
    for (var idx = 1; idx < rawRanges.length; idx++) {
      final current = rawRanges[idx];
      final last = merged.last;
      if (current.start <= last.end) {
        merged[merged.length - 1] = TextMatchRange(
          last.start,
          current.end > last.end ? current.end : last.end,
        );
      } else {
        merged.add(current);
      }
    }
    return merged;
  }

  static bool _isWhitespace(String ch) {
    return ch == ' ' ||
        ch == '\t' ||
        ch == '\n' ||
        ch == '\r' ||
        ch == '\u00A0';
  }
}
