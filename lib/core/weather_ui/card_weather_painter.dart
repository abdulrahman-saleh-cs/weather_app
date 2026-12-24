import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'card_weather_surface.dart';
import 'weather_theme.dart';

/// Paints what the weather leaves on one card. It may paint a little outside
/// the card (snow above it, drops below it).
class CardWeatherPainter extends CustomPainter {
  CardWeatherPainter({
    required this.fx,
    required this.clock,
    required this.radius,
    required this.surface,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final Set<Fx> fx;
  final Stopwatch clock;
  final double radius;
  final WeatherSurface surface;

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

    final sleet = fx.contains(Fx.sleet);
    final amount = fx.contains(Fx.snow) ? 1.0 : (sleet ? .45 : 0.0);
    final depth = math.min(11.0, size.height * .18) * amount;
    final (start, end) = _ledge(size, r);
    surface.settle(t, end - start, depth);

    // The face has its own layer, so wiping removes only what is on it.
    final wiping = surface.wipes.isNotEmpty;
    if (wiping) canvas.saveLayer(Offset.zero & size, Paint());
    if (size.shortestSide >= 56) {
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r)),
      );
      _glass(canvas, size, seed, t);
      canvas.restore();
    }
    if (fx.contains(Fx.fog)) _mist(canvas, size, r, seed);
    if (wiping) {
      _erase(canvas, t);
      canvas.restore();
    }

    if (fx.contains(Fx.drizzle)) _rain(canvas, size, r, seed, t, .5);
    if (fx.contains(Fx.rain)) _rain(canvas, size, r, seed, t, 1);
    if (fx.contains(Fx.heavyRain)) _rain(canvas, size, r, seed, t, 1.8);
    if (sleet) _rain(canvas, size, r, seed, t, .6);
    if (amount > 0) _snowPile(canvas, size, r);
    if (fx.contains(Fx.hail)) _hail(canvas, size, r, seed, t);
    if (fx.contains(Fx.wind)) _gusts(canvas, size, r, seed, t);
    _falling(canvas, t);
  }

  /// Stays clean for a while, then the weather slowly comes back.
  void _erase(Canvas c, double t) {
    final paths = [Path(), Path(), Path()];
    for (final w in surface.wipes) {
      final age = ((t - w.time) / WipePoint.lifetime).clamp(0.0, .99);
      paths[(age * 3).floor()]
        ..moveTo(w.from.dx, w.from.dy)
        ..lineTo(w.to.dx, w.to.dy);
    }
    const strength = [1.0, .75, .35];
    for (var i = 0; i < 3; i++) {
      c.drawPath(
        paths[i],
        Paint()
          ..style = PaintingStyle.stroke
          ..blendMode = BlendMode.dstOut
          ..strokeWidth = 30
          ..strokeCap = StrokeCap.round
          ..color = Colors.black.withValues(alpha: strength[i])
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
  }

  /// What sticks to the face of the pane.
  void _glass(Canvas c, Size s, int seed, double t) {
    final power = fx.contains(Fx.heavyRain)
        ? 1.7
        : fx.contains(Fx.rain)
        ? 1.0
        : fx.contains(Fx.drizzle) || fx.contains(Fx.sleet)
        ? .55
        : 0.0;
    if (power > 0) {
      _beads(c, s, seed, t, power);
      _runners(c, s, seed, t, power);
    }
    if (fx.contains(Fx.snow) || fx.contains(Fx.sleet)) {
      _frost(c, s, t);
      _stuckFlakes(c, s, seed, t);
    }
  }

  /// Drawn once, then reused for every drop.
  static final ui.Image _sprite = _makeSprite();

  /// A drop works like a tiny lens: darker at the top, brighter at the bottom,
  /// with one sharp glint.
  static ui.Image _makeSprite() {
    final recorder = ui.PictureRecorder();
    final c = Canvas(recorder);
    const rect = Rect.fromLTWH(4, 2, 40, 46);
    c.drawOval(
      rect.shift(const Offset(0, 7)),
      Paint()..color = Colors.black.withValues(alpha: .16),
    );
    c.drawOval(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          const [Color(0x570A1630), Color(0x14FFFFFF), Color(0x8CFFFFFF)],
          const [0, .55, 1],
        ),
    );
    c.drawCircle(const Offset(17, 16), 4.5, Paint()..color = Colors.white);
    return recorder.endRecording().toImageSync(48, 56);
  }

  void _drop(Canvas c, Offset o, double d, double alpha) {
    if (alpha <= 0 || d <= 0) return;
    c.drawImageRect(
      _sprite,
      const Rect.fromLTWH(0, 0, 48, 56),
      Rect.fromLTWH(o.dx - d * 1.2, o.dy - d * 1.25, d * 2.4, d * 2.8),
      Paint()
        ..color = Colors.white.withValues(alpha: math.min(1, alpha))
        ..filterQuality = FilterQuality.low,
    );
  }

  /// Still drops that land, stay a while and dry.
  void _beads(Canvas c, Size s, int seed, double t, double power) {
    final count = math.min(45, (s.width * s.height / 1500 * power).round());
    for (var i = 0; i < count; i++) {
      final cycle = t / (5 + _rand(i, 2) * 7) + _rand(i, seed);
      final p = cycle % 1;
      final n = i + cycle.floor() * 53;
      final alpha = math.min(1.0, math.min(p * 25, (1 - p) * 4));
      _drop(
        c,
        Offset(_rand(n, seed) * s.width, _rand(n, seed + 1) * s.height),
        1 + math.pow(_rand(n, 3), 2) * 2.8,
        alpha,
      );
    }
  }

  /// Heavy drops that hang, then slide down in jerks and leave a wet trail.
  void _runners(Canvas c, Size s, int seed, double t, double power) {
    final count = math.max(1, (s.width / 120 * power).round());
    for (var i = 0; i < count; i++) {
      final cycle = t * (.13 + _rand(i, 8) * .1) * power + _rand(i, seed + 9);
      final p = cycle % 1;
      final n = i + cycle.floor() * 29;
      final x0 = 8 + _rand(n, seed + 2) * math.max(0, s.width - 16);
      double xAt(double y) => x0 + math.sin(y * .09 + n) * 2.2;
      // The first 30% of the cycle it only grows.
      final k = ((p - .3) / .7).clamp(0.0, 1.0);
      final slide = (k * k + math.sin(k * math.pi * 8) * .012).clamp(0.0, 1.0);
      final top = s.height * _rand(n, seed + 4) * .35;
      final y = top + slide * (s.height + 12 - top);

      if (y - top > 2) {
        final trail = Path()..moveTo(xAt(top), top);
        for (var v = top + 4; v < y; v += 4) {
          trail.lineTo(xAt(v), v);
        }
        c.drawPath(
          trail,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..strokeCap = StrokeCap.round
            ..shader = ui.Gradient.linear(Offset(0, top), Offset(0, y), [
              Colors.white.withValues(alpha: 0),
              Colors.white.withValues(alpha: .24),
            ]),
        );
        for (var v = top + 9; v < y - 8; v += 13) {
          _drop(c, Offset(xAt(v), v), 1.1, .7);
        }
      }
      _drop(c, Offset(xAt(y), y), 2.4 + 2 * math.min(1, p / .3), 1);
    }
  }

  /// Frost creeping in from the edges.
  void _frost(Canvas c, Size s, double t) {
    final grow = (t / 30).clamp(0.0, 1.0);
    final rect = Offset.zero & s;
    c.drawRect(
      rect.deflate(3),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6 + 10 * grow
        ..color = Colors.white.withValues(alpha: .1 + .16 * grow)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  /// Flakes hit the glass, then melt into a drop of water.
  void _stuckFlakes(Canvas c, Size s, int seed, double t) {
    final count = math.min(14, (s.width * s.height / 3500).round());
    for (var i = 0; i < count; i++) {
      final cycle = t / (4 + _rand(i, 2) * 4) + _rand(i, seed);
      final p = cycle % 1;
      final n = i + cycle.floor() * 41;
      final o = Offset(
        _rand(n, seed + 5) * s.width,
        _rand(n, seed + 6) * s.height,
      );
      final size = 2.5 + _rand(n, 3) * 2.5;
      if (p < .6) {
        final arm = size * (1 - p * .5);
        final paint = Paint()
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: math.min(1, p * 20) * .85);
        for (var a = 0; a < 3; a++) {
          final v = Offset.fromDirection(a * math.pi / 3 + n, arm);
          c.drawLine(o - v, o + v, paint);
        }
      } else {
        _drop(c, o, size * .55, (1 - p) / .4);
      }
    }
  }

  /// The y of the card's top edge at [x] (it curves down at the corners).
  double _edge(double x, double width, double r) {
    final d = x < r ? r - x : (x > width - r ? x - (width - r) : 0.0);
    return r - math.sqrt(math.max(0, r * r - d * d));
  }

  /// The part of the top edge that is flat enough to hold something.
  (double, double) _ledge(Size s, double r) => (r * .3, s.width - r * .3);

  /// Draws the snow as it lies now, including heaps the finger pushed.
  void _snowPile(Canvas c, Size s, double r) {
    final (start, end) = _ledge(s, r);
    final snow = surface.snow;
    if (end <= start || snow.length < 2) return;
    final step = (end - start) / (snow.length - 1);
    double x(int i) => start + i * step;

    final path = Path()..moveTo(start, _edge(start, s.width, r));
    for (var i = 0; i < snow.length - 1; i++) {
      final y = _edge(x(i), s.width, r) - snow[i];
      final next = _edge(x(i + 1), s.width, r) - snow[i + 1];
      path.quadraticBezierTo(x(i), y, (x(i) + x(i + 1)) / 2, (y + next) / 2);
    }
    for (var i = snow.length - 1; i >= 0; i--) {
      final under = math.min(3.5, snow[i] * .35);
      path.lineTo(x(i), _edge(x(i), s.width, r) + under);
    }
    path.close();

    c.drawPath(
      path.shift(const Offset(0, 2.5)),
      Paint()..color = const Color(0x2E0A1630),
    );
    c.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -11),
          const Offset(0, 4),
          const [Color(0xFFFFFFFF), Color(0xFFC3D6F0)],
        ),
    );
    // Grain: small glints and hollows, so it does not look like paint.
    final light = Paint()..color = Colors.white;
    final shade = Paint()..color = const Color(0x557A98C4);
    for (var i = 1; i < snow.length - 1; i++) {
      if (snow[i] < 3) continue;
      final y = _edge(x(i), s.width, r) - snow[i] * _rand(i, 12) * .8;
      c.drawCircle(Offset(x(i), y), .9, i.isEven ? shade : light);
    }
  }

  /// Snow clumps, water and hail knocked loose by the finger.
  void _falling(Canvas c, double t) {
    for (final b in surface.bits) {
      final age = t - b.born;
      if (age < 0 || age > Bit.lifetime) continue;
      final alpha = math.min(1.0, (1 - age / Bit.lifetime) * 2);
      final o = b.at(age);
      if (b.kind == BitKind.water) {
        _drop(c, o, b.size, alpha);
        continue;
      }
      final paint = Paint()..color = Colors.white.withValues(alpha: alpha);
      c.drawCircle(o, b.size, paint);
      if (b.kind == BitKind.snow) {
        c.drawCircle(o + Offset(b.size * .8, b.size * .4), b.size * .7, paint);
        c.drawCircle(o + Offset(-b.size * .7, b.size * .5), b.size * .5, paint);
      }
    }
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
