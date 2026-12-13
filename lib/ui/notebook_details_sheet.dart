import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../data/models.dart';
import 'widgets/midad_widgets.dart';

/// Rename, recolour, re-file, tag or delete a notebook. Returns true when
/// something changed.
Future<bool> showNotebookDetailsSheet(
  BuildContext context, {
  required NotesRepository repo,
  required Notebook notebook,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _DetailsSheet(repo: repo, notebook: notebook),
  );
  return result ?? false;
}

class _DetailsSheet extends StatefulWidget {
  const _DetailsSheet({required this.repo, required this.notebook});
  final NotesRepository repo;
  final Notebook notebook;

  @override
  State<_DetailsSheet> createState() => _DetailsSheetState();
}

class _DetailsSheetState extends State<_DetailsSheet> {
  late final TextEditingController _title =
      TextEditingController(text: widget.notebook.title);
  late Color _cover = widget.notebook.cover;
  late int? _folderId = widget.notebook.folderId;
  late List<String> _tags = <String>[...widget.notebook.tags];
  List<Folder> _folders = <Folder>[];
  final TextEditingController _tagController = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.repo.folders().then((folders) {
      if (mounted) setState(() => _folders = folders);
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final id = widget.notebook.id;
    if (id == null) return;
    setState(() => _busy = true);
    await widget.repo.updateNotebook(widget.notebook.copyWith(
      title: _title.text.trim().isEmpty ? widget.notebook.title : _title.text.trim(),
      cover: _cover,
      folderId: _folderId,
    ));
    await widget.repo.setNotebookTags(id, _tags);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  Future<void> _delete() async {
    final l = context.l;
    final id = widget.notebook.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: MidadPalette.of(context).surface,
        title: Text(l.deleteNotebook),
        content: Text(l.deleteNotebookBody),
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
    await widget.repo.deleteNotebook(id);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: MidadSheet(
        title: l.details,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: _title,
                style: Theme.of(context).textTheme.bodyLarge,
                decoration: InputDecoration(
                  labelText: l.titleLabel,
                  filled: true,
                  fillColor: p.surfaceAlt,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              OverlineText(l.colors.toUpperCase()),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  for (final c in MidadPalette.covers)
                    CoverSwatch(
                      color: c,
                      selected: c.toARGB32() == _cover.toARGB32(),
                      onTap: () => setState(() => _cover = c),
                    ),
                ],
              ),
              if (_folders.isNotEmpty) ...<Widget>[
                const SizedBox(height: 18),
                OverlineText(l.folderLabel.toUpperCase()),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    MidadChip(
                      label: l.unfiled,
                      selected: _folderId == null,
                      onTap: () => setState(() => _folderId = null),
                    ),
                    for (final f in _folders)
                      MidadChip(
                        label: f.name,
                        selected: _folderId == f.id,
                        onTap: () => setState(() => _folderId = f.id),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              OverlineText(l.tagsLabel.toUpperCase()),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final tag in _tags)
                    MidadChip(
                      label: tag,
                      selected: true,
                      onTap: () => setState(() => _tags = <String>[..._tags]..remove(tag)),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _tagController,
                      style: Theme.of(context).textTheme.bodyMedium,
                      decoration: InputDecoration(
                        hintText: l.addTag,
                        isDense: true,
                        filled: true,
                        fillColor: p.surfaceAlt,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onSubmitted: (value) {
                        final tag = value.trim();
                        if (tag.isEmpty || _tags.contains(tag)) return;
                        setState(() => _tags = <String>[..._tags, tag]);
                        _tagController.clear();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  SoftIconButton(
                    icon: Icons.add_rounded,
                    onTap: () {
                      final tag = _tagController.text.trim();
                      if (tag.isEmpty || _tags.contains(tag)) return;
                      setState(() => _tags = <String>[..._tags, tag]);
                      _tagController.clear();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _delete,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text(l.deleteNotebook),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: p.accent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: p.accent.withValues(alpha: 0.4)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _busy ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: Text(l.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
