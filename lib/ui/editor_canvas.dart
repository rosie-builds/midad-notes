import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';
import '../ink/page_painter.dart';
import '../ink/stroke.dart';

/// The paper itself: draws the page, captures stylus/finger ink, erases, and
/// handles pinch zoom and two-finger pan.
class InkSurface extends StatefulWidget {
  const InkSurface({
    super.key,
    required this.page,
    required this.strokes,
    required this.tool,
    required this.ink,
    required this.width,
    required this.opacity,
    required this.eraserSize,
    required this.usePressure,
    required this.onStrokeEnd,
    required this.onErase,
    required this.onTextTap,
    this.bgImage,
  });

  final NotePage page;
  final List<Stroke> strokes;
  final String tool;
  final Color ink;
  final double width;
  final double opacity;
  final double eraserSize;
  final bool usePressure;
  final ui.Image? bgImage;
  final ValueChanged<Stroke> onStrokeEnd;
  final ValueChanged<Stroke> onErase;
  final ValueChanged<Offset> onTextTap;

  @override
  State<InkSurface> createState() => InkSurfaceState();
}

class InkSurfaceState extends State<InkSurface> {
  final Map<int, Offset> _pointers = <int, Offset>{};
  Stroke? _live;
  Size _pageSize = Size.zero;
  double _scale = 1;
  Offset _offset = Offset.zero;
  bool _stylusDown = false;
  bool _erasing = false;

  // pinch bookkeeping
  double? _pinchStartDistance;
  double _pinchStartScale = 1;
  Offset? _panFrom;
  Offset _panStartOffset = Offset.zero;

  double get zoom => _scale;

  void resetZoom() => setState(() {
        _scale = 1;
        _offset = Offset.zero;
      });

  Size _fit(Size available) {
    final pad = 14.0;
    final maxW = math.max(80.0, available.width - pad * 2);
    final maxH = math.max(80.0, available.height - pad * 2);
    final ratio = kPageSize.width / kPageSize.height;
    var w = maxW;
    var h = w / ratio;
    if (h > maxH) {
      h = maxH;
      w = h * ratio;
    }
    return Size(w, h);
  }

  Offset _toPage(Offset local) {
    if (_pageSize.width == 0) return Offset.zero;
    final factor = kPageSize.width / _pageSize.width;
    return Offset(local.dx * factor, local.dy * factor);
  }

  void _down(PointerDownEvent event) {
    _pointers[event.pointer] = event.localPosition;
    if (event.kind == PointerDeviceKind.stylus) _stylusDown = true;

    if (_pointers.length >= 2) {
      _live = null;
      _erasing = false;
      _pinchStartDistance = _distanceBetweenFirstTwo();
      _pinchStartScale = _scale;
      setState(() {});
      return;
    }

    // Palm rejection: while a stylus is in use, ignore finger input.
    if (_stylusDown && event.kind != PointerDeviceKind.stylus) return;

    switch (widget.tool) {
      case 'hand':
        _panFrom = event.localPosition;
        _panStartOffset = _offset;
        break;
      case 'text':
        widget.onTextTap(_toPage(event.localPosition));
        break;
      case 'eraser':
        _erasing = true;
        _eraseAt(event.localPosition);
        break;
      default:
        _live = Stroke(
          tool: widget.tool,
          color: widget.ink,
          width: widget.width,
          opacity: widget.opacity,
          points: <InkPoint>[
            _point(_toPage(event.localPosition), event),
          ],
        );
        setState(() {});
    }
  }

  InkPoint _point(Offset pagePoint, PointerEvent event) {
    final usePressure =
        widget.usePressure && event.kind == PointerDeviceKind.stylus && event.pressureMax > event.pressureMin;
    var pressure = 0.5;
    if (usePressure) {
      final range = event.pressureMax - event.pressureMin;
      pressure = range <= 0 ? 0.5 : (event.pressure - event.pressureMin) / range;
      pressure = pressure.clamp(0.05, 1.0);
    }
    return InkPoint(pagePoint.dx, pagePoint.dy, pressure);
  }

