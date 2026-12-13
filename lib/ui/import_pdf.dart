import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/app_dirs.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/db.dart';
import '../pdf/pdf_service.dart';

/// Picks a PDF, rasterises it and creates an annotatable notebook.
/// Returns the new notebook id, or null when cancelled.
Future<int?> importPdfFlow(BuildContext context, NotesRepository repo) async {
  final l = context.l;
  final picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const <String>['pdf'],
    dialogTitle: l.importPdf,
  );
  if (picked.isEmpty) return null;
  final file = picked.first;
  final path = file.path;
  if (path == null) return null;
  if (!context.mounted) return null;

  final dir = await AppDirs.support();
  final service = PdfService(
    repo: repo,
    rasterizer: ChannelPdfRasterizer(),
    storageDir: dir,
  );
  final progress = ValueNotifier<double>(0);
  if (!context.mounted) return null;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ProgressDialog(progress: progress, label: l.importingPdf),
  );
  try {
    final id = await service.importPdf(
      sourcePath: path,
      displayName: file.name,
      onProgress: (done, total) {
        progress.value = total == 0 ? 0 : done / total;
      },
    );
    if (context.mounted) Navigator.of(context).pop();
    if (id == null && context.mounted) {
      _snack(context, l.importFailed);
    }
    return id;
  } catch (error) {
    if (context.mounted) Navigator.of(context).pop();
    if (context.mounted) _snack(context, '${l.importFailed}: $error');
    return null;
  }
}

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class _ProgressDialog extends StatelessWidget {
  const _ProgressDialog({required this.progress, required this.label});
  final ValueNotifier<double> progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Dialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            ValueListenableBuilder<double>(
              valueListenable: progress,
              builder: (context, value, _) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: value == 0 ? null : value,
                  minHeight: 6,
                  backgroundColor: p.line,
                  color: p.accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
