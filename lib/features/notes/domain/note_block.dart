// SPDX-License-Identifier: EUPL-1.2

import 'dart:convert';

/// Inline formatted text run inside a [ParagraphBlock].
final class TextSpanRun {
  const TextSpanRun({
    required this.text,
    this.bold = false,
    this.italic = false,
    this.underline = false,
  });

  final String text;
  final bool bold;
  final bool italic;
  final bool underline;

  TextSpanRun copyWith({
    String? text,
    bool? bold,
    bool? italic,
    bool? underline,
  }) {
    return TextSpanRun(
      text: text ?? this.text,
      bold: bold ?? this.bold,
      italic: italic ?? this.italic,
      underline: underline ?? this.underline,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'text': text,
      if (bold) 'bold': true,
      if (italic) 'italic': true,
      if (underline) 'underline': true,
    };
  }

  static TextSpanRun? tryFromJson(Object? raw) {
    if (raw is String) {
      return TextSpanRun(text: raw);
    }
    if (raw is! Map) {
      return null;
    }
    final rawText = raw['text'];
    final text = rawText is String ? rawText : (rawText?.toString() ?? '');
    return TextSpanRun(
      text: text,
      bold: raw['bold'] == true,
      italic: raw['italic'] == true,
      underline: raw['underline'] == true,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TextSpanRun &&
            other.text == text &&
            other.bold == bold &&
            other.italic == italic &&
            other.underline == underline;
  }

  @override
  int get hashCode => Object.hash(text, bold, italic, underline);
}

/// Interactive checklist entry inside a [ChecklistBlock].
final class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.text,
    this.isChecked = false,
  });

  final String id;
  final String text;
  final bool isChecked;

  ChecklistItem copyWith({String? id, String? text, bool? isChecked}) {
    return ChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      isChecked: isChecked ?? this.isChecked,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{'id': id, 'text': text, 'isChecked': isChecked};
  }

  static ChecklistItem? tryFromJson(Object? raw, {required String fallbackId}) {
    if (raw is String) {
      return ChecklistItem(id: fallbackId, text: raw);
    }
    if (raw is! Map) {
      return null;
    }
    final rawId = raw['id'];
    final id = rawId is String && rawId.trim().isNotEmpty
        ? rawId.trim()
        : fallbackId;
    final rawText = raw['text'];
    final text = rawText is String ? rawText : (rawText?.toString() ?? '');
    final checked = raw['isChecked'] == true || raw['checked'] == true;
    return ChecklistItem(id: id, text: text, isChecked: checked);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ChecklistItem &&
            other.id == id &&
            other.text == text &&
            other.isChecked == isChecked;
  }

  @override
  int get hashCode => Object.hash(id, text, isChecked);
}

/// Structured rich-note content block (`08-SPEC-NOTES.md` section 2.1).
sealed class NoteBlock {
  const NoteBlock({required this.id});

  final String id;

  Map<String, Object?> toJson();

  /// Plain-text representation of this block.
  String toPlainText();

  /// Markdown representation of this block.
  String toMarkdown();
}

/// Heading block (`H1` or `H2`).
final class HeadingBlock extends NoteBlock {
  const HeadingBlock({
    required super.id,
    required this.level,
    required this.text,
  }) : assert(level == 1 || level == 2);

  final int level;
  final String text;

  HeadingBlock copyWith({String? id, int? level, String? text}) {
    return HeadingBlock(
      id: id ?? this.id,
      level: level ?? this.level,
      text: text ?? this.text,
    );
  }

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'type': 'heading',
      'id': id,
      'level': level,
      'text': text,
    };
  }

  @override
  String toPlainText() => text;

  @override
  String toMarkdown() {
    final prefix = level == 1 ? '#' : '##';
    return '$prefix $text';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HeadingBlock &&
            other.id == id &&
            other.level == level &&
            other.text == text;
  }

  @override
  int get hashCode => Object.hash(id, level, text);
}

/// Rich paragraph block composed of styled [TextSpanRun]s.
final class ParagraphBlock extends NoteBlock {
  const ParagraphBlock({required super.id, required this.spans});

  factory ParagraphBlock.plain({
    required String id,
    String text = '',
    bool bold = false,
    bool italic = false,
    bool underline = false,
  }) {
    return ParagraphBlock(
      id: id,
      spans: <TextSpanRun>[
        TextSpanRun(
          text: text,
          bold: bold,
          italic: italic,
          underline: underline,
        ),
      ],
    );
  }

  final List<TextSpanRun> spans;

  String get plainText => spans.map((s) => s.text).join();

  bool get isBold => spans.isNotEmpty && spans.every((s) => s.bold);
  bool get isItalic => spans.isNotEmpty && spans.every((s) => s.italic);
  bool get isUnderline => spans.isNotEmpty && spans.every((s) => s.underline);

