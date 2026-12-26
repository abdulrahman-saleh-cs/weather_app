import 'package:flutter/material.dart';

/// Makes a clickable element answer the mouse: a hand cursor and a slight
/// growth. [tooltip] is for buttons that show only an icon.
/// Touch screens are not affected.
class HoverEffect extends StatefulWidget {
  const HoverEffect({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = 1.08,
    this.tooltip,
  });

  final Widget child;
  final bool enabled;
  final double scale;
  final String? tooltip;

  @override
  State<HoverEffect> createState() => _HoverEffectState();
}

class _HoverEffectState extends State<HoverEffect> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final child = MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: widget.enabled && _hovered ? widget.scale : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
    final tooltip = widget.tooltip;
    if (tooltip == null || !widget.enabled) return child;
    return Tooltip(message: tooltip, child: child);
  }
}
