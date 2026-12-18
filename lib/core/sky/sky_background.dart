import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';
import 'sky_cubit.dart';

/// How much the sky is darkened behind a screen's content.
enum SkyScrim {
  /// The weather screen: the sky exactly as it is.
  none,

  /// Screens with coloured cards (cities).
  soft,

  /// Screens with lots of text on the sky (notifications).
  strong,
}

/// The animated sky of the selected city. Every screen uses this, so they all
/// show the same weather. When the sky changes (another city, another hour) it
/// morphs, it never cuts.
class SkyBackground extends StatelessWidget {
  const SkyBackground({super.key, this.scrim = SkyScrim.none});

  final SkyScrim scrim;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SkyCubit, SkyState>(
      builder: (context, sky) {
        final theme = sky.theme;
        return Stack(
          fit: StackFit.expand,
          children: [
            AnimatedWeatherBackground(theme: theme),
            if (scrim != SkyScrim.none) _Scrim(theme: theme, strength: scrim),
          ],
        );
      },
    );
  }
}

/// A navy veil. It is light over dark skies and stronger over bright ones, so
/// white text stays readable on every sky.
class _Scrim extends StatelessWidget {
  const _Scrim({required this.theme, required this.strength});

  final WeatherTheme theme;
  final SkyScrim strength;

  /// 0 for a dark sky, 1 for a bright one.
  double get _brightness {
    final colors = theme.gradient;
    final average =
        colors.map((c) => c.computeLuminance()).reduce((a, b) => a + b) /
        colors.length;
    return (average / .35).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final strong = strength == SkyScrim.strong;
    // [dark sky, bright sky] for the top and the bottom of the screen.
    final top = strong ? (.55, .66) : (.10, .50);
    final bottom = strong ? (.80, .86) : (.20, .62);

    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _brightness),
        duration: const Duration(milliseconds: 1200),
        builder: (context, t, _) => DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0xFF0A0D26).withValues(alpha: _mix(top, t)),
                const Color(0xFF0E1234).withValues(alpha: _mix(bottom, t)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static double _mix((double, double) range, double t) =>
      range.$1 + (range.$2 - range.$1) * t;
}
