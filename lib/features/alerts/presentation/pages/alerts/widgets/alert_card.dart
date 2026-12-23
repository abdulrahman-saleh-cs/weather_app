import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/settings/presentation/manager/manager.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import '../../../mappers/alert_texts.dart';

class AlertCard extends StatelessWidget {
  const AlertCard({
    super.key,
    required this.alert,
    required this.now,
    this.whenOverride,
  });

  final AlertEntity alert;
  final DateTime now;

  /// Replaces the time text (used for alerts that are already over).
  final String? whenOverride;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (tempUnit, windUnit) = context.select(
      (SettingsCubit c) => (
        c.state.settings.temperatureUnit,
        c.state.settings.windSpeedUnit,
      ),
    );
    final text = alertTextFor(
      l,
      alert,
      tempUnit: tempUnit,
      windUnit: windUnit,
    );
    final color = severityColor(alert.severity);
    final showStrip = alert.type.hasStrip && alert.values.length >= 5;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 14,
            children: [
              _IconTile(
                icon: alertIcon(alert.type),
                colors: alertTileColors(alert),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Pill(label: severityLabel(l, alert.severity), color: color),
                    const SizedBox(height: 6),
                    Text(
                      text.title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      whenOverride ?? alertWhen(l, alert, now),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.white.withValues(alpha: .68),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            text.detail,
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              color: Colors.white.withValues(alpha: .88),
            ),
          ),
          if (showStrip) ...[
            const SizedBox(height: 12),
            _Strip(values: alert.values, color: color),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StripLabel(clockLabel(l, alert.stripStart)),
                _StripLabel(
                  clockLabel(
                    l,
                    alert.stripStart.add(Duration(hours: alert.values.length)),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .07),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              text.tip,
              style: TextStyle(
                fontSize: 14,
                height: 1.4,
                color: Colors.white.withValues(alpha: .9),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, required this.colors});
  final IconData icon;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) => Container(
    width: 52,
    height: 52,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ),
    ),
    child: Icon(icon, size: 28, color: const Color(0xFF14123F)),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      label,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: color),
    ),
  );
}

class _Strip extends StatelessWidget {
  const _Strip({required this.values, required this.color});
  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final top = values.reduce((a, b) => a > b ? a : b);
    return SizedBox(
      height: 36,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: [
          for (final v in values)
            Expanded(
              child: Container(
                height: top <= 0
                    ? 4
                    : (v / top * 36).clamp(4.0, 36.0).toDouble(),
                decoration: BoxDecoration(
                  color: top > 0 && v >= top * .8
                      ? color
                      : Colors.white.withValues(alpha: .28),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StripLabel extends StatelessWidget {
  const _StripLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: .66)),
  );
}
