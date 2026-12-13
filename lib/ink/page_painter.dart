import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';
import 'stroke.dart';

/// Paints one page in page units: paper, template, PDF background, text blocks
/// and ink. Used by the editor, the library thumbnails and PDF export, so a page
/// looks the same everywhere.
class PagePainter extends CustomPainter {
  PagePainter({
    required this.page,
    required this.palette,
    this.bgImage,
    this.showTemplate = true,
    this.inkOnly = false,
    this.usePressure = true,
  });

  final NotePage page;
  final MidadPalette palette;
  final ui.Image? bgImage;
  final bool showTemplate;
  final bool inkOnly;
  final bool usePressure;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / kPageSize.width;
    canvas.save();
    canvas.scale(scale);
    if (!inkOnly) {
      canvas.drawRect(
        Offset.zero & kPageSize,
        Paint()..color = palette.page,
      );
      if (bgImage != null) {
        paintImage(
          canvas: canvas,
          rect: Offset.zero & kPageSize,
          image: bgImage!,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
        );
      } else if (showTemplate) {
        paintTemplate(canvas, page.template, palette.line);
      }
      for (final block in page.textBlocks) {
        _paintTextBlock(canvas, block);
      }
    }
    for (final stroke in page.strokes) {
      paintStroke(canvas, stroke, usePressure: usePressure);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant PagePainter old) {
    return old.page != page ||
        old.bgImage != bgImage ||
        old.palette != palette ||
        old.usePressure != usePressure;
  }
}

void _paintTextBlock(Canvas canvas, TextBlock block) {
  final tp = TextPainter(
    text: TextSpan(
      text: block.text,
      style: TextStyle(
        fontFamily: MidadTheme.arabicFont,
        fontSize: block.size,
        height: 1.45,
        color: block.color,
      ),
    ),
    textDirection: TextDirection.rtl,
    textAlign: TextAlign.right,
  )..layout(maxWidth: kPageSize.width - block.x - 40);
  tp.paint(canvas, Offset(block.x, block.y));
}

/// Lined / grid / dotted paper drawn in page units.
void paintTemplate(Canvas canvas, String template, Color line) {
  final paint = Paint()
    ..color = line
    ..strokeWidth = 1.1
    ..isAntiAlias = true;
  const spacing = 46.0;
  const margin = 64.0;
  switch (template) {
    case 'grid':
      for (double y = margin; y < kPageSize.height - margin; y += spacing) {
        canvas.drawLine(Offset(margin, y), Offset(kPageSize.width - margin, y), paint);
      }
      for (double x = margin; x < kPageSize.width - margin; x += spacing) {
        canvas.drawLine(Offset(x, margin), Offset(x, kPageSize.height - margin), paint);
      }
      break;
    case 'dotted':
      final dot = Paint()..color = line;
      for (double y = margin; y < kPageSize.height - margin; y += spacing) {
        for (double x = margin; x < kPageSize.width - margin; x += spacing) {
          canvas.drawCircle(Offset(x, y), 1.6, dot);
        }
      }
      break;
    case 'blank':
      break;
    case 'lined':
    default:
      for (double y = margin + spacing; y < kPageSize.height - margin; y += spacing) {
        canvas.drawLine(Offset(margin, y), Offset(kPageSize.width - margin, y), paint);
      }
      break;
  }
}

/// Draws a single stroke with pressure-driven width.
void paintStroke(Canvas canvas, Stroke stroke, {bool usePressure = true}) {
  final pts = stroke.points;
  if (pts.isEmpty) return;
  final isHighlighter = stroke.tool == 'highlighter';
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = isHighlighter ? StrokeCap.square : StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true
    ..color = stroke.color.withValues(alpha: stroke.opacity);

  if (isHighlighter) {
    paint.blendMode = BlendMode.multiply;
    paint.strokeWidth = stroke.width;
    if (pts.length == 1) {
      canvas.drawCircle(pts.first.offset, stroke.width / 2, paint..style = PaintingStyle.fill);
      return;
    }
    final path = Path()..moveTo(pts.first.x, pts.first.y);
    for (var i = 1; i < pts.length - 1; i++) {
      final mid = Offset((pts[i].x + pts[i + 1].x) / 2, (pts[i].y + pts[i + 1].y) / 2);
      path.quadraticBezierTo(pts[i].x, pts[i].y, mid.dx, mid.dy);
    }
    path.lineTo(pts.last.x, pts.last.y);
    canvas.drawPath(path, paint);
    return;
  }

  if (pts.length == 1) {
    paint.style = PaintingStyle.fill;
    paint.strokeWidth = 0;
    final r = stroke.width * 0.5 * pressureWidthFactor(pts.first.pressure, usePressure: usePressure);
    canvas.drawCircle(pts.first.offset, math.max(r, 0.4), paint);
    return;
  }

  final n = pts.length;
  for (var i = 1; i < n; i++) {
    final a = pts[i - 1];
    final b = pts[i];
    // Taper the first and last few segments so strokes feel drawn, not stamped.
    final t = i / (n - 1);
    final taper = n > 6 ? _taper(t) : 1.0;
    final pressure = (a.pressure + b.pressure) / 2;
    paint.strokeWidth = math.max(
      0.35,
      stroke.width * pressureWidthFactor(pressure, usePressure: usePressure) * taper,
    );
    canvas.drawLine(a.offset, b.offset, paint);
  }
}

double _taper(double t) {
  const edge = 0.08;
  if (t < edge) return 0.55 + 0.45 * (t / edge);
  if (t > 1 - edge) return 0.55 + 0.45 * ((1 - t) / edge);
  return 1;
}

/// Small live sample of a stroke, used in the pen shelf previews.
class StrokeSample extends StatelessWidget {
  const StrokeSample({
    super.key,
    required this.tool,
    required this.color,
    required this.width,
    this.opacity = 1,
    this.height = 34,
    this.width_,
  });

  final String tool;
  final Color color;
  final double width;
  final double opacity;
  final double height;
  final double? width_;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width_ ?? 60,
      height: height,
      child: CustomPaint(
        painter: _SamplePainter(tool: tool, color: color, width: width, opacity: opacity),
      ),
    );
  }
}

class _SamplePainter extends CustomPainter {
  _SamplePainter({
    required this.tool,
    required this.color,
    required this.width,
    required this.opacity,
  });

  final String tool;
  final Color color;
  final double width;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final pts = <InkPoint>[];
    final steps = 24;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      pts.add(InkPoint(
        size.width * t,
        size.height / 2 + math.sin(t * math.pi * 1.2) * (size.height * 0.22),
        0.35 + 0.6 * math.sin(t * math.pi),
      ));
    }
    paintStroke(
      canvas,
      Stroke(tool: tool, color: color, width: width, opacity: opacity, points: pts),
    );
  }

  @override
  bool shouldRepaint(covariant _SamplePainter old) =>
      old.color != color || old.width != width || old.opacity != opacity || old.tool != tool;
}
