import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../data/models.dart';
import 'editor_screen.dart';
import 'import_pdf.dart';
import 'new_notebook_sheet.dart';
import 'search_screen.dart';
import 'settings_screen.dart';
import 'widgets/midad_widgets.dart';
import 'widgets/page_view_widget.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.repo});

  final NotesRepository repo;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _filter = 'all';
  int? _folderId;
  String? _tag;

  List<Notebook> _notebooks = <Notebook>[];
  List<Folder> _folders = <Folder>[];
  List<Tag> _tags = <Tag>[];
  Notebook? _continue;
  NotePage? _continuePage;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notebooks = await widget.repo.notebooks(
      folderId: _folderId,
      onlyPdf: _filter == 'pdf',
      onlyNotes: _filter == 'notes',
      tag: _tag,
    );
    final folders = await widget.repo.folders();
    final tags = await widget.repo.tags();
    final last = await widget.repo.lastOpened();
    NotePage? lastPage;
    if (last?.id != null) {
      lastPage = await widget.repo.firstPageWithInk(last!.id!);
    }
    if (!mounted) return;
    setState(() {
      _notebooks = notebooks;
      _folders = folders;
      _tags = tags;
      _continue = last;
      _continuePage = lastPage;
      _loading = false;
    });
  }

  Future<void> _openNotebook(Notebook notebook) async {
    if (notebook.id == null) return;
    await widget.repo.touchNotebook(notebook.id!);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditorScreen(repo: widget.repo, notebookId: notebook.id!),
      ),
    );
    await _load();
  }

  Future<void> _createNotebook() async {
    final result = await showModalBottomSheet<NewNotebookResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => NewNotebookSheet(repo: widget.repo, folders: _folders, folderId: _folderId),
    );
    if (result == null) return;
    final id = await widget.repo.createNotebook(
      title: result.title,
      template: result.template,
      cover: result.cover,
      folderId: result.folderId,
      pageCount: result.quick ? 1 : 2,
    );
    await _load();
    if (!mounted) return;
    final notebook = await widget.repo.notebook(id);
    if (notebook != null) await _openNotebook(notebook);
  }

  Future<void> _importPdf() async {
    final created = await importPdfFlow(context, widget.repo);
    if (created == null) return;
    await _load();
    if (!mounted) return;
    final notebook = await widget.repo.notebook(created);
    if (notebook != null) await _openNotebook(notebook);
  }

  void _showCreateSheet() {
    final l = context.l;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => MidadSheet(
        title: l.create,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _CreateOption(
              icon: Icons.menu_book_rounded,
              title: l.newNotebook,
              hint: l.newNotebookHint,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _createNotebook();
              },
            ),
            const SizedBox(height: 10),
            _CreateOption(
              icon: Icons.picture_as_pdf_rounded,
              title: l.importPdf,
              hint: l.importPdfHint,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _importPdf();
              },
            ),
            const SizedBox(height: 10),
            _CreateOption(
              icon: Icons.bolt_rounded,
              title: l.quickNote,
              hint: l.quickNoteHint,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _quickNote();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _quickNote() async {
    final id = await widget.repo.createNotebook(
      title: context.l.untitled,
      template: 'lined',
      folderId: _folderId,
      pageCount: 1,
    );
    await _load();
    if (!mounted) return;
    final notebook = await widget.repo.notebook(id);
    if (notebook != null) await _openNotebook(notebook);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    return Scaffold(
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
          child: RefreshIndicator(
            color: p.accent,
            onRefresh: _load,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: <Widget>[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  sliver: SliverToBoxAdapter(child: _buildHeader(l, p)),
                ),
                if (_continue != null && _filter == 'all' && _folderId == null && _tag == null)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _ContinueCard(
                        notebook: _continue!,
                        page: _continuePage,
                        onTap: () => _openNotebook(_continue!),
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                  sliver: SliverToBoxAdapter(child: _buildFilters(l, p)),
                ),
                if (_folders.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    sliver: SliverToBoxAdapter(child: _buildFolders(l)),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                  sliver: SliverToBoxAdapter(
                    child: SectionHeader(
                      title: _tag ?? (_folderId != null ? _folderName(l) : l.allNotebooks),
                      trailing: NumText('${_notebooks.length}'),
                    ),
                  ),
                ),
                if (_loading)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator(color: p.accent)),
                  )
                else if (_notebooks.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyLibrary(onCreate: _showCreateSheet),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 16,
                        childAspectRatio: 0.60,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          final notebook = _notebooks[i];
                          return _NotebookCard(
                            notebook: notebook,
                            repo: widget.repo,
                            onTap: () => _openNotebook(notebook),
                            onLongPress: () => _showNotebookMenu(notebook),
                          );
                        },
                        childCount: _notebooks.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _CreateFab(onTap: _showCreateSheet),
    );
  }

  String _folderName(L l) {
    final match = _folders.where((f) => f.id == _folderId);
    return match.isEmpty ? l.allNotebooks : match.first.name;
  }

  Widget _buildHeader(L l, MidadPalette p) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const _Wordmark(),
                  const SizedBox(width: 8),
                  OverlineText(l.tagline.toUpperCase()),
                ],
              ),
              const SizedBox(height: 6),
              Text(l.library, style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 2),
              Text(
                l.notebooksCount(_notebooks.length),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        SoftIconButton(
          key: const Key('open-search'),
          icon: Icons.search_rounded,
          tooltip: l.search,
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SearchScreen(repo: widget.repo)),
            );
            await _load();
          },
        ),
        const SizedBox(width: 8),
        SoftIconButton(
          key: const Key('open-settings'),
          icon: Icons.tune_rounded,
          tooltip: l.settings,
          onTap: () async {
            await Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SettingsScreen(repo: widget.repo)),
            );
            await _load();
          },
        ),
      ],
    );
  }

  Widget _buildFilters(L l, MidadPalette p) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          MidadChip(label: l.all, selected: _filter == 'all', onTap: () => _setFilter('all')),
          const SizedBox(width: 8),
          MidadChip(
            label: l.notebooks,
            selected: _filter == 'notes',
            onTap: () => _setFilter('notes'),
          ),
          const SizedBox(width: 8),
          MidadChip(label: l.pdfs, selected: _filter == 'pdf', onTap: () => _setFilter('pdf')),
          for (final tag in _tags.take(4)) ...<Widget>[
            const SizedBox(width: 8),
            MidadChip(
              label: tag.name,
              selected: _tag == tag.name,
              count: tag.count,
              onTap: () {
                setState(() {
                  _tag = _tag == tag.name ? null : tag.name;
                  _filter = 'all';
                });
                _load();
              },
            ),
          ],
        ],
      ),
    );
  }

  void _setFilter(String filter) {
    setState(() {
      _filter = filter;
      _tag = null;
    });
    _load();
  }

  Widget _buildFolders(L l) {
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          _FolderPill(
            label: l.unfiled,
            color: MidadPalette.of(context).inkSoft,
            selected: _folderId == null,
            onTap: () {
              setState(() => _folderId = null);
              _load();
            },
          ),
          for (final folder in _folders) ...<Widget>[
            const SizedBox(width: 8),
            _FolderPill(
              label: folder.name,
              count: folder.notebookCount,
              color: folder.color,
              selected: _folderId == folder.id,
              onTap: () {
                setState(() => _folderId = _folderId == folder.id ? null : folder.id);
                _load();
              },
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showNotebookMenu(Notebook notebook) async {
    final l = context.l;
    final id = notebook.id!;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => MidadSheet(
        title: notebook.title,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _MenuRow(
              icon: notebook.pinned ? Icons.push_pin : Icons.push_pin_outlined,
              label: notebook.pinned ? l.unpin : l.pin,
              onTap: () async {
                await widget.repo.updateNotebook(notebook.copyWith(pinned: !notebook.pinned));
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                await _load();
              },
            ),
            _MenuRow(
              icon: Icons.delete_outline_rounded,
              label: l.deleteNotebook,
              danger: true,
              onTap: () async {
                await widget.repo.deleteNotebook(id);
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                await _load();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: p.accent,
        borderRadius: BorderRadius.circular(7),
      ),
      child: const Icon(Icons.edit_rounded, size: 13, color: Colors.white),
    );
  }
}

class _CreateFab extends StatelessWidget {
  const _CreateFab({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    final l = context.l;
    return Material(
      key: const Key('create-fab'),
      color: p.accent,
      borderRadius: BorderRadius.circular(22),
      elevation: 8,
      shadowColor: p.accent.withValues(alpha: 0.5),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.add_rounded, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Text(
                l.newNotebook,
                style: const TextStyle(
                  fontFamily: MidadTheme.arabicFont,
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateOption extends StatelessWidget {
  const _CreateOption({
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Material(
      color: p.surfaceAlt,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: p.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(hint, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(Icons.chevron_left_rounded, color: p.inkSoft, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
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

class _FolderPill extends StatelessWidget {
  const _FolderPill({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Material(
      color: selected ? p.surface : Colors.transparent,
      borderRadius: BorderRadius.circular(MidadRadius.chip),
      child: InkWell(
        borderRadius: BorderRadius.circular(MidadRadius.chip),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(MidadRadius.chip),
            border: Border.all(color: selected ? p.line : Colors.transparent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: MidadTheme.arabicFont,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? p.ink : p.inkSoft,
                ),
              ),
              if (count != null) ...<Widget>[
                const SizedBox(width: 6),
                NumText('$count', size: 11),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.notebook, required this.page, required this.onTap});

  final Notebook notebook;
  final NotePage? page;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final cover = notebook.cover;
    final deep = Color.lerp(cover, Colors.black, 0.45)!;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Container(
          height: 158,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: <Color>[cover, deep],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: cover.withValues(alpha: 0.35),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            children: <Widget>[
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: CustomPaint(painter: _CardTexture()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: <Widget>[
                    SizedBox(
                      width: 92,
                      child: PagePreview(page: page, radius: 8, showShadow: true),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          OverlineText(
                            l.continueLabel.toUpperCase(),
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            notebook.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: MidadTheme.arabicFont,
                              fontSize: 19,
                              height: 1.25,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              NumText(
                                l.pageOf(1, notebook.pageCount),
                                size: 11.5,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 3,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              NumText(
                                l.timeAgo(notebook.openedAt ?? notebook.updatedAt),
                                size: 11.5,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(Icons.arrow_back_rounded, color: deep, size: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardTexture extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 5; i++) {
      final r = size.width * (0.35 + i * 0.12);
      canvas.drawCircle(Offset(size.width * 0.92, size.height * 0.9), r, paint);
    }
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.15 + i * 0.2);
      canvas.drawLine(Offset(0, y), Offset(size.width * 0.35, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NotebookCard extends StatefulWidget {
  const _NotebookCard({
    required this.notebook,
    required this.repo,
    required this.onTap,
    required this.onLongPress,
  });

  final Notebook notebook;
  final NotesRepository repo;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  State<_NotebookCard> createState() => _NotebookCardState();
}

class _NotebookCardState extends State<_NotebookCard> {
  NotePage? _page;

  @override
  void initState() {
    super.initState();
    final id = widget.notebook.id;
    if (id != null) {
      widget.repo.firstPageWithInk(id).then((page) {
        if (mounted) setState(() => _page = page);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    final n = widget.notebook;
    return GestureDetector(
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: p.dark ? 0.45 : 0.10),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                            colors: <Color>[
                              n.cover,
                              Color.lerp(n.cover, Colors.black, 0.28)!,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Spine
                    PositionedDirectional(
                      start: 0,
                      top: 0,
                      bottom: 0,
                      width: 10,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.16),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
                        child: PagePreview(page: _page, radius: 6),
                      ),
                    ),
                    if (n.isPdf)
                      PositionedDirectional(
                        top: 10,
                        end: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.42),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Text(
                            'PDF',
                            style: TextStyle(
                              fontFamily: MidadTheme.latinFont,
                              fontSize: 9,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    if (n.pinned)
                      PositionedDirectional(
                        top: 8,
                        start: 12,
                        child: Icon(
                          Icons.push_pin_rounded,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            n.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: MidadTheme.arabicFont,
              fontSize: 15,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            children: <Widget>[
              NumText(l.pagesCount(n.pageCount), size: 11.5),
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
              Expanded(
                child: NumText(
                  l.timeAgo(n.updatedAt),
                  size: 11.5,
                  color: p.inkSoft,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 30, 40, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(Icons.edit_note_rounded, size: 36, color: p.accent),
          ),
          const SizedBox(height: 18),
          Text(l.emptyLibrary, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            l.emptyLibraryHint,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          TextButton(onPressed: onCreate, child: Text(l.newNotebook)),
        ],
      ),
    );
  }
}