  void _move(PointerMoveEvent event) {
    if (!_pointers.containsKey(event.pointer)) return;
    _pointers[event.pointer] = event.localPosition;

    if (_pointers.length >= 2 && _pinchStartDistance != null) {
      final d = _distanceBetweenFirstTwo();
      if (d != null && _pinchStartDistance! > 1) {
        setState(() {
          _scale = (_pinchStartScale * (d / _pinchStartDistance!)).clamp(0.8, 4.0);
        });
      }
      return;
    }

    if (_stylusDown && event.kind != PointerDeviceKind.stylus) return;

    if (widget.tool == 'hand' && _panFrom != null) {
      setState(() {
        _offset = _panStartOffset + (event.localPosition - _panFrom!);
      });
      return;
    }

    if (_erasing) {
      _eraseAt(event.localPosition);
      return;
    }

    final live = _live;
    if (live == null) return;
    final point = _point(_toPage(event.localPosition), event);
    final last = live.points.isEmpty ? null : live.points.last;
    if (last != null) {
      final d = math.sqrt(math.pow(point.x - last.x, 2) + math.pow(point.y - last.y, 2));
      if (d < 0.8) return;
    }
    setState(() {
      _live = live.copyWith(points: <InkPoint>[...live.points, point]);
    });
  }

  void _up(PointerUpEvent event) {
    _pointers.remove(event.pointer);
    if (event.kind == PointerDeviceKind.stylus) _stylusDown = false;
    if (_pointers.isEmpty) {
      _pinchStartDistance = null;
      _panFrom = null;
      _erasing = false;
    }
    final live = _live;
    _live = null;
    if (live != null && live.points.isNotEmpty) {
      widget.onStrokeEnd(live);
    }
    if (mounted) setState(() {});
  }

  void _cancel(PointerCancelEvent event) {
    _pointers.remove(event.pointer);
    if (event.kind == PointerDeviceKind.stylus) _stylusDown = false;
    if (_pointers.isEmpty) {
      _live = null;
      _erasing = false;
      _pinchStartDistance = null;
      _panFrom = null;
    }
    if (mounted) setState(() {});
  }

  double? _distanceBetweenFirstTwo() {
    if (_pointers.length < 2) return null;
    final values = _pointers.values.toList();
    return (values[0] - values[1]).distance;
  }

  void _eraseAt(Offset local) {
    final pagePoint = _toPage(local);
    for (final stroke in widget.strokes.reversed) {
      if (strokeHitsPoint(stroke, pagePoint, widget.eraserSize / 2)) {
        widget.onErase(stroke);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = MidadPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final fitted = _fit(constraints.biggest);
        final display = Size(fitted.width * _scale, fitted.height * _scale);
        _pageSize = display;
        final committed = widget.page.copyWith(strokes: widget.strokes);
        return ClipRect(
          child: Center(
            child: Transform.translate(
              offset: _offset,
              child: Container(
                width: display.width,
                height: display.height,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: Colors.black.withValues(alpha: palette.dark ? 0.55 : 0.16),
                      blurRadius: 26,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: _down,
                    onPointerMove: _move,
                    onPointerUp: _up,
                    onPointerCancel: _cancel,
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        RepaintBoundary(
                          child: CustomPaint(
                            painter: PagePainter(
                              page: committed,
                              palette: palette,
                              bgImage: widget.bgImage,
                            ),
                            size: display,
                          ),
                        ),
                        if (_live != null)
                          CustomPaint(
                            painter: _LiveInkPainter(_live!),
                            size: display,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LiveInkPainter extends CustomPainter {
  _LiveInkPainter(this.stroke);
  final Stroke stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / kPageSize.width;
    canvas.save();
    canvas.scale(scale);
    paintStroke(canvas, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LiveInkPainter old) => old.stroke != stroke;
}
