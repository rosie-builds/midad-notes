import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import '../ink/stroke.dart';
import 'models.dart';

const int kSchemaVersion = 1;

const String _schema = '''
CREATE TABLE folders(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  parent_id INTEGER,
  color INTEGER NOT NULL,
  sort INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE notebooks(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  folder_id INTEGER,
  cover_color INTEGER NOT NULL,
  template TEXT NOT NULL,
  kind TEXT NOT NULL,
  source_pdf TEXT,
  pinned INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  opened_at INTEGER
);
CREATE TABLE pages(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  notebook_id INTEGER NOT NULL REFERENCES notebooks(id) ON DELETE CASCADE,
  idx INTEGER NOT NULL,
  template TEXT NOT NULL,
  bg_image TEXT,
  text_blocks TEXT NOT NULL DEFAULT '[]'
);
CREATE TABLE strokes(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  page_id INTEGER NOT NULL REFERENCES pages(id) ON DELETE CASCADE,
  tool TEXT NOT NULL,
  color INTEGER NOT NULL,
  width REAL NOT NULL,
  opacity REAL NOT NULL,
  points TEXT NOT NULL
);
CREATE TABLE tags(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE,
  color INTEGER NOT NULL
);
CREATE TABLE notebook_tags(
  notebook_id INTEGER NOT NULL REFERENCES notebooks(id) ON DELETE CASCADE,
  tag_id INTEGER NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  PRIMARY KEY(notebook_id, tag_id)
);
CREATE TABLE settings(
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
CREATE INDEX idx_pages_notebook ON pages(notebook_id, idx);
CREATE INDEX idx_strokes_page ON strokes(page_id);
CREATE INDEX idx_notebooks_updated ON notebooks(updated_at DESC);
''';

class NotesRepository {
  NotesRepository(this._db);

  final Database _db;
  final Map<int, NotePage> _previewCache = <int, NotePage>{};

  Database get database => _db;

