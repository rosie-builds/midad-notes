import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../app.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../data/models.dart';
import '../ink/stroke.dart';
import '../pdf/pdf_service.dart';
import 'editor_canvas.dart';
import 'notebook_details_sheet.dart';
import 'pen_sheet.dart';
import 'widgets/midad_widgets.dart';
import 'widgets/page_view_widget.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.repo, required this.notebookId});

  final NotesRepository repo;
  final int notebookId;

  @override
  State<EditorScreen> createState() => EditorScreenState();
}

class EditorScreenState extends State<EditorScreen> {
  Notebook? _notebook;
  List<NotePage> _pages = <NotePage>[];
  int _index = 0;
  List<Stroke> _strokes = <Stroke>[];
  final List<_Edit> _undo = <_Edit>[];
  final List<_Edit> _redo = <_Edit>[];
  PenState _pen = const PenState();
  ui.Image? _bg;
  bool _loading = true;
  bool _busy = false;
  final GlobalKey<InkSurfaceState> _surfaceKey = GlobalKey<InkSurfaceState>();

  NotePage? get _page => _index < _pages.length ? _pages[_index] : null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notebook = await widget.repo.notebook(widget.notebookId);
    final pages = await widget.repo.pages(widget.notebookId);
    if (notebook == null || pages.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final index = _index.clamp(0, pages.length - 1);
    final strokes = await widget.repo.strokes(pages[index].id!);
    final bg = await PageImageCache.load(pages[index].bgImage);
    if (!mounted) return;
    setState(() {
      _notebook = notebook;
      _pages = pages;
      _index = index;
      _strokes = strokes;
      _bg = bg;
      _loading = false;
      _undo.clear();
      _redo.clear();
    });
  }

  Future<void> _openPage(int index) async {
    if (index == _index || index < 0 || index >= _pages.length) return;
    final page = _pages[index];
    final strokes = await widget.repo.strokes(page.id!);
    final bg = await PageImageCache.load(page.bgImage);
    if (!mounted) return;
    setState(() {
      _index = index;
      _strokes = strokes;
      _bg = bg;
      _undo.clear();
      _redo.clear();
    });
  }

  // ------------------------------------------------------------------- edits

  Future<void> _onStrokeEnd(Stroke stroke) async {
    final page = _page;
    if (page?.id == null) return;
    final saved = await widget.repo.insertStroke(page!.id!, stroke);
    await widget.repo.bumpNotebook(widget.notebookId);
    if (!mounted) return;
    setState(() {
      _strokes = <Stroke>[..._strokes, saved];
      _undo.add(_Edit.add(saved));
      _redo.clear();
    });
  }

  Future<void> _onErase(Stroke stroke) async {
    final index = _strokes.indexOf(stroke);
    if (index < 0) return;
    setState(() {
      _strokes = <Stroke>[..._strokes]..removeAt(index);
      _undo.add(_Edit.erase(stroke, index));
      _redo.clear();
    });
    if (stroke.id != null) await widget.repo.deleteStroke(stroke.id!);
  }

  Future<void> _undoEdit() async {
    if (_undo.isEmpty) {
      _snack(context.l.undoEmpty);
      return;
    }
    final edit = _undo.removeLast();
    final page = _page;
    if (page?.id == null) return;
    if (edit.isAdd) {
      setState(() => _strokes = <Stroke>[..._strokes]..remove(edit.stroke));
      if (edit.stroke.id != null) await widget.repo.deleteStroke(edit.stroke.id!);
    } else {
      final restored = await widget.repo.insertStroke(page!.id!, edit.stroke.copyWith(id: null));
      edit.stroke = restored;
      setState(() {
        final list = <Stroke>[..._strokes];
        list.insert(edit.index.clamp(0, list.length), restored);
        _strokes = list;
      });
    }
    _redo.add(edit);
    if (mounted) setState(() {});
  }

