import 'package:flutter/material.dart';

import '../../core/theme.dart';

class MidadChip extends StatelessWidget {
  const MidadChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.leading,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? leading;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Material(
      color: selected ? p.ink : p.surface,
      borderRadius: BorderRadius.circular(MidadRadius.chip),
      child: InkWell(
        borderRadius: BorderRadius.circular(MidadRadius.chip),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (leading != null) ...<Widget>[leading!, const SizedBox(width: 7)],
              Text(
                label,
                style: TextStyle(
                  fontFamily: MidadTheme.arabicFont,
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? p.desk : p.ink,
                ),
              ),
              if (count != null) ...<Widget>[
                const SizedBox(width: 6),
                NumText(
                  '$count',
                  size: 11.5,
                  color: selected ? p.desk.withValues(alpha: 0.7) : p.inkSoft,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 12),
      child: Row(
        children: <Widget>[
          OverlineText(title.toUpperCase()),
          const SizedBox(width: 12),
          Expanded(child: Container(height: 1, color: p.line)),
          if (trailing != null) ...<Widget>[const SizedBox(width: 12), trailing!],
        ],
      ),
    );
  }
}

class SoftIconButton extends StatelessWidget {
  const SoftIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.size = 42,
    this.iconSize = 20,
    this.filled = false,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final double size;
  final double iconSize;
  final bool filled;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    final bg = filled ? p.ink : p.surface;
    final fg = color ?? (filled ? p.desk : p.ink);
    final button = Material(
      color: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: iconSize, color: fg),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class CoverSwatch extends StatelessWidget {
  const CoverSwatch({
    super.key,
    required this.color,
    this.selected = false,
    this.onTap,
    this.size = 34,
  });
  final Color color;
  final bool selected;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? p.accent : Colors.transparent,
            width: 2.5,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 6,
                offset: const Offset(0, 2)),
          ],
        ),
      ),
    );
  }
}

/// Sheet scaffold with a drag handle and a title row.
class MidadSheet extends StatelessWidget {
  const MidadSheet({
    super.key,
    required this.title,
    required this.child,
    this.action,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 24),
  });

  final String title;
  final Widget child;
  final Widget? action;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final p = MidadPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: 10),
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: p.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(title, style: Theme.of(context).textTheme.titleLarge),
                ),
                ?action,
              ],
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}
