import 'dart:ui';
import 'package:flutter/material.dart';
import 'card_weather.dart';
import 'card_weather_painter.dart';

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

    // The Stack stays even with no weather, so the card's child keeps its
    // state (e.g. a text field) when the effect turns on or off.
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        card,
        if (weather.fx.isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: CardWeatherPainter(
                    fx: weather.fx,
                    clock: weather.clock,
                    radius: radius,
                    repaint: weather.ticker,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
