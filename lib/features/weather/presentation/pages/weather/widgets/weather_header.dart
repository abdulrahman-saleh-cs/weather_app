import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:weather_app/core/theme/theme.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';

class WeatherHeader extends StatelessWidget {
  const WeatherHeader({
    super.key,
    required this.cityName,
    this.onCityTap,
    this.onBellTap,
    this.onRefreshTap,
    this.alertCount = 0,
  });
  final String cityName;
  final VoidCallback? onCityTap;
  final VoidCallback? onBellTap;

  /// When set, a refresh button is shown (used on tablet / desktop).
  final VoidCallback? onRefreshTap;

  /// Number of active alerts. The bell shows a badge only when this is above 0.
  final int alertCount;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      GestureDetector(
        onTap: onCityTap,
        child: GlassCard(
          radius: 99,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 6),
              Text(cityName, style: AppTextStyles.bodyLarge),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (onRefreshTap != null)
            GestureDetector(
              onTap: onRefreshTap,
              child: const GlassCard(
                radius: 99,
                padding: EdgeInsets.all(10),
                child: Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          GestureDetector(
            onTap: onBellTap,
            child: _RingingBell(count: alertCount),
          ),
        ],
      ),
    ],
  );
}

class _RingingBell extends StatefulWidget {
  const _RingingBell({required this.count});
  final int count;

  @override
  State<_RingingBell> createState() => _RingingBellState();
}

class _RingingBellState extends State<_RingingBell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, __) {
      final hasAlerts = widget.count > 0;
      final v = _c.value;
      final k = ((v - .88) / .11).clamp(0.0, 1.0);
      final angle = (hasAlerts && v > .88 && v < .99)
          ? math.sin(k * math.pi * 4) * .28 * (1 - k)
          : 0.0;
      final pulse = (math.sin(v * math.pi * 5) + 1) / 2;
      const red = Color(0xFFFF5A5F);
      return GlassCard(
        radius: 99,
        padding: const EdgeInsets.all(10),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Transform.rotate(
              angle: angle,
              alignment: Alignment.topCenter,
              child: const Icon(
                Icons.notifications_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            if (hasAlerts)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 16,
                    minHeight: 16,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: red,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: Colors.white54, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: red.withValues(alpha: .6 * (1 - pulse)),
                        blurRadius: 8 * pulse,
                        spreadRadius: 3 * pulse,
                      ),
                    ],
                  ),
                  child: Text(
                    widget.count > 9 ? '9+' : '${widget.count}',
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
