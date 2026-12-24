import 'dart:math' as math;

/// The one timetable of the lightning: the sky flashes on it and the thunder
/// follows it. Every strike has its own moment and its own distance.
class LightningClock {
  /// One strike falls somewhere in each slot, so the gaps vary from 4 to 12 s.
  static const double _slot = 8;
  static final Stopwatch _watch = Stopwatch()..start();

  static double get seconds => _watch.elapsedMicroseconds / 1e6;

  static double _rand(int n, int salt) {
    final x = math.sin(n * 127.1 + salt * 311.7) * 43758.5453;
    return x - x.floorToDouble();
  }

  /// When strike [n] flashes.
  static double timeOf(int n) => n * _slot + _rand(n, 1) * 4;

  /// The number of the latest flash.
  static int get strike {
    final now = seconds;
    final n = now ~/ _slot;
    return now >= timeOf(n) ? n : n - 1;
  }

  /// 0 = close, 1 = far away.
  static double distanceOf(int n) => _rand(n, 2);

  /// Sound travels slower than light: the farther, the later.
  static double delayOf(int n) => .3 + distanceOf(n) * 3.2;
}
