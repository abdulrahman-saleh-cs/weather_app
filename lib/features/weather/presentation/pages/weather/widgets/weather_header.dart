import 'package:weather_app/core/weather_ui/hover_effect.dart';
import 'package:weather_app/features/tour/presentation/manager/tour_cubit.dart';
import 'package:weather_app/features/tour/presentation/widgets/tour_target.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/theme/theme.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';
import 'package:weather_app/features/settings/settings.dart';

class WeatherHeader extends StatelessWidget {
  const WeatherHeader({
    super.key,
    required this.cityName,
    this.onCityTap,
    this.onBellTap,
    this.onSettingsTap,
    this.onRefreshTap,
    this.alertCount = 0,
  });
  final String cityName;
  final VoidCallback? onCityTap;
  final VoidCallback? onBellTap;

  /// The gear on the far right. Opens the settings.
  final VoidCallback? onSettingsTap;

  /// When set, a refresh button is shown (used on tablet / desktop).
  final Future<void> Function()? onRefreshTap;

  /// Number of active alerts. The bell shows a badge only when this is above 0.
  final int alertCount;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      TourTarget(
        step: TourStep.city,
        child: HoverEffect(
scale: 1.05,
child: GestureDetector(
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
),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _buttonGap,
        children: [
          if (onRefreshTap != null) _RefreshButton(onTap: onRefreshTap!),
          TourTarget(
            step: TourStep.alerts,
            child: _AlertsBell(onTap: onBellTap, count: alertCount),
          ),
          TourTarget(
            step: TourStep.settings,
            child: Semantics(
            button: true,
            label: context.l10n.settings,
            child: HoverEffect(
tooltip: context.l10n.settings,
child: GestureDetector(
              onTap: onSettingsTap,
              child: const GlassCard(
                radius: 99,
                padding: EdgeInsets.all(_buttonPadding),
                child: Icon(
                  Icons.settings_rounded,
                  color: Colors.white,
                  size: _iconSize,
                ),
              ),
            ),
),
          ),
          ),
        ],
      ),
    ],
  );
}

/// Reloads the weather. The icon spins until the reload has finished.
class _RefreshButton extends StatefulWidget {
  const _RefreshButton({required this.onTap});

  final Future<void> Function() onTap;

  @override
  State<_RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends State<_RefreshButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  bool _loading = false;

  Future<void> _reload() async {
    if (_loading) return; // a second click while loading does nothing
    _loading = true;
    _spin.repeat();
    try {
      await widget.onTap();
    } finally {
      _loading = false;
      // Finish the current turn, so even a very fast reload is visible.
      if (mounted) _spin.forward();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HoverEffect(
    tooltip: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
    child: GestureDetector(
      onTap: _reload,
      child: GlassCard(
        radius: 99,
        padding: const EdgeInsets.all(_buttonPadding),
        child: RotationTransition(
          turns: _spin,
          child: const Icon(
            Icons.refresh_rounded,
            color: Colors.white,
            size: _iconSize,
          ),
        ),
      ),
    ),
  );
}

// The round buttons on the right are 44 px wide (22 px icon + 11 px around
// it), with 10 px between them.
const double _iconSize = 22;
const double _buttonPadding = 11;
const double _buttonGap = 10;

/// The bell. While "Weather alerts" is off in the settings it stays in place
/// but does nothing and shows no number.
class _AlertsBell extends StatelessWidget {
  const _AlertsBell({required this.onTap, required this.count});

  final VoidCallback? onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    final alertsOn = context.select(
      (SettingsCubit c) => c.state.settings.weatherAlertsEnabled,
    );
    return HoverEffect(
enabled: alertsOn,
tooltip: context.l10n.notifications,
child: GestureDetector(
      onTap: alertsOn ? onTap : null,
      child: _RingingBell(count: alertsOn ? count : 0),
    ),
);
  }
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
    builder: (_, _) {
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
        padding: const EdgeInsets.all(_buttonPadding),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Transform.rotate(
              angle: angle,
              alignment: Alignment.topCenter,
              child: const Icon(
                Icons.notifications_rounded,
                color: Colors.white,
                size: _iconSize,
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
