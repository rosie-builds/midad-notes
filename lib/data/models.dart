import 'dart:convert';

import 'package:flutter/material.dart';

import '../ink/stroke.dart';

class Folder {
  const Folder({
    this.id,
    required this.name,
    this.parentId,
    this.color = const Color(0xFF2E3D5C),
    this.sort = 0,
    this.notebookCount = 0,
  });

  final int? id;
  final String name;
  final int? parentId;
  final Color color;
  final int sort;
  final int notebookCount;

  Folder copyWith({int? id, String? name, int? parentId, Color? color, int? sort, int? notebookCount}) {
    return Folder(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      color: color ?? this.color,
      sort: sort ?? this.sort,
      notebookCount: notebookCount ?? this.notebookCount,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'name': name,
        'parent_id': parentId,
        'color': color.toARGB32(),
        'sort': sort,
      };

  static Folder fromMap(Map<String, Object?> m) => Folder(
        id: m['id'] as int?,
        name: m['name'] as String? ?? '',
        parentId: m['parent_id'] as int?,
        color: Color(m['color'] as int? ?? 0xFF2E3D5C),
        sort: m['sort'] as int? ?? 0,
        notebookCount: (m['notebook_count'] as int?) ?? 0,
      );
}

class Notebook {
  const Notebook({
    this.id,
    required this.title,
    this.folderId,
    this.folderName,
    this.cover = const Color(0xFF2E3D5C),
    this.template = 'lined',
    this.kind = 'note',
    this.sourcePdf,
    this.pinned = false,
    required this.createdAt,
    required this.updatedAt,
    this.openedAt,
    this.pageCount = 0,
    this.tags = const <String>[],
  });

  final int? id;
  final String title;
  final int? folderId;
  final String? folderName;
  final Color cover;
  final String template;
  final String kind; // note | pdf
  final String? sourcePdf;
  final bool pinned;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? openedAt;
  final int pageCount;
  final List<String> tags;

  bool get isPdf => kind == 'pdf';

  Notebook copyWith({
    int? id,
    String? title,
    int? folderId,
    String? folderName,
    Color? cover,
    String? template,
    String? kind,
    String? sourcePdf,
    bool? pinned,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? openedAt,
    int? pageCount,
    List<String>? tags,
  }) {
    return Notebook(
      id: id ?? this.id,
      title: title ?? this.title,
      folderId: folderId ?? this.folderId,
      folderName: folderName ?? this.folderName,
      cover: cover ?? this.cover,
      template: template ?? this.template,
      kind: kind ?? this.kind,
      sourcePdf: sourcePdf ?? this.sourcePdf,
      pinned: pinned ?? this.pinned,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      openedAt: openedAt ?? this.openedAt,
      pageCount: pageCount ?? this.pageCount,
      tags: tags ?? this.tags,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'title': title,
        'folder_id': folderId,
        'cover_color': cover.toARGB32(),
        'template': template,
        'kind': kind,
        'source_pdf': sourcePdf,
        'pinned': pinned ? 1 : 0,
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
        'opened_at': openedAt?.millisecondsSinceEpoch,
      };

  static Notebook fromMap(Map<String, Object?> m) => Notebook(
        id: m['id'] as int?,
        title: m['title'] as String? ?? '',
        folderId: m['folder_id'] as int?,
        folderName: m['folder_name'] as String?,
        cover: Color(m['cover_color'] as int? ?? 0xFF2E3D5C),
        template: m['template'] as String? ?? 'lined',
        kind: m['kind'] as String? ?? 'note',
        sourcePdf: m['source_pdf'] as String?,
        pinned: (m['pinned'] as int? ?? 0) == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int? ?? 0),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(m['updated_at'] as int? ?? 0),
        openedAt: m['opened_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['opened_at'] as int),
        pageCount: m['page_count'] as int? ?? 0,
        tags: (m['tags'] as String?)?.isEmpty ?? true
            ? const <String>[]
            : (m['tags'] as String).split('\u0001'),
      );
}

class TextBlock {
  const TextBlock({
    required this.text,
    required this.x,
    required this.y,
    this.size = 26,
    this.color = const Color(0xFF1B1A17),
  });

