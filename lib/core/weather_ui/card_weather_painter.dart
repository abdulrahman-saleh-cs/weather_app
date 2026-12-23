import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'weather_theme.dart';

/// Paints what the weather leaves on one card. It may paint a little outside
/// the card (snow above it, drops below it).
class CardWeatherPainter extends CustomPainter {
  CardWeatherPainter({
    required this.fx,
    required this.clock,
    required this.radius,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final Set<Fx> fx;
  final Stopwatch clock;
  final double radius;

  static double _rand(int i, int salt) {
    final x = math.sin(i * 127.1 + salt * 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = clock.elapsedMicroseconds / 1e6;
    final r = math.min(radius, size.shortestSide / 2);
    // Different for every card size, so two cards never look identical.
    final seed = (size.width * 7 + size.height * 13).round();

    if (fx.contains(Fx.fog)) _mist(canvas, size, r, seed);
    if (fx.contains(Fx.drizzle)) _rain(canvas, size, r, seed, t, .5);
    if (fx.contains(Fx.rain)) _rain(canvas, size, r, seed, t, 1);
    if (fx.contains(Fx.heavyRain)) _rain(canvas, size, r, seed, t, 1.8);
    if (fx.contains(Fx.sleet)) {
      _rain(canvas, size, r, seed, t, .6);
      _snowPile(canvas, size, r, seed, t, .45);
    }
    if (fx.contains(Fx.snow)) _snowPile(canvas, size, r, seed, t, 1);
    if (fx.contains(Fx.hail)) _hail(canvas, size, r, seed, t);
    if (fx.contains(Fx.wind)) _gusts(canvas, size, r, seed, t);
  }

  /// The y of the card's top edge at [x] (it curves down at the corners).
  double _edge(double x, double width, double r) {
    final d = x < r ? r - x : (x > width - r ? x - (width - r) : 0.0);
    return r - math.sqrt(math.max(0, r * r - d * d));
  }

  /// The part of the top edge that is flat enough to hold something.
  (double, double) _ledge(Size s, double r) => (r * .3, s.width - r * .3);

  void _snowPile(Canvas c, Size s, double r, int seed, double t, double amount) {
    final (start, end) = _ledge(s, r);
    if (end <= start) return;

    // Grows from a thin dusting to full height in about 20 seconds.
    final grow = .25 + .75 * Curves.easeOut.transform((t / 20).clamp(0, 1));
    final depth = math.min(11.0, s.height * .18) * grow * amount;
    final phase = _rand(seed, 1) * math.pi * 2;

    double height(double x) {
      final k = (x - start) / (end - start);
      final taper = math.pow(math.sin(k * math.pi).abs(), .25).toDouble();
      final bumps =
          .78 + .14 * math.sin(x * .07 + phase) + .08 * math.sin(x * .19);
      return depth * taper * bumps;
    }

    final xs = <double>[for (var x = start; x < end; x += 4) x, end];
    final path = Path()..moveTo(start, _edge(start, s.width, r));
    for (final x in xs) {
      path.lineTo(x, _edge(x, s.width, r) - height(x));
    }
    for (final x in xs.reversed) {
      path.lineTo(x, _edge(x, s.width, r) + height(x) * .3);
    }
    path.close();

    c.drawPath(
      path.shift(const Offset(0, 2)),
      Paint()
        ..color = Colors.black.withValues(alpha: .12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    c.drawPath(path, Paint()..color = const Color(0xF2F4F8FF));
  }

  void _rain(Canvas c, Size s, double r, int seed, double t, double power) {
    final (start, end) = _ledge(s, r);
    if (end <= start) return;
    final paint = Paint();

    // Small splashes where drops hit the top edge.
    final splashes = math.max(2, (s.width / 28 * power).round());
    for (var i = 0; i < splashes; i++) {
      final cycle = t * (1.4 + _rand(i, 2)) + _rand(i, seed);
      final p = cycle % 1;
      if (p > .45) continue;
      final k = p / .45;
      final x = start + _rand(i + cycle.floor() * 31, seed) * (end - start);
      final y = _edge(x, s.width, r);
      paint.color = const Color(0xFFD6ECFF).withValues(alpha: .85 * (1 - k));
      for (final side in const [-1.0, 1.0]) {
        c.drawCircle(
          Offset(x + side * 7 * k, y - 16 * k * (1 - k) - 1),
          1.4 * (1 - k * .5),
          paint,
        );
      }
    }

    // Drops that gather under the card, stretch, then fall.
    final drips = math.max(1, (s.width / 110 * power).round());
    for (var i = 0; i < drips; i++) {
      final p = (t * (.25 + _rand(i, 5) * .2) * power + _rand(i, seed + 3)) % 1;
      final x = start + _rand(i, seed + 7) * (end - start);
      final bottom = s.height - _edge(x, s.width, r);
      final hanging = p < .7;
      final fall = hanging ? 0.0 : (p - .7) / .3;
      final size = hanging ? 1 + 1.6 * (p / .7) : 2.4;
      paint.color = const Color(0xFFBEE1FF).withValues(alpha: .8 * (1 - fall));
      c.drawOval(
        Rect.fromCenter(
          center: Offset(x, bottom + size + 22 * fall * fall),
          width: size * 1.7,
          height: size * (hanging ? 2.2 : 3),
        ),
        paint,
      );
    }
  }

  void _hail(Canvas c, Size s, double r, int seed, double t) {
    final (start, end) = _ledge(s, r);
    if (end <= start) return;
    final paint = Paint();
    final stones = math.max(2, (s.width / 45).round());
    for (var i = 0; i < stones; i++) {
      final cycle = t * (1.1 + _rand(i, 2) * .6) + _rand(i, seed);
      final p = cycle % 1;
      final n = i + cycle.floor() * 17;
      final hit = start + _rand(n, seed) * (end - start);
      final edge = _edge(hit, s.width, r);
      var x = hit;
      var y = 0.0;
      if (p < .35) {
        final k = p / .35; // falling
        y = edge - 34 * (1 - k * k);
      } else {
        final k = (p - .35) / .65; // bouncing away
        x += (_rand(n, 4) - .5) * 40 * k;
        y = edge - 18 * math.sin(k * math.pi) + 6 * k * k;
      }
      paint.color = const Color(0xFFEFF7FF).withValues(
        alpha: p < .8 ? .95 : .95 * (1 - p) / .2,
      );
      c.drawCircle(Offset(x, y - 2), 2 + _rand(i, 6) * 1.2, paint);
    }
  }

  void _gusts(Canvas c, Size s, double r, int seed, double t) {
    final paint = Paint()
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final p = (t * (.5 + _rand(i, 2) * .3) + _rand(i, seed)) % 1;
      final x = p * s.width;
      final y = _edge(x, s.width, r) - 3 - i * 3;
      paint.color = Colors.white.withValues(alpha: .7 * math.sin(p * math.pi));
      c.drawLine(Offset(x, y), Offset(math.min(x + 24, s.width), y), paint);
    }
  }

  /// Fog leaves tiny still droplets on the glass.
  void _mist(Canvas c, Size s, double r, int seed) {
    final paint = Paint()..color = Colors.white.withValues(alpha: .28);
    final count = math.min(60, (s.width * s.height / 900).round());
    c.save();
    c.clipRRect(RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(r)));
    for (var i = 0; i < count; i++) {
      c.drawCircle(
        Offset(_rand(i, seed) * s.width, _rand(i, seed + 1) * s.height),
        .6 + _rand(i, 3) * 1.3,
        paint,
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(CardWeatherPainter old) =>
      old.fx != fx || old.radius != radius;
}
