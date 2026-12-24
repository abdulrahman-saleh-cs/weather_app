import 'dart:ui';
import 'package:flutter/material.dart';
import 'card_weather.dart';
import 'card_weather_painter.dart';
import 'card_weather_surface.dart';
import 'weather_theme.dart';

/// Frosted-glass container: blur + light gradient fill + highlight border.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.weatherEffects = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Whether the weather may land on this card.
  final bool weatherEffects;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: .26),
                  Colors.white.withValues(alpha: .08),
                ],
              ),
              border: Border.all(color: Colors.white.withValues(alpha: .3)),
            ),
            child: child,
          ),
        ),
      ),
    );

    final weather = weatherEffects ? CardWeatherScope.maybeOf(context) : null;
    if (weather == null) return card;

    return _WeatherPane(
      weather: weather,
      radius: radius,
      child: card,
    );
  }
}

/// A card under the weather. A finger dragged across it wipes the glass.
class _WeatherPane extends StatefulWidget {
  const _WeatherPane({
    required this.weather,
    required this.radius,
    required this.child,
  });

  final CardWeatherScope weather;
  final double radius;
  final Widget child;

  @override
  State<_WeatherPane> createState() => _WeatherPaneState();
}

class _WeatherPaneState extends State<_WeatherPane> {
  final WeatherSurface _surface = WeatherSurface();

  /// A Listener only watches the finger, so taps and scrolling keep working.
  void _wipe(PointerMoveEvent event) {
    final box = context.findRenderObject() as RenderBox?;
    final fx = widget.weather.fx;
    if (box == null || fx.isEmpty) return;
    final t = widget.weather.clock.elapsedMicroseconds / 1e6;
    final to = box.globalToLocal(event.position);
    final dx = event.delta.dx;

    if (_surface.wipes.length > 150) _surface.wipes.removeAt(0);
    _surface.wipes.add(
      WipePoint(from: to - event.delta, to: to, time: t),
    );

    final nearTop = to.dy < 30;
    if (nearTop && (fx.contains(Fx.snow) || fx.contains(Fx.sleet))) {
      final r = widget.radius.clamp(0, box.size.shortestSide / 2);
      _surface.push(to, dx, r * .3, t);
    }
    // One piece every few moves is enough.
    if (_surface.wipes.length % 3 != 0) return;
    final wet =
        fx.contains(Fx.drizzle) ||
        fx.contains(Fx.rain) ||
        fx.contains(Fx.heavyRain) ||
        fx.contains(Fx.sleet);
    if (wet && box.size.shortestSide >= 56) {
      _surface.knock(BitKind.water, to, Offset(dx * 3, 15), t, 2.8);
    }
    if (nearTop && fx.contains(Fx.hail)) {
      _surface.knock(BitKind.hail, Offset(to.dx, 0), Offset(dx * 8, -90), t, 2.5);
    }
  }

  @override
  Widget build(BuildContext context) {
    final weather = widget.weather;
    // The Stack stays even with no weather, so the card's child keeps its
    // state (e.g. a text field) when the effect turns on or off.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerMove: _wipe,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          widget.child,
          if (weather.fx.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: CardWeatherPainter(
                      fx: weather.fx,
                      clock: weather.clock,
                      radius: widget.radius,
                      surface: _surface,
                      repaint: weather.ticker,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