  final String text;
  final double x;
  final double y;
  final double size;
  final Color color;

  Map<String, Object?> toJson() =>
      <String, Object?>{'t': text, 'x': x, 'y': y, 's': size, 'c': color.toARGB32()};

  static TextBlock fromJson(Map<String, Object?> j) => TextBlock(
        text: j['t'] as String? ?? '',
        x: (j['x'] as num?)?.toDouble() ?? 0,
        y: (j['y'] as num?)?.toDouble() ?? 0,
        size: (j['s'] as num?)?.toDouble() ?? 26,
        color: Color(j['c'] as int? ?? 0xFF1B1A17),
      );
}

class NotePage {
  const NotePage({
    this.id,
    required this.notebookId,
    required this.index,
    this.template = 'lined',
    this.bgImage,
    this.textBlocks = const <TextBlock>[],
    this.strokes = const <Stroke>[],
    this.strokeCount = 0,
  });

  final int? id;
  final int notebookId;
  final int index;
  final String template;
  final String? bgImage;
  final List<TextBlock> textBlocks;
  final List<Stroke> strokes;
  final int strokeCount;

  bool get isPdfPage => bgImage != null && bgImage!.isNotEmpty;

  NotePage copyWith({
    int? id,
    int? notebookId,
    int? index,
    String? template,
    String? bgImage,
    List<TextBlock>? textBlocks,
    List<Stroke>? strokes,
    int? strokeCount,
  }) {
    return NotePage(
      id: id ?? this.id,
      notebookId: notebookId ?? this.notebookId,
      index: index ?? this.index,
      template: template ?? this.template,
      bgImage: bgImage ?? this.bgImage,
      textBlocks: textBlocks ?? this.textBlocks,
      strokes: strokes ?? this.strokes,
      strokeCount: strokeCount ?? this.strokeCount,
    );
  }

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'notebook_id': notebookId,
        'idx': index,
        'template': template,
        'bg_image': bgImage,
        'text_blocks': jsonEncode(textBlocks.map((t) => t.toJson()).toList()),
      };

  static NotePage fromMap(Map<String, Object?> m) {
    final raw = m['text_blocks'] as String?;
    final blocks = <TextBlock>[];
    if (raw != null && raw.isNotEmpty) {
      final list = jsonDecode(raw);
      if (list is List) {
        for (final item in list) {
          if (item is Map) blocks.add(TextBlock.fromJson(item.cast<String, Object?>()));
        }
      }
    }
    return NotePage(
      id: m['id'] as int?,
      notebookId: m['notebook_id'] as int? ?? 0,
      index: m['idx'] as int? ?? 0,
      template: m['template'] as String? ?? 'lined',
      bgImage: m['bg_image'] as String?,
      textBlocks: blocks,
      strokeCount: m['stroke_count'] as int? ?? 0,
    );
  }
}

class Tag {
  const Tag({this.id, required this.name, this.color = const Color(0xFFB8452A), this.count = 0});
  final int? id;
  final String name;
  final Color color;
  final int count;

  Map<String, Object?> toMap() => <String, Object?>{
        if (id != null) 'id': id,
        'name': name,
        'color': color.toARGB32(),
      };

  static Tag fromMap(Map<String, Object?> m) => Tag(
        id: m['id'] as int?,
        name: m['name'] as String? ?? '',
        color: Color(m['color'] as int? ?? 0xFFB8452A),
        count: m['tag_count'] as int? ?? 0,
      );
}

class SearchHit {
  const SearchHit({required this.notebook, this.snippet});
  final Notebook notebook;
  final String? snippet;
}
