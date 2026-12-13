import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../ink/page_painter.dart';
import 'widgets/midad_widgets.dart';

/// Everything the pen shelf can change.
class PenState {
  const PenState({
    this.tool = 'pen',
    this.ink = const Color(0xFF1B1A17),
    this.penWidth = 3.4,
    this.highlighterWidth = 26,
    this.eraserSize = 26,
    this.opacity = 1,
  });

  final String tool;
  final Color ink;
  final double penWidth;
  final double highlighterWidth;
  final double eraserSize;
  final double opacity;

  double get activeWidth => tool == 'highlighter' ? highlighterWidth : penWidth;

  PenState copyWith({
    String? tool,
    Color? ink,
    double? penWidth,
    double? highlighterWidth,
    double? eraserSize,
    double? opacity,
  }) {
    return PenState(
      tool: tool ?? this.tool,
      ink: ink ?? this.ink,
      penWidth: penWidth ?? this.penWidth,
      highlighterWidth: highlighterWidth ?? this.highlighterWidth,
      eraserSize: eraserSize ?? this.eraserSize,
      opacity: opacity ?? this.opacity,
    );
  }
}

Future<void> showPenSheet(
  BuildContext context, {
  required PenState state,
  required ValueChanged<PenState> onChanged,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _PenSheet(state: state, onChanged: onChanged),
  );
}

class _PenSheet extends StatefulWidget {
  const _PenSheet({required this.state, required this.onChanged});
  final PenState state;
  final ValueChanged<PenState> onChanged;

  @override
  State<_PenSheet> createState() => _PenSheetState();
}

class _PenSheetState extends State<_PenSheet> {
  late PenState _state = widget.state;

  void _update(PenState next) {
    setState(() => _state = next);
    widget.onChanged(next);
  }

  static const List<double> _penSizes = <double>[1.4, 2.4, 3.4, 5.0, 7.5];
  static const List<double> _highlightSizes = <double>[14, 22, 30, 40, 52];

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final p = MidadPalette.of(context);
    final isHighlighter = _state.tool == 'highlighter';
    final isEraser = _state.tool == 'eraser';
    final sizes = isHighlighter ? _highlightSizes : _penSizes;

    return MidadSheet(
      title: l.tool,
      action: SoftIconButton(
        icon: Icons.check_rounded,
        filled: true,
        onTap: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              _ToolPill(
                icon: Icons.edit_rounded,
                label: l.pen,
                selected: _state.tool == 'pen',
                onTap: () => _update(_state.copyWith(tool: 'pen')),
              ),
              const SizedBox(width: 8),
              _ToolPill(
                icon: Icons.brush_rounded,
                label: l.highlighter,
                selected: _state.tool == 'highlighter',
                onTap: () => _update(_state.copyWith(tool: 'highlighter', opacity: 0.38)),
              ),
              const SizedBox(width: 8),
              _ToolPill(
                icon: Icons.auto_fix_normal_rounded,
                label: l.eraser,
                selected: _state.tool == 'eraser',
                onTap: () => _update(_state.copyWith(tool: 'eraser')),
              ),
            ],
          ),
          const SizedBox(height: 20),
          OverlineText(l.size.toUpperCase()),
          const SizedBox(height: 10),
          if (isEraser)
            Row(
              children: <Widget>[
                Expanded(
                  child: Slider(
                    value: _state.eraserSize,
                    min: 12,
                    max: 60,
                    onChanged: (v) => _update(_state.copyWith(eraserSize: v)),
                  ),
                ),
                NumText('${_state.eraserSize.round()}', size: 12),
              ],
            )
          else
            Row(
              children: <Widget>[
                for (final size in sizes) ...<Widget>[
                  Expanded(
                    child: _SizeTile(
                      selected: (isHighlighter ? _state.highlighterWidth : _state.penWidth) == size,
                      onTap: () => _update(isHighlighter
                          ? _state.copyWith(highlighterWidth: size)
                          : _state.copyWith(penWidth: size)),
                      child: StrokeSample(
                        tool: _state.tool,
                        color: _state.ink,
                        width: size,
                        opacity: isHighlighter ? 0.38 : _state.opacity,
                        height: 30,
                      ),
                    ),
                  ),
                  if (size != sizes.last) const SizedBox(width: 6),
                ],
              ],
            ),
          const SizedBox(height: 20),
          OverlineText(l.colors.toUpperCase()),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              for (final color in MidadPalette.inks)
                GestureDetector(
                  onTap: () => _update(_state.copyWith(ink: color)),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _state.ink.toARGB32() == color.toARGB32() ? p.accent : p.line,
                        width: _state.ink.toARGB32() == color.toARGB32() ? 2.5 : 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (!isEraser) ...<Widget>[
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                OverlineText(l.opacity.toUpperCase()),
                const Spacer(),
                NumText('${(_state.opacity * 100).round()}%', size: 12),
              ],
            ),
            Slider(
              value: _state.opacity,
              min: 0.1,
              max: 1,
              onChanged: (v) => _update(_state.copyWith(opacity: v)),
            ),
          ],
        ],
      ),
    );
  }
}

class _ToolPill extends StatelessWidget {
  const _ToolPill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: selected ? p.ink : p.surfaceAlt,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 16, color: selected ? p.desk : p.inkSoft),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: MidadTheme.arabicFont,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? p.desk : p.inkSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SizeTile extends StatelessWidget {
  const _SizeTile({required this.selected, required this.onTap, required this.child});

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? p.accentSoft : p.surfaceAlt,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? p.accent : Colors.transparent, width: 1.5),
        ),
        child: child,
      ),
    );
  }
}
