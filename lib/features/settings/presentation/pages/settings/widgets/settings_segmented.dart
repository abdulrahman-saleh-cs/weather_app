import 'package:weather_app/core/weather_ui/hover_effect.dart';
import 'package:flutter/material.dart';
import 'settings_style.dart';

/// Two or three choices side by side. The selected one has a blue tint, white
/// text and a thin bright edge.
class SettingsSegmented<T> extends StatelessWidget {
  const SettingsSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  /// The value of each choice and the text shown for it.
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SettingsStyle.segmentTrack,
        borderRadius: BorderRadius.circular(SettingsStyle.segmentRadius + 3),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            for (final (value, label) in options)
              _Segment(
                label: label,
                selected: value == selected,
                onTap: () => onChanged(value),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: HoverEffect(
        scale: 1.05,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            constraints: const BoxConstraints(minWidth: 44),
            height: SettingsStyle.segmentHeight,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? SettingsStyle.segmentSelectedFill
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(SettingsStyle.segmentRadius),
              border: Border.all(
                color: selected
                    ? SettingsStyle.segmentSelectedEdge
                    : Colors.transparent,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : SettingsStyle.helperText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