  static Future<NotesRepository> open({
    String? path,
    DatabaseFactory? factory,
    bool seed = true,
  }) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? '${await f.getDatabasesPath()}/midad.db';
    final db = await f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: kSchemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) async {
          for (final stmt in _schema.split(';')) {
            if (stmt.trim().isEmpty) continue;
            await db.execute(stmt);
          }
        },
      ),
    );
    final repo = NotesRepository(db);
    if (seed) {
      final count = Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM notebooks'),
          ) ??
          0;
      if (count == 0) await repo.seedDemoContent();
    }
    return repo;
  }

  Future<void> close() => _db.close();

  // ---------------------------------------------------------------- settings

  Future<String?> getSetting(String key) async {
    final rows = await _db.query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    await _db.insert(
      'settings',
      <String, Object?>{'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ----------------------------------------------------------------- folders

  Future<List<Folder>> folders() async {
    final rows = await _db.rawQuery('''
      SELECT f.*, (SELECT COUNT(*) FROM notebooks n WHERE n.folder_id = f.id) AS notebook_count
      FROM folders f ORDER BY f.sort ASC, f.name ASC
    ''');
    return rows.map(Folder.fromMap).toList();
  }

  Future<int> createFolder(String name,
      {Color color = const Color(0xFF2E3D5C), int? parentId}) {
    return _db.insert('folders', <String, Object?>{
      'name': name,
      'parent_id': parentId,
      'color': color.toARGB32(),
      'sort': DateTime.now().millisecondsSinceEpoch % 100000,
    });
  }

  Future<void> renameFolder(int id, String name) async {
    await _db.update('folders', {'name': name}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteFolder(int id) async {
    await _db.update('notebooks', {'folder_id': null}, where: 'folder_id = ?', whereArgs: [id]);
    await _db.delete('folders', where: 'id = ?', whereArgs: [id]);
  }

  // --------------------------------------------------------------- notebooks

  static const String _notebookSelect = '''
    SELECT n.*, f.name AS folder_name,
      (SELECT COUNT(*) FROM pages p WHERE p.notebook_id = n.id) AS page_count,
      (SELECT GROUP_CONCAT(t.name, char(1)) FROM notebook_tags nt
        JOIN tags t ON t.id = nt.tag_id WHERE nt.notebook_id = n.id) AS tags
    FROM notebooks n LEFT JOIN folders f ON f.id = n.folder_id
  ''';

  Future<List<Notebook>> notebooks({
    int? folderId,
    bool onlyPdf = false,
    bool onlyNotes = false,
    String? tag,
  }) async {
    final where = <String>[];
    final args = <Object?>[];
    if (folderId != null) {
      where.add('n.folder_id = ?');
      args.add(folderId);
    }
    if (onlyPdf) where.add("n.kind = 'pdf'");
    if (onlyNotes) where.add("n.kind = 'note'");
    if (tag != null) {
      where.add(
          'n.id IN (SELECT nt.notebook_id FROM notebook_tags nt JOIN tags t ON t.id = nt.tag_id WHERE t.name = ?)');
      args.add(tag);
    }
    final sql = '$_notebookSelect ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'} '
        'ORDER BY n.pinned DESC, n.updated_at DESC';
    final rows = await _db.rawQuery(sql, args);
    return rows.map(Notebook.fromMap).toList();
  }

  Future<Notebook?> notebook(int id) async {
    final rows = await _db.rawQuery('$_notebookSelect WHERE n.id = ?', [id]);
    return rows.isEmpty ? null : Notebook.fromMap(rows.first);
  }

  Future<Notebook?> lastOpened() async {
    final rows = await _db.rawQuery(
      '$_notebookSelect WHERE n.opened_at IS NOT NULL ORDER BY n.opened_at DESC LIMIT 1',
    );
    return rows.isEmpty ? null : Notebook.fromMap(rows.first);
  }

  Future<int> createNotebook({
    required String title,
    String template = 'lined',
    int? folderId,
    Color cover = const Color(0xFF2E3D5C),
    String kind = 'note',
    String? sourcePdf,
    int pageCount = 1,
    List<String> bgImages = const <String>[],
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await _db.insert('notebooks', <String, Object?>{
      'title': title,
      'folder_id': folderId,
      'cover_color': cover.toARGB32(),
      'template': template,
      'kind': kind,
      'source_pdf': sourcePdf,
      'pinned': 0,
      'created_at': now,
      'updated_at': now,
      'opened_at': now,
    });
    final count = bgImages.isNotEmpty ? bgImages.length : pageCount;
    for (var i = 0; i < count; i++) {
      await _db.insert('pages', <String, Object?>{
        'notebook_id': id,
        'idx': i,
        'template': template,
        'bg_image': i < bgImages.length ? bgImages[i] : null,
        'text_blocks': '[]',
      });
    }
    return id;
  }

  Future<void> updateNotebook(Notebook n) async {
    if (n.id == null) return;
    await _db.update(
      'notebooks',
      <String, Object?>{
        'title': n.title,
        'folder_id': n.folderId,
        'cover_color': n.cover.toARGB32(),
        'pinned': n.pinned ? 1 : 0,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [n.id],
    );
    _previewCache.remove(n.id);
  }

  Future<void> touchNotebook(int id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.update(
      'notebooks',
      {'opened_at': now, 'updated_at': now},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> bumpNotebook(int id) async {
    await _db.update(
      'notebooks',
      {'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteNotebook(int id) async {
    _previewCache.remove(id);
    // Explicit deletes: correct even when a platform build has foreign keys off.
    await _db.delete(
      'strokes',
      where: 'page_id IN (SELECT id FROM pages WHERE notebook_id = ?)',
      whereArgs: [id],
    );
    await _db.delete('pages', where: 'notebook_id = ?', whereArgs: [id]);
    await _db.delete('notebook_tags', where: 'notebook_id = ?', whereArgs: [id]);
    await _db.delete('notebooks', where: 'id = ?', whereArgs: [id]);
  }

  // ------------------------------------------------------------------- pages

  Future<List<NotePage>> pages(int notebookId) async {
    final rows = await _db.rawQuery('''
      SELECT p.*, (SELECT COUNT(*) FROM strokes s WHERE s.page_id = p.id) AS stroke_count
      FROM pages p WHERE p.notebook_id = ? ORDER BY p.idx ASC
    ''', [notebookId]);
    return rows.map(NotePage.fromMap).toList();
  }

  Future<NotePage?> page(int pageId) async {
    final rows = await _db.rawQuery('''
      SELECT p.*, (SELECT COUNT(*) FROM strokes s WHERE s.page_id = p.id) AS stroke_count
      FROM pages p WHERE p.id = ?
    ''', [pageId]);
    return rows.isEmpty ? null : NotePage.fromMap(rows.first);
  }

  Future<NotePage> addPage(int notebookId,
      {String template = 'lined', String? bgImage}) async {
    final maxIdx = Sqflite.firstIntValue(
          await _db.rawQuery('SELECT MAX(idx) FROM pages WHERE notebook_id = ?', [notebookId]),
        ) ??
        -1;
    final id = await _db.insert('pages', <String, Object?>{
      'notebook_id': notebookId,
      'idx': maxIdx + 1,
      'template': template,
      'bg_image': bgImage,
      'text_blocks': '[]',
    });
    await bumpNotebook(notebookId);
    return NotePage(
        id: id, notebookId: notebookId, index: maxIdx + 1, template: template, bgImage: bgImage);
  }

  Future<void> deletePage(int pageId) async {
    final rows = await _db.query('pages', where: 'id = ?', whereArgs: [pageId]);
    if (rows.isEmpty) return;
    final notebookId = rows.first['notebook_id'] as int;
    await _db.delete('strokes', where: 'page_id = ?', whereArgs: [pageId]);
    await _db.delete('pages', where: 'id = ?', whereArgs: [pageId]);
    final remaining = await _db.query('pages',
        where: 'notebook_id = ?', whereArgs: [notebookId], orderBy: 'idx ASC');
    for (var i = 0; i < remaining.length; i++) {
      await _db.update('pages', {'idx': i}, where: 'id = ?', whereArgs: [remaining[i]['id']]);
    }
    await bumpNotebook(notebookId);
  }

  Future<void> updatePageText(int pageId, List<TextBlock> blocks) async {
    final rows = await _db.query('pages', where: 'id = ?', whereArgs: [pageId]);
    if (rows.isEmpty) return;
    await _db.update(
      'pages',
      {'text_blocks': encodeTextBlocks(blocks)},
      where: 'id = ?',
      whereArgs: [pageId],
    );
    await bumpNotebook(rows.first['notebook_id'] as int);
  }

  // ----------------------------------------------------------------- strokes

  Future<List<Stroke>> strokes(int pageId) async {
    final rows = await _db.query('strokes',
        where: 'page_id = ?', whereArgs: [pageId], orderBy: 'id ASC');
    return rows.map(Stroke.fromMap).toList();
  }

  Future<Stroke> insertStroke(int pageId, Stroke stroke) async {
    final id = await _db.insert('strokes', stroke.toMap(pageId));
    return stroke.copyWith(id: id);
  }

  Future<void> deleteStroke(int strokeId) async {
    await _db.delete('strokes', where: 'id = ?', whereArgs: [strokeId]);
  }

  Future<void> clearPageStrokes(int pageId) async {
    await _db.delete('strokes', where: 'page_id = ?', whereArgs: [pageId]);
  }

  // -------------------------------------------------------------------- tags

  Future<List<Tag>> tags() async {
    final rows = await _db.rawQuery('''
      SELECT t.*, (SELECT COUNT(*) FROM notebook_tags nt WHERE nt.tag_id = t.id) AS tag_count
      FROM tags t ORDER BY tag_count DESC, t.name ASC
    ''');
    return rows.map(Tag.fromMap).toList();
  }

  Future<int> ensureTag(String name, {Color color = const Color(0xFFB8452A)}) async {
    final existing = await _db.query('tags', where: 'name = ?', whereArgs: [name]);
    if (existing.isNotEmpty) return existing.first['id'] as int;
    return _db.insert('tags', {'name': name, 'color': color.toARGB32()});
  }

  Future<void> setNotebookTags(int notebookId, List<String> names) async {
    await _db.delete('notebook_tags', where: 'notebook_id = ?', whereArgs: [notebookId]);
    for (final name in names) {
      final trimmed = name.trim();
      if (trimmed.isEmpty) continue;
      final tagId = await ensureTag(trimmed);
      await _db.insert(
        'notebook_tags',
        {'notebook_id': notebookId, 'tag_id': tagId},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    _previewCache.remove(notebookId);
  }

  // ------------------------------------------------------------------ search

  Future<List<SearchHit>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return <SearchHit>[];
    final like = '%$q%';
    final rows = await _db.rawQuery('''
      $_notebookSelect
      WHERE n.title LIKE ? OR f.name LIKE ?
        OR n.id IN (SELECT nt.notebook_id FROM notebook_tags nt JOIN tags t ON t.id = nt.tag_id WHERE t.name LIKE ?)
        OR n.id IN (SELECT p.notebook_id FROM pages p WHERE p.text_blocks LIKE ?)
      ORDER BY n.updated_at DESC
    ''', [like, like, like, like]);
    final hits = <SearchHit>[];
    for (final row in rows) {
      final notebook = Notebook.fromMap(row);
      String? snippet;
      final textRows = await _db.rawQuery(
        "SELECT text_blocks FROM pages WHERE notebook_id = ? AND text_blocks LIKE ? LIMIT 1",
        [notebook.id, like],
      );
      if (textRows.isNotEmpty) {
        final raw = textRows.first['text_blocks'] as String? ?? '[]';
        final idx = raw.toLowerCase().indexOf(q.toLowerCase());
        if (idx >= 0) {
          final from = math.max(0, idx - 20);
          snippet = raw
              .substring(from, math.min(raw.length, idx + q.length + 30))
              .replaceAll(RegExp(r'[\[\]{}"]'), ' ')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim();
        }
      }
      hits.add(SearchHit(notebook: notebook, snippet: snippet));
    }
    return hits;
  }

  /// First page of a notebook, with ink, for library thumbnails.
  Future<NotePage?> firstPageWithInk(int notebookId) async {
    final cached = _previewCache[notebookId];
    if (cached != null) return cached;
    final rows = await _db.query(
      'pages',
      where: 'notebook_id = ?',
      whereArgs: [notebookId],
      orderBy: 'idx ASC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final page = NotePage.fromMap(rows.first);
    final ink = await strokes(page.id!);
    final full = page.copyWith(strokes: ink, strokeCount: ink.length);
    _previewCache[notebookId] = full;
    return full;
  }

  void invalidatePreviews() => _previewCache.clear();

  // -------------------------------------------------------------------- seed

  /// Sample content so the library is not empty on first run.
  Future<void> seedDemoContent() async {
    final now = DateTime.now();
    final studyFolder = await createFolder('دراسة', color: const Color(0xFF3D5A46));
    final workFolder = await createFolder('شغل', color: const Color(0xFF2E3D5C));

    final bio = await createNotebook(
      title: 'محاضرة الأحياء — الخلية',
      template: 'lined',
      folderId: studyFolder,
      cover: const Color(0xFF3D5A46),
      pageCount: 3,
    );
    await setNotebookTags(bio, ['أحياء', 'امتحان']);
    await _seedPage(bio, 0, _biologyTitle(), _biologyBody(), highlightLine: 3);

    final ideas = await createNotebook(
      title: 'أفكار التطبيقات',
      template: 'dotted',
      folderId: workFolder,
      cover: const Color(0xFF2E3D5C),
      pageCount: 2,
    );
    await setNotebookTags(ideas, ['أفكار']);
    await _seedPage(ideas, 0, _ideasTitle(), _ideasBody(), highlightLine: 1);

    final plan = await createNotebook(
      title: 'خطة الأسبوع',
      template: 'grid',
      cover: const Color(0xFF9A7328),
      pageCount: 1,
    );
    await _seedPage(plan, 0, _planTitle(), _planBody(), highlightLine: 0);

    Future<void> backdate(int id, int minutesAgo) async {
      final ms = now.subtract(Duration(minutes: minutesAgo)).millisecondsSinceEpoch;
      await _db.update('notebooks', {'updated_at': ms}, where: 'id = ?', whereArgs: [id]);
    }

    await backdate(bio, 60 * 26);
    await backdate(ideas, 60 * 3);
    await backdate(plan, 60 * 49);
    await _db.update(
      'notebooks',
      {'opened_at': now.subtract(const Duration(hours: 3)).millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [ideas],
    );
    _previewCache.clear();
  }

  Future<void> _seedPage(
    int notebookId,
    int pageIdx,
    List<List<InkPoint>> titleStrokes,
    List<List<InkPoint>> bodyStrokes, {
    int? highlightLine,
  }) async {
    final pages = await this.pages(notebookId);
    if (pageIdx >= pages.length) return;
    final pageId = pages[pageIdx].id!;
    for (final s in titleStrokes) {
      await insertStroke(
        pageId,
        Stroke(tool: 'pen', color: const Color(0xFF1B1A17), width: 5.5, opacity: 1, points: s),
      );
    }
    for (var i = 0; i < bodyStrokes.length; i++) {
      await insertStroke(
        pageId,
        Stroke(
            tool: 'pen',
            color: const Color(0xFF2E3D5C),
            width: 3.2,
            opacity: 1,
            points: bodyStrokes[i]),
      );
      if (highlightLine == i) {
        final line = bodyStrokes[i];
        await insertStroke(
          pageId,
          Stroke(
            tool: 'highlighter',
            color: const Color(0xFFC2762A),
            width: 26,
            opacity: 0.38,
            points: <InkPoint>[
              InkPoint(line.first.x - 6, line.first.y + 4, 0.6),
              InkPoint(line.last.x + 6, line.last.y + 4, 0.6),
            ],
          ),
        );
      }
    }
  }
}

/// Minimal JSON encoding for text blocks (keeps the dependency surface small).
String encodeTextBlocks(List<TextBlock> blocks) {
  if (blocks.isEmpty) return '[]';
  final items = blocks.map((b) {
    final text = b.text
        .replaceAll(r'\', r'\\')
        .replaceAll('"', r'\"')
        .replaceAll('\n', r'\n');
    return '{"t":"$text","x":${b.x.toStringAsFixed(1)},"y":${b.y.toStringAsFixed(1)},'
        '"s":${b.size.toStringAsFixed(1)},"c":${b.color.toARGB32()}}';
  }).join(',');
  return '[$items]';
}

// ------------------------------------------------------------ demo handwriting

const double _left = 96;
const double _lineGap = 62;

List<InkPoint> _word(double x, double y, double w, {double h = 26, int seed = 1}) {
  final rnd = math.Random(seed);
  final pts = <InkPoint>[];
  final steps = math.max(6, (w / 5).round());
  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final px = x + w * t;
    final py = y +
        math.sin(t * math.pi * 2.2 + seed) * (h * 0.16) -
        (t > 0.15 && t < 0.85 ? h * 0.35 : 0);
    pts.add(InkPoint(px, py, 0.35 + 0.6 * rnd.nextDouble()));
  }
  return pts;
}

List<List<InkPoint>> _line(double y, double from, double to, {int seed = 1, double h = 26}) {
  final out = <List<InkPoint>>[];
  var x = from;
  var i = 0;
  final rnd = math.Random(seed);
  while (x < to - 20) {
    final w = 34 + rnd.nextDouble() * 54;
    final span = math.min(w, to - x);
    out.add(_word(x, y, span, h: h, seed: seed + i));
    x += span + 16;
    i++;
  }
  return out;
}

List<List<InkPoint>> _biologyTitle() => _line(150, 120, 640, seed: 3, h: 40);
List<List<InkPoint>> _biologyBody() => <List<InkPoint>>[
      ..._line(150 + _lineGap * 2.2, _left, 720, seed: 11),
      ..._line(150 + _lineGap * 3.2, _left, 800, seed: 12),
      ..._line(150 + _lineGap * 4.2, _left, 760, seed: 13),
      ..._line(150 + _lineGap * 5.2, _left, 690, seed: 14),
      ..._line(150 + _lineGap * 7.0, _left, 740, seed: 15),
      ..._line(150 + _lineGap * 8.0, _left, 700, seed: 16),
    ];

List<List<InkPoint>> _ideasTitle() => _line(160, 140, 600, seed: 21, h: 38);
List<List<InkPoint>> _ideasBody() => <List<InkPoint>>[
      ..._line(160 + _lineGap * 2.4, _left, 760, seed: 22),
      ..._line(160 + _lineGap * 3.4, _left, 640, seed: 23),
      ..._line(160 + _lineGap * 5.2, _left, 800, seed: 24),
      ..._line(160 + _lineGap * 6.2, _left, 720, seed: 25),
      ..._line(160 + _lineGap * 7.2, _left, 560, seed: 26),
    ];

List<List<InkPoint>> _planTitle() => _line(150, 120, 560, seed: 31, h: 36);
List<List<InkPoint>> _planBody() => <List<InkPoint>>[
      ..._line(150 + _lineGap * 2.6, _left, 700, seed: 32),
      ..._line(150 + _lineGap * 3.6, _left, 660, seed: 33),
      ..._line(150 + _lineGap * 4.6, _left, 740, seed: 34),
      ..._line(150 + _lineGap * 5.6, _left, 620, seed: 35),
      ..._line(150 + _lineGap * 7.4, _left, 700, seed: 36),
    ];
