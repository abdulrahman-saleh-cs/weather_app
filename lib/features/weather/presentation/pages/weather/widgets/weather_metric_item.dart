import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';

/// One glass tile: coloured icon chip, bold value, small label.
class WeatherMetricItem extends StatelessWidget {
  const WeatherMetricItem({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value, label;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    // A screen reader reads one phrase ("Snow chance, 80%") instead of the
    // number and the label separately.
    child: Semantics(
      container: true,
      label: '$label, $value',
      child: ExcludeSemantics(
        child: GlassCard(
          radius: 20,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .28),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 19, color: color),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              // Bigger and brighter than before, and it shrinks to fit instead
              // of breaking in the middle of a word at large text sizes.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: .5,
                    color: Color(0xE6FFFFFF),
                  ).arabicSafe(context),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
