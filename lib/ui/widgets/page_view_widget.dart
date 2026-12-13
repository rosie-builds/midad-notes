import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../ink/page_painter.dart';
import '../../ink/stroke.dart';

/// Paper-thin cache of decoded PDF page images.
class PageImageCache {
  static final Map<String, ui.Image> _cache = <String, ui.Image>{};

  static ui.Image? peek(String? path) => path == null ? null : _cache[path];

  static Future<ui.Image?> load(String? path) async {
    if (path == null || path.isEmpty) return null;
    final hit = _cache[path];
    if (hit != null) return hit;
    final file = File(path);
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    _cache[path] = frame.image;
    return frame.image;
  }
}

/// Static, non-interactive page: used for library covers and page thumbnails.
class PagePreview extends StatefulWidget {
  const PagePreview({
    super.key,
    required this.page,
    this.radius = 10,
    this.showTemplate = true,
    this.showShadow = false,
  });

  final NotePage? page;
  final double radius;
  final bool showTemplate;
  final bool showShadow;

  @override
  State<PagePreview> createState() => _PagePreviewState();
}

class _PagePreviewState extends State<PagePreview> {
  ui.Image? _bg;

  @override
  void initState() {
    super.initState();
    _bg = PageImageCache.peek(widget.page?.bgImage);
    if (_bg == null) {
      PageImageCache.load(widget.page?.bgImage).then((img) {
        if (mounted) setState(() => _bg = img);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = MidadPalette.of(context);
    final page = widget.page;
    return AspectRatio(
      aspectRatio: kPageSize.width / kPageSize.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.page,
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: widget.showShadow
              ? <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: palette.dark ? 0.5 : 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.radius),
          child: page == null
              ? const SizedBox.expand()
              : CustomPaint(
                  painter: PagePainter(
                    page: page,
                    palette: palette,
                    bgImage: _bg,
                    showTemplate: widget.showTemplate,
                  ),
                  size: Size.infinite,
                ),
        ),
      ),
    );
  }
}