  ParagraphBlock copyWith({String? id, List<TextSpanRun>? spans}) {
    return ParagraphBlock(id: id ?? this.id, spans: spans ?? this.spans);
  }

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'type': 'paragraph',
      'id': id,
      'spans': spans.map((s) => s.toJson()).toList(),
    };
  }

  @override
  String toPlainText() => plainText;

  @override
  String toMarkdown() {
    final buffer = StringBuffer();
    for (final span in spans) {
      if (span.text.isEmpty) {
        continue;
      }
      var formatted = span.text;
      if (span.bold && span.italic) {
        formatted = '***$formatted***';
      } else if (span.bold) {
        formatted = '**$formatted**';
      } else if (span.italic) {
        formatted = '*$formatted*';
      }
      if (span.underline) {
        formatted = '<u>$formatted</u>';
      }
      buffer.write(formatted);
    }
    return buffer.toString();
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ParagraphBlock &&
            other.id == id &&
            _listEquals(other.spans, spans);
  }

  @override
  int get hashCode => Object.hash(id, Object.hashAll(spans));
}

/// Unordered bullet list block.
final class BulletListBlock extends NoteBlock {
  const BulletListBlock({required super.id, required this.items});

  final List<String> items;

  BulletListBlock copyWith({String? id, List<String>? items}) {
    return BulletListBlock(id: id ?? this.id, items: items ?? this.items);
  }

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{'type': 'bullet_list', 'id': id, 'items': items};
  }

  @override
  String toPlainText() {
    return items
        .where((item) => item.trim().isNotEmpty)
        .map((item) => '• $item')
        .join('\n');
  }

  @override
  String toMarkdown() {
    return items.map((item) => '- $item').join('\n');
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is BulletListBlock &&
            other.id == id &&
            _listEquals(other.items, items);
  }

  @override
  int get hashCode => Object.hash(id, Object.hashAll(items));
}

/// Ordered numbered list block.
final class NumberedListBlock extends NoteBlock {
  const NumberedListBlock({required super.id, required this.items});

  final List<String> items;

  NumberedListBlock copyWith({String? id, List<String>? items}) {
    return NumberedListBlock(id: id ?? this.id, items: items ?? this.items);
  }

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{'type': 'numbered_list', 'id': id, 'items': items};
  }

  @override
  String toPlainText() {
    final lines = <String>[];
    var idx = 1;
    for (final item in items) {
      if (item.trim().isNotEmpty) {
        lines.add('$idx. $item');
        idx++;
      }
    }
    return lines.join('\n');
  }

  @override
  String toMarkdown() {
    final lines = <String>[];
    for (var i = 0; i < items.length; i++) {
      lines.add('${i + 1}. ${items[i]}');
    }
    return lines.join('\n');
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NumberedListBlock &&
            other.id == id &&
            _listEquals(other.items, items);
  }

  @override
  int get hashCode => Object.hash(id, Object.hashAll(items));
}

/// Interactive checklist block (`[{id, text, isChecked}]`).
final class ChecklistBlock extends NoteBlock {
  const ChecklistBlock({required super.id, required this.items});

  final List<ChecklistItem> items;

  ChecklistBlock copyWith({String? id, List<ChecklistItem>? items}) {
    return ChecklistBlock(id: id ?? this.id, items: items ?? this.items);
  }

  @override
  Map<String, Object?> toJson() {
    return <String, Object?>{
      'type': 'checklist',
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }

  @override
  String toPlainText() {
    return items
        .where((item) => item.text.trim().isNotEmpty)
        .map((item) => '${item.isChecked ? '[x]' : '[ ]'} ${item.text}')
        .join('\n');
  }

  @override
  String toMarkdown() {
    return items
        .map((item) => '- [${item.isChecked ? 'x' : ' '}] ${item.text}')
        .join('\n');
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ChecklistBlock &&
            other.id == id &&
            _listEquals(other.items, items);
  }

  @override
  int get hashCode => Object.hash(id, Object.hashAll(items));
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) {
    return true;
  }
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

/// Defensive JSON codec, plain-text extractor, checklist extractor, and Markdown
/// exporter for rich note documents (`08-SPEC-NOTES.md` section 2.1).
abstract final class NoteDocumentCodec {
  /// Serializes [blocks] into a compact JSON string stored in `notes.content_json`.
  static String encode(List<NoteBlock> blocks) {
    return jsonEncode(blocks.map((block) => block.toJson()).toList());
  }

  /// Defensively decodes [rawJson] into a typed `List<NoteBlock>`.
  ///
  /// Corrupted JSON, unexpected shapes, or unknown block types never throw:
  /// they degrade gracefully into a [ParagraphBlock] preserving readable text.
  static List<NoteBlock> decode(String rawJson, {String? fallbackPlainText}) {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      return _fallbackBlocks(fallbackPlainText);
    }

    try {
      final decoded = jsonDecode(trimmed);
      final List<Object?>? rawList;
      if (decoded is List<Object?>) {
        rawList = decoded;
      } else if (decoded is Map && decoded['blocks'] is List<Object?>) {
        rawList = decoded['blocks'] as List<Object?>;
      } else {
        return _fallbackBlocks(fallbackPlainText ?? trimmed);
      }

      final blocks = <NoteBlock>[];
      for (var i = 0; i < rawList.length; i++) {
        final parsed = _tryDecodeBlock(rawList[i], index: i);
        if (parsed != null) {
          blocks.add(parsed);
        }
      }
      if (blocks.isEmpty) {
        return _fallbackBlocks(fallbackPlainText);
      }
      return blocks;
    } catch (_) {
      return _fallbackBlocks(fallbackPlainText ?? trimmed);
    }
  }

