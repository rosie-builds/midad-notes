import 'dart:math' as math;
import 'dart:ui';

/// A4-ish page geometry in page units. Everything (ink, templates, text) is
/// stored in these units so a page looks identical on any screen and in export.
const Size kPageSize = Size(900, 1273);

class InkPoint {
  const InkPoint(this.x, this.y, [this.pressure = 0.5]);
  final double x;
  final double y;
  final double pressure;

  Offset get offset => Offset(x, y);
}

class Stroke {
  Stroke({
    this.id,
    required this.tool,
    required this.color,
    required this.width,
    required this.opacity,
    required this.points,
  });

  final int? id;
  final String tool; // pen | highlighter
  final Color color;
  final double width;
  final double opacity;
  final List<InkPoint> points;

  bool get isEmpty => points.isEmpty;
  Offset? get start => points.isEmpty ? null : points.first.offset;

  Stroke copyWith({int? id, List<InkPoint>? points}) => Stroke(
        id: id ?? this.id,
        tool: tool,
        color: color,
        width: width,
        opacity: opacity,
        points: points ?? this.points,
      );

  /// Compact wire format: "x,y,p x,y,p" with one decimal.
  String encodePoints() {
    final b = StringBuffer();
    for (var i = 0; i < points.length; i++) {
      if (i > 0) b.write(' ');
      final p = points[i];
      b.write(p.x.toStringAsFixed(1));
      b.write(',');
      b.write(p.y.toStringAsFixed(1));
      b.write(',');
      b.write(p.pressure.toStringAsFixed(2));
    }
    return b.toString();
  }

  static List<InkPoint> decodePoints(String raw) {
    final out = <InkPoint>[];
    if (raw.isEmpty) return out;
    for (final chunk in raw.split(' ')) {
      if (chunk.isEmpty) continue;
      final parts = chunk.split(',');
      if (parts.length < 2) continue;
      final x = double.tryParse(parts[0]) ?? 0;
      final y = double.tryParse(parts[1]) ?? 0;
      final p = parts.length > 2 ? (double.tryParse(parts[2]) ?? 0.5) : 0.5;
      out.add(InkPoint(x, y, p));
    }
    return out;
  }

  Map<String, Object?> toMap(int pageId) => <String, Object?>{
        if (id != null) 'id': id,
        'page_id': pageId,
        'tool': tool,
        'color': color.toARGB32(),
        'width': width,
        'opacity': opacity,
        'points': encodePoints(),
      };

  static Stroke fromMap(Map<String, Object?> m) => Stroke(
        id: m['id'] as int?,
        tool: m['tool'] as String? ?? 'pen',
        color: Color(m['color'] as int? ?? 0xFF1B1A17),
        width: (m['width'] as num?)?.toDouble() ?? 3,
        opacity: (m['opacity'] as num?)?.toDouble() ?? 1,
        points: decodePoints(m['points'] as String? ?? ''),
      );
}

/// Width multiplier for a pen point, driven by stylus pressure.
double pressureWidthFactor(double pressure, {required bool usePressure}) {
  if (!usePressure) return 1;
  final p = pressure.isNaN ? 0.5 : pressure.clamp(0.0, 1.0);
  return 0.45 + 0.85 * p;
}

/// True when [point] is within [radius] of the stroke's polyline.
bool strokeHitsPoint(Stroke stroke, Offset point, double radius) {
  final reach = radius + stroke.width / 2;
  final pts = stroke.points;
  if (pts.isEmpty) return false;
  if (pts.length == 1) return (pts.first.offset - point).distance <= reach;
  for (var i = 1; i < pts.length; i++) {
    if (_distanceToSegment(point, pts[i - 1].offset, pts[i].offset) <= reach) {
      return true;
    }
  }
  return false;
}

double _distanceToSegment(Offset p, Offset a, Offset b) {
  final dx = b.dx - a.dx;
  final dy = b.dy - a.dy;
  if (dx == 0 && dy == 0) return (p - a).distance;
  final t = (((p.dx - a.dx) * dx) + ((p.dy - a.dy) * dy)) / (dx * dx + dy * dy);
  final clamped = t.clamp(0.0, 1.0);
  final proj = Offset(a.dx + dx * clamped, a.dy + dy * clamped);
  return (p - proj).distance;
}

/// Drops points that are too close together to matter.
List<InkPoint> thinPoints(List<InkPoint> input, {double minDistance = 1.1}) {
  if (input.isEmpty) return input;
  final out = <InkPoint>[input.first];
  for (var i = 1; i < input.length; i++) {
    final prev = out.last;
    final cur = input[i];
    final d = math.sqrt(math.pow(cur.x - prev.x, 2) + math.pow(cur.y - prev.y, 2));
    if (d >= minDistance || i == input.length - 1) out.add(cur);
  }
  return out;
}
