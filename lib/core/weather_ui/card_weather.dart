import 'package:flutter/material.dart';
import 'weather_theme.dart';

/// Lets every [GlassCard] below it react to the weather: snow piles up on top,
/// rain splashes and drips, hail bounces. One ticker drives all the cards.
class CardWeather extends StatefulWidget {
  const CardWeather({
    super.key,
    required this.fx,
    required this.enabled,
    required this.child,
  });

  final Set<Fx> fx;
  final bool enabled;
  final Widget child;

  @override
  State<CardWeather> createState() => _CardWeatherState();
}

class _CardWeatherState extends State<CardWeather>
    with SingleTickerProviderStateMixin {
  static const _reacting = {
    Fx.snow,
    Fx.sleet,
    Fx.drizzle,
    Fx.rain,
    Fx.heavyRain,
    Fx.hail,
    Fx.wind,
    Fx.fog,
  };

  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  /// Time since this weather started, so the snow keeps its height while
  /// cards are scrolled away and back.
  final Stopwatch _clock = Stopwatch();
  bool _active = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CardWeather old) {
    super.didUpdateWidget(old);
    final changed =
        old.fx.length != widget.fx.length || !old.fx.containsAll(widget.fx);
    if (changed) _clock.reset();
    _sync();
  }

  void _sync() {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _active =
        widget.enabled && !reduceMotion && widget.fx.any(_reacting.contains);
    if (_active) {
      _clock.start();
      if (!_ticker.isAnimating) _ticker.repeat();
    } else {
      _clock.stop();
      _ticker.stop();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CardWeatherScope(
    fx: _active ? widget.fx : const {},
    ticker: _ticker,
    clock: _clock,
    child: widget.child,
  );
}

class CardWeatherScope extends InheritedWidget {
  const CardWeatherScope({
    super.key,
    required this.fx,
    required this.ticker,
    required this.clock,
    required super.child,
  });

  final Set<Fx> fx;
  final Animation<double> ticker;
  final Stopwatch clock;

  static CardWeatherScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CardWeatherScope>();

  @override
  bool updateShouldNotify(CardWeatherScope old) => old.fx != fx;
}