  /// Extracts a clean multi-line plain-text summary for previews and full-text search.
  static String extractPlainText(List<NoteBlock> blocks) {
    final segments = <String>[];
    for (final block in blocks) {
      final text = block.toPlainText().trim();
      if (text.isNotEmpty) {
        segments.add(text);
      }
    }
    return segments.join('\n');
  }

  /// Extracts all non-empty [ChecklistItem]s across every [ChecklistBlock].
  static List<ChecklistItem> extractChecklistItems(List<NoteBlock> blocks) {
    final results = <ChecklistItem>[];
    for (final block in blocks) {
      if (block is ChecklistBlock) {
        for (final item in block.items) {
          if (item.text.trim().isNotEmpty) {
            results.add(item);
          }
        }
      }
    }
    return results;
  }

  /// Extracts plain text from non-checklist blocks (useful when converting a
  /// note with checklists into a task description + subtasks).
  static String extractNonChecklistPlainText(List<NoteBlock> blocks) {
    final segments = <String>[];
    for (final block in blocks) {
      if (block is ChecklistBlock) {
        continue;
      }
      final text = block.toPlainText().trim();
      if (text.isNotEmpty) {
        segments.add(text);
      }
    }
    return segments.join('\n');
  }

  /// Exports a note's title and rich blocks as standard Markdown.
  static String toMarkdown({
    required String title,
    required List<NoteBlock> blocks,
  }) {
    final parts = <String>[];
    final cleanTitle = title.trim();
    if (cleanTitle.isNotEmpty) {
      parts.add('# $cleanTitle');
    }
    for (final block in blocks) {
      final md = block.toMarkdown().trimRight();
      if (md.trim().isNotEmpty) {
        parts.add(md);
      }
    }
    return parts.join('\n\n');
  }

  static List<NoteBlock> _fallbackBlocks(String? text) {
    final clean = text?.trim() ?? '';
    if (clean.isEmpty) {
      return const <NoteBlock>[];
    }
    return <NoteBlock>[ParagraphBlock.plain(id: 'fallback-0', text: clean)];
  }

  static NoteBlock? _tryDecodeBlock(Object? raw, {required int index}) {
    final defaultId = 'block-$index';
    if (raw is String) {
      return ParagraphBlock.plain(id: defaultId, text: raw);
    }
    if (raw is! Map) {
      return null;
    }

    final rawId = raw['id'];
    final id = rawId is String && rawId.trim().isNotEmpty
        ? rawId.trim()
        : defaultId;
    final type = (raw['type']?.toString() ?? '').trim().toLowerCase();

    switch (type) {
      case 'heading':
      case 'h1':
      case 'h2':
        final rawLevel = raw['level'];
        var level = rawLevel is int ? rawLevel : (type == 'h2' ? 2 : 1);
        level = level.clamp(1, 2);
        final text = raw['text']?.toString() ?? '';
        return HeadingBlock(id: id, level: level, text: text);

      case 'paragraph':
        final rawSpans = raw['spans'];
        final spans = <TextSpanRun>[];
        if (rawSpans is List) {
          for (final item in rawSpans) {
            final parsed = TextSpanRun.tryFromJson(item);
            if (parsed != null) {
              spans.add(parsed);
            }
          }
        } else if (raw['text'] != null) {
          spans.add(TextSpanRun(text: raw['text'].toString()));
        }
        return ParagraphBlock(
          id: id,
          spans: spans.isEmpty
              ? const <TextSpanRun>[TextSpanRun(text: '')]
              : spans,
        );

      case 'bullet_list':
      case 'bullet':
        final items = _decodeStringList(raw['items']);
        return BulletListBlock(id: id, items: items);

      case 'numbered_list':
      case 'numbered':
        final items = _decodeStringList(raw['items']);
        return NumberedListBlock(id: id, items: items);

      case 'checklist':
        final rawItems = raw['items'];
        final items = <ChecklistItem>[];
        if (rawItems is List) {
          for (var j = 0; j < rawItems.length; j++) {
            final parsed = ChecklistItem.tryFromJson(
              rawItems[j],
              fallbackId: '$id-item-$j',
            );
            if (parsed != null) {
              items.add(parsed);
            }
          }
        }
        return ChecklistBlock(id: id, items: items);

      default:
        // Unknown block type: salvage text field if present.
        final fallbackText = raw['text']?.toString();
        if (fallbackText != null && fallbackText.isNotEmpty) {
          return ParagraphBlock.plain(id: id, text: fallbackText);
        }
        return null;
    }
  }

  static List<String> _decodeStringList(Object? raw) {
    if (raw is! List) {
      return const <String>[];
    }
    return raw.map((e) => e?.toString() ?? '').toList();
  }
}
