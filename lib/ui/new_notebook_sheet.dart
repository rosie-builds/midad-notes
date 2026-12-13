import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../data/models.dart';
import '../ink/page_painter.dart';
import 'widgets/midad_widgets.dart';

class NewNotebookResult {
  const NewNotebookResult({
    required this.title,
    required this.template,
    required this.cover,
    this.folderId,
    this.quick = false,
  });

  final String title;
  final String template;
  final Color cover;
  final int? folderId;
  final bool quick;
}

class NewNotebookSheet extends StatefulWidget {
  const NewNotebookSheet({
    super.key,
    required this.repo,
    required this.folders,
    this.folderId,
  });

  final NotesRepository repo;
  final List<Folder> folders;
  final int? folderId;

  @override
  State<NewNotebookSheet> createState() => _NewNotebookSheetState();
}

class _NewNotebookSheetState extends State<NewNotebookSheet> {
  late final TextEditingController _title = TextEditingController();
  String _template = 'lined';
  Color _cover = MidadPalette.covers.first;
  int? _folderId;

  @override
  void initState() {
    super.initState();
    _folderId = widget.folderId;
    _template = 'lined';
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: MidadSheet(
        title: l.newNotebook,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: _title,
              autofocus: true,
              textInputAction: TextInputAction.done,
              style: Theme.of(context).textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: l.titleLabel,
                hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(color: p.inkSoft),
                filled: true,
                fillColor: p.surfaceAlt,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 18),
            OverlineText(l.chooseTemplate.toUpperCase()),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                for (final t in const <String>['lined', 'grid', 'dotted', 'blank']) ...<Widget>[
                  Expanded(
                    child: _TemplateTile(
                      template: t,
                      label: l.template(t),
                      selected: _template == t,
                      onTap: () => setState(() => _template = t),
                    ),
                  ),
                  if (t != 'blank') const SizedBox(width: 10),
                ],
              ],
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
                    selected: _cover.toARGB32() == c.toARGB32(),
                    onTap: () => setState(() => _cover = c),
                  ),
              ],
            ),
            if (widget.folders.isNotEmpty) ...<Widget>[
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
                  for (final f in widget.folders)
                    MidadChip(
                      label: f.name,
                      selected: _folderId == f.id,
                      onTap: () => setState(() => _folderId = f.id),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () {
                  final title = _title.text.trim();
                  Navigator.of(context).pop(
                    NewNotebookResult(
                      title: title.isEmpty ? l.untitled : title,
                      template: _template,
                      cover: _cover,
                      folderId: _folderId,
                    ),
                  );
                },
                child: Text(l.create, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    required this.template,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String template;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: <Widget>[
          AspectRatio(
            aspectRatio: 0.72,
            child: Container(
              decoration: BoxDecoration(
                color: p.page,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? p.accent : p.line,
                  width: selected ? 2 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: CustomPaint(
                  painter: PagePainter(
                    page: NotePage(notebookId: 0, index: 0, template: template),
                    palette: p,
                  ),
                  size: Size.infinite,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: MidadTheme.arabicFont,
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? p.ink : p.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}
