/// The one timetable of the lightning: the sky flashes on it and the thunder
/// follows it.
class LightningClock {
  static const double cycle = 6.5;
  static final Stopwatch _watch = Stopwatch()..start();

  static double get seconds => _watch.elapsedMicroseconds / 1e6;

  /// The number of the latest flash.
  static int get strike => seconds ~/ cycle;
}
