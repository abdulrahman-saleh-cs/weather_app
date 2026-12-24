import 'dart:math' as math;
import 'dart:ui';

/// One small piece of a finger's path across the glass.
class WipePoint {
  const WipePoint({required this.from, required this.to, required this.time});

  /// Seconds until the glass is fully covered again.
  static const double lifetime = 6;

  final Offset from;
  final Offset to;
  final double time;
}

enum BitKind { snow, water, hail }

/// Something knocked loose that is falling.
class Bit {
  const Bit(this.kind, this.start, this.velocity, this.born, this.size);

  static const double lifetime = 1.1;

  final BitKind kind;
  final Offset start;
  final Offset velocity;
  final double born;
  final double size;

  Offset at(double age) {
    // Water clings to the glass, so it falls much slower.
    final gravity = kind == BitKind.water ? 180.0 : 420.0;
    return start + velocity * age + Offset(0, gravity * age * age / 2);
  }
}

/// What one card remembers: the snow lying on it, the finger's path and the
/// pieces falling off.
class WeatherSurface {
  static const double cell = 5;

  final _random = math.Random();
  final List<WipePoint> wipes = [];
  final List<Bit> bits = [];

  /// Snow depth in pixels for each [cell] along the top edge.
  List<double> snow = [];
  double _last = 0;

  void _reset() {
    wipes.clear();
    bits.clear();
    snow = [];
    _last = 0;
  }

  /// Snow slowly falls back in place and steep heaps slide down.
  void settle(double t, double width, double depth) {
    if (t < _last) _reset(); // the weather changed
    final dt = math.min(.1, t - _last);
    _last = t;
    wipes.removeWhere((w) => t - w.time > WipePoint.lifetime);
    bits.removeWhere((b) => t - b.born > Bit.lifetime);

    final count = math.max(2, (width / cell).floor());
    double natural(int i) {
      final k = i / (count - 1);
      final taper = math.pow(math.sin(k * math.pi).abs(), .3).toDouble();
      return depth * taper * (.8 + .14 * math.sin(i * .5) + .06 * (i % 3));
    }

    if (snow.length != count) {
      snow = [for (var i = 0; i < count; i++) natural(i) * .6];
    }
    for (var i = 0; i < count; i++) {
      final missing = natural(i) - snow[i];
      if (missing > 0) snow[i] += missing * dt / 9;
    }
    for (var i = 0; i < count - 1; i++) {
      final slope = snow[i] - snow[i + 1];
      if (slope.abs() > 3.5) {
        final slide = (slope.abs() - 3.5) / 2 * slope.sign;
        snow[i] -= slide;
        snow[i + 1] += slide;
      }
    }
  }

  void knock(BitKind kind, Offset at, Offset velocity, double t, double size) {
    if (bits.length >= 40) bits.removeAt(0);
    final jitter = Offset(
      _random.nextDouble() * 50 - 25,
      _random.nextDouble() * 30 - 15,
    );
    bits.add(Bit(kind, at, velocity + jitter, t, size));
  }

  /// The finger shoves the snow ahead of it; what passes an end falls off.
  /// [start] is the x of the first cell.
  void push(Offset at, double dx, double start, double t) {
    if (snow.isEmpty || dx == 0) return;
    final side = dx.sign;
    final centre = ((at.dx - start) / cell).round();
    var carried = 0.0;
    for (var i = centre - 2; i <= centre + 2; i++) {
      if (i < 0 || i >= snow.length) continue;
      final taken = snow[i] * .85;
      snow[i] -= taken;
      carried += taken;
    }
    if (carried < .5) return;

    final target = centre + 3 * side.toInt();
    if (target < 0 || target >= snow.length) {
      knock(
        BitKind.snow,
        Offset(at.dx + side * 12, 0),
        Offset(side * 45, 10),
        t,
        math.min(7, 2 + carried / 6),
      );
      return;
    }
    snow[target] = math.min(24, snow[target] + carried * .7);
    knock(BitKind.snow, Offset(at.dx, 0), Offset(side * 30, -40), t, 1.8);
  }
}