  Future<void> _redoEdit() async {
    if (_redo.isEmpty) return;
    final edit = _redo.removeLast();
    final page = _page;
    if (page?.id == null) return;
    if (edit.isAdd) {
      final restored = await widget.repo.insertStroke(page!.id!, edit.stroke.copyWith(id: null));
      edit.stroke = restored;
      setState(() => _strokes = <Stroke>[..._strokes, restored]);
    } else {
      setState(() => _strokes = <Stroke>[..._strokes]..remove(edit.stroke));
      if (edit.stroke.id != null) await widget.repo.deleteStroke(edit.stroke.id!);
    }
    _undo.add(edit);
    if (mounted) setState(() {});
  }

  Future<void> _addPage() async {
    await widget.repo.addPage(widget.notebookId, template: _notebook?.template ?? 'lined');
    final pages = await widget.repo.pages(widget.notebookId);
    if (!mounted) return;
    setState(() => _pages = pages);
    await _openPage(pages.length - 1);
  }

  Future<void> _deletePage() async {
    final l = context.l;
    final page = _page;
    if (page?.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: MidadPalette.of(context).surface,
        title: Text(l.deletePage),
        content: Text(l.deletePageBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.repo.deletePage(page!.id!);
    final pages = await widget.repo.pages(widget.notebookId);
    if (!mounted) return;
    setState(() {
      _pages = pages;
      _index = 0;
    });
    if (pages.isNotEmpty) await _openPage(0);
  }

  // -------------------------------------------------------------------- text

  Future<void> _onTextTap(Offset pagePoint) async {
    final page = _page;
    if (page?.id == null) return;
    TextBlock? existing;
    for (final block in page!.textBlocks) {
      if (_blockRect(block).contains(pagePoint)) {
        existing = block;
        break;
      }
    }
    final controller = TextEditingController(text: existing?.text ?? '');
    final l = context.l;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: MidadPalette.of(context).surface,
        title: Text(existing == null ? l.quickNote : l.drawing),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          minLines: 1,
          decoration: InputDecoration(hintText: l.titleLabel),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    final blocks = <TextBlock>[...page.textBlocks];
    if (existing != null) {
      final i = blocks.indexOf(existing);
      if (result.trim().isEmpty) {
        blocks.removeAt(i);
      } else {
        blocks[i] = TextBlock(
          text: result,
          x: existing.x,
          y: existing.y,
          size: existing.size,
          color: existing.color,
        );
      }
    } else if (result.trim().isNotEmpty) {
      blocks.add(TextBlock(
        text: result,
        x: pagePoint.dx.clamp(40, 400),
        y: pagePoint.dy.clamp(40, 1100),
        color: _pen.ink,
      ));
    }
    await widget.repo.updatePageText(page.id!, blocks);
    if (!mounted) return;
    setState(() {
      _pages = <NotePage>[..._pages];
      _pages[_index] = page.copyWith(textBlocks: blocks);
    });
  }

  Rect _blockRect(TextBlock block) {
    final painter = TextPainter(
      text: TextSpan(
        text: block.text,
        style: TextStyle(fontSize: block.size, height: 1.45),
      ),
      textDirection: TextDirection.rtl,
    )..layout(maxWidth: 900 - block.x - 40);
    return Rect.fromLTWH(block.x, block.y, painter.width + 16, painter.height);
  }

  // ------------------------------------------------------------------ export

  Future<void> _export({required bool pdf}) async {
    final l = context.l;
    final palette = MidadPalette.of(context);
    final notebook = _notebook;
    if (notebook == null) return;
    setState(() => _busy = true);
    try {
      if (pdf) {
        final all = <NotePage>[];
        for (var i = 0; i < _pages.length; i++) {
          final page = _pages[i];
          final strokes = i == _index ? _strokes : await widget.repo.strokes(page.id!);
          all.add(page.copyWith(strokes: strokes));
        }
        final bytes = await exportNotebookPdf(
          all,
          palette,
          title: notebook.title,
          bgLoader: (page) => PageImageCache.load(page.bgImage),
        );
        await FilePicker.saveFile(
          fileName: '${_safeName(notebook.title)}.pdf',
          bytes: bytes,
          mimeType: 'application/pdf',
        );
      } else {
        final page = _page;
        if (page == null) return;
        final bytes = await renderPagePng(
          page.copyWith(strokes: _strokes),
          palette,
          scale: 2,
          bg: _bg,
        );
        await FilePicker.saveFile(
          fileName: '${_safeName(notebook.title)}-${_index + 1}.png',
          bytes: bytes,
          mimeType: 'image/png',
        );
      }
      if (mounted) _snack(l.exported);
    } catch (error) {
      if (mounted) _snack('${l.exportFailed}: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _safeName(String title) {
    final cleaned = title.replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ').trim();
    return cleaned.isEmpty ? 'midad' : cleaned;
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _renameNotebook() async {
    final l = context.l;
    final controller = TextEditingController(text: _notebook?.title ?? '');
    final title = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: MidadPalette.of(context).surface,
        title: Text(l.titleLabel),
        content: TextField(controller: controller, autofocus: true),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l.cancel)),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(l.save),
          ),
        ],
      ),
    );
    controller.dispose();
    final notebook = _notebook;
    if (title == null || notebook == null) return;
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    await widget.repo.updateNotebook(notebook.copyWith(title: trimmed));
    await _load();
  }

  Future<void> _openDetails() async {
    final notebook = _notebook;
    if (notebook == null) return;
    final updated = await showNotebookDetailsSheet(context, repo: widget.repo, notebook: notebook);
    if (updated) await _load();
  }

  void _showMoreSheet() {
    final l = context.l;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => MidadSheet(
        title: l.export,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _MoreRow(
              icon: Icons.picture_as_pdf_rounded,
              label: l.exportPdf,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _export(pdf: true);
              },
            ),
            _MoreRow(
              icon: Icons.image_rounded,
              label: l.exportPng,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _export(pdf: false);
              },
            ),
            _MoreRow(
              icon: Icons.tune_rounded,
              label: l.details,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _openDetails();
              },
            ),
            _MoreRow(
              icon: Icons.delete_outline_rounded,
              label: l.deletePage,
              danger: true,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _deletePage();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    final settings = AppScope.of(context);
    final page = _page;

    return Scaffold(
      backgroundColor: p.desk,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[p.deskTop, p.desk],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: _loading || page == null
              ? Center(child: CircularProgressIndicator(color: p.accent))
              : Column(
                  children: <Widget>[
                    _buildTopBar(l, p),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _PageRail(
                            pages: _pages,
                            index: _index,
                            onSelect: _openPage,
                            onAdd: _addPage,
                          ),
                          Expanded(
                            child: InkSurface(
                              key: _surfaceKey,
                              page: page,
                              strokes: _strokes,
                              tool: _pen.tool,
                              ink: _pen.ink,
                              width: _pen.activeWidth,
                              opacity: _pen.opacity,
                              eraserSize: _pen.eraserSize,
                              usePressure: settings.pressureWidth,
                              bgImage: _bg,
                              onStrokeEnd: _onStrokeEnd,
                              onErase: _onErase,
                              onTextTap: _onTextTap,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 96),
                  ],
                ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: _loading || page == null
          ? null
          : _InkDock(
              pen: _pen,
              onPenChanged: (next) => setState(() => _pen = next),
              onOpenShelf: () => showPenSheet(
                context,
                state: _pen,
                onChanged: (next) => setState(() => _pen = next),
              ),
              busy: _busy,
            ),
    );
  }

  Widget _buildTopBar(L l, MidadPalette p) {
    final notebook = _notebook;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Row(
        children: <Widget>[
          SoftIconButton(
            icon: Icons.arrow_forward_rounded,
            tooltip: l.close,
            onTap: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: _renameNotebook,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    notebook?.title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: <Widget>[
                      if (notebook?.folderName != null) ...<Widget>[
                        Text(notebook!.folderName!, style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(width: 6),
                        Container(
                          width: 3,
                          height: 3,
                          decoration: BoxDecoration(
                            color: p.inkSoft.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      NumText(l.pageOf(_index + 1, _pages.length), size: 11.5),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SoftIconButton(
            icon: Icons.undo_rounded,
            tooltip: l.undo,
            onTap: _undoEdit,
          ),
          const SizedBox(width: 8),
          SoftIconButton(
            icon: Icons.redo_rounded,
            tooltip: l.redo,
            onTap: _redoEdit,
          ),
          const SizedBox(width: 8),
          SoftIconButton(
            icon: Icons.more_horiz_rounded,
            tooltip: l.export,
            onTap: _showMoreSheet,
          ),
        ],
      ),
    );
  }
}

class _Edit {
  _Edit.add(this.stroke)
      : isAdd = true,
        index = 0;
  _Edit.erase(this.stroke, this.index) : isAdd = false;

  final bool isAdd;
  final int index;
  Stroke stroke;
}

class _InkDock extends StatelessWidget {
  const _InkDock({
    required this.pen,
    required this.onPenChanged,
    required this.onOpenShelf,
    required this.busy,
  });

  final PenState pen;
  final ValueChanged<PenState> onPenChanged;
  final VoidCallback onOpenShelf;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    final tools = <String, (IconData, String)>{
      'pen': (Icons.edit_rounded, l.pen),
      'highlighter': (Icons.brush_rounded, l.highlighter),
      'eraser': (Icons.auto_fix_normal_rounded, l.eraser),
      'text': (Icons.text_fields_rounded, l.drawing),
      'hand': (Icons.pan_tool_alt_rounded, l.hand),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(MidadRadius.chip),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: p.dark ? 0.5 : 0.14),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: p.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final entry in tools.entries)
              _DockTool(
                key: Key('dock-${entry.key}'),
                icon: entry.value.$1,
                tooltip: entry.value.$2,
                selected: pen.tool == entry.key,
                onTap: () => onPenChanged(pen.copyWith(tool: entry.key)),
              ),
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.symmetric(horizontal: 5),
              color: p.line,
            ),
            GestureDetector(
              key: const Key('dock-shelf'),
              onTap: onOpenShelf,
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.surfaceAlt,
                  shape: BoxShape.circle,
                  border: Border.all(color: p.line),
                ),
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: pen.tool == 'eraser' ? p.surface : pen.ink,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
            _DockTool(
              icon: Icons.keyboard_arrow_up_rounded,
              tooltip: l.tool,
              selected: false,
              onTap: onOpenShelf,
            ),
          ],
        ),
      ),
    );
  }
}

class _DockTool extends StatelessWidget {
  const _DockTool({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 40,
          height: 42,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            color: selected ? p.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, size: 20, color: selected ? p.accent : p.inkSoft),
        ),
      ),
    );
  }
}

class _PageRail extends StatelessWidget {
  const _PageRail({
    required this.pages,
    required this.index,
    required this.onSelect,
    required this.onAdd,
  });

  final List<NotePage> pages;
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Container(
      width: 66,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: pages.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          if (i == pages.length) {
            return GestureDetector(
              onTap: onAdd,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: p.line, width: 1.4),
                  color: p.surface.withValues(alpha: 0.6),
                ),
                child: Icon(Icons.add_rounded, size: 18, color: p.accent),
              ),
            );
          }
          final selected = i == index;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: EdgeInsets.all(selected ? 1.5 : 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: selected ? p.accent : Colors.transparent,
                  width: 1.6,
                ),
              ),
              child: Column(
                children: <Widget>[
                  PagePreview(page: pages[i], radius: 7),
                  const SizedBox(height: 3),
                  NumText('${i + 1}', size: 10),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    final color = danger ? p.accent : p.ink;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                fontFamily: MidadTheme.arabicFont,
                fontSize: 15,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
