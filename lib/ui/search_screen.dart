import 'dart:async';

import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../data/models.dart';
import 'editor_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.repo});
  final NotesRepository repo;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  List<SearchHit> _hits = <SearchHit>[];
  bool _searching = false;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () async {
      final q = value.trim();
      if (q.isEmpty) {
        setState(() {
          _hits = <SearchHit>[];
          _query = '';
        });
        return;
      }
      setState(() {
        _searching = true;
        _query = q;
      });
      final hits = await widget.repo.search(q);
      if (!mounted) return;
      setState(() {
        _hits = hits;
        _searching = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    return Scaffold(
      backgroundColor: p.desk,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l.search),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Container(
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.line),
                ),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  onChanged: _onChanged,
                  style: Theme.of(context).textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: l.searchHint,
                    hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(color: p.inkSoft),
                    prefixIcon: Icon(Icons.search_rounded, color: p.inkSoft, size: 20),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ),
            if (_query.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
                child: Row(
                  children: <Widget>[
                    OverlineText(l.resultsCount(_hits.length).toUpperCase()),
                  ],
                ),
              ),
            Expanded(
              child: _searching
                  ? Center(child: CircularProgressIndicator(color: p.accent))
                  : _hits.isEmpty
                      ? _EmptySearch(query: _query)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
                          itemCount: _hits.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final hit = _hits[i];
                            return _ResultTile(
                              hit: hit,
                              onTap: () async {
                                final id = hit.notebook.id;
                                if (id == null) return;
                                await Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => EditorScreen(repo: widget.repo, notebookId: id),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.hit, required this.onTap});

  final SearchHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    final n = hit.notebook;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44,
                height: 58,
                decoration: BoxDecoration(
                  color: n.cover,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  n.isPdf ? Icons.picture_as_pdf_rounded : Icons.edit_note_rounded,
                  size: 20,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      n.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        if (n.folderName != null) ...<Widget>[
                          Text(n.folderName!, style: Theme.of(context).textTheme.bodySmall),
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
                        NumText(l.timeAgo(n.updatedAt), size: 11.5),
                      ],
                    ),
                    if (hit.snippet != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        hit.snippet!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_left_rounded, size: 18, color: p.inkSoft),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(color: p.surface, borderRadius: BorderRadius.circular(22)),
              child: Icon(
                query.isEmpty ? Icons.search_rounded : Icons.search_off_rounded,
                size: 30,
                color: p.accent,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              query.isEmpty ? l.searchHint : l.emptySearch,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l.emptySearchHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
