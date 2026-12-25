import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'lightning_clock.dart';
import 'weather_theme.dart';

/// Plays what the current weather sounds like, also on quiet days and nights.
class WeatherSound extends StatefulWidget {
  const WeatherSound({
    super.key,
    required this.fx,
    required this.enabled,
    required this.inBackground,
    required this.child,
  });

  final Set<Fx> fx;
  final bool enabled;

  /// Whether to go on playing after the user leaves the app.
  final bool inBackground;
  final Widget child;

  @override
  State<WeatherSound> createState() => _WeatherSoundState();
}

/// One looping sound. Two players take turns and overlap at the seam, because
/// a single looping player leaves an audible gap on some phones.
class _Voice {
  _Voice(this.name, this.seconds);

  static const double overlap = 1.7;

  final String name;
  final double seconds;
  final List<AudioPlayer> players = [];
  final Stopwatch played = Stopwatch();
  int current = 0;
  double gain = 0;
  double target = 0;

  /// 0..1 while the next player is taking over, otherwise null.
  double? mix;
}

class _WeatherSoundState extends State<WeatherSound>
    with WidgetsBindingObserver {
  static const _tick = Duration(milliseconds: 100);
  /// Seconds each file lasts, so the next player starts before it ends.
  static const _lengths = {
    'drizzle': 40.0,
    'rain': 40.0,
    'heavy_rain': 21.8,
    'sleet': 26.5,
    'hail': 10.0,
    'wind': 14.8,
    'strong_wind': 40.0,
    'breeze': 40.0,
    'day': 40.0,
    'night': 40.0,
  };

  /// How much the volume changes per tick: a full fade takes about 2 seconds.
  static const _step = .05;

  final Map<String, _Voice> _voices = {};
  Timer? _timer;
  bool _busy = false;
  bool _foreground = true;

  /// Two players take turns, so a new clap never cuts the tail of the last one.
  final List<AudioPlayer> _thunder = [];
  int _claps = 0;
  double _thunderGain = 0;

  int? _strike; // the last flash that was noticed
  double? _clapAt; // when its thunder is heard
  int _clapStrike = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void didUpdateWidget(WeatherSound old) {
    super.didUpdateWidget(old);
    // The audio mode is set when a player is made, so make them again.
    if (old.inBackground != widget.inBackground) _stopNow();
    final changed =
        old.inBackground != widget.inBackground ||
        old.enabled != widget.enabled ||
        old.fx.length != widget.fx.length ||
        !old.fx.containsAll(widget.fx);
    if (changed) _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // "inactive" is only a pulled-down notification shade or a dialog: the
    // sound goes on. It stops when the app really leaves the screen.
    final left =
        state == AppLifecycleState.paused || state == AppLifecycleState.hidden;
    // "detached" means the app is being closed: always stop then.
    if (state == AppLifecycleState.detached ||
        (left && !widget.inBackground)) {
      _foreground = false;
      _stopNow();
    } else if (state == AppLifecycleState.resumed && !_foreground) {
      _foreground = true;
      _refresh();
    }
  }

  bool get _storm =>
      widget.enabled && _foreground && widget.fx.contains(Fx.lightning);

  /// The loops that should be playing now, with their volume.
  Map<String, double> _wanted() {
    if (!widget.enabled || !_foreground) return {};
    final fx = widget.fx;
    bool has(Fx f) => fx.contains(f);
    final falling = [
      Fx.drizzle,
      Fx.rain,
      Fx.heavyRain,
      Fx.sleet,
      Fx.hail,
    ].any(has);

    return {
      if (has(Fx.drizzle)) 'drizzle': .7,
      if (has(Fx.rain)) 'rain': .7,
      if (has(Fx.heavyRain)) 'heavy_rain': .85,
      if (has(Fx.sleet)) 'sleet': .7,
      if (has(Fx.hail)) 'hail': .8,
      // Wind that comes with heavy rain or hail is the strong one.
      if (has(Fx.wind) && falling)
        'strong_wind': .25
      else if (has(Fx.wind))
        'wind': .6,
      // A quiet day or night.
      if (!falling && !has(Fx.wind))
        if (has(Fx.snow) || has(Fx.fog))
          'breeze': .4
        else if (has(Fx.stars))
          'night': .4
        else if (has(Fx.clouds))
          'breeze': .35
        else
          'day': .4,
    };
  }

  /// Only sets the goals; the timer moves the volumes there smoothly.
  void _refresh() {
    final wanted = _wanted();
    for (final voice in _voices.values) {
      voice.target = wanted[voice.name] ?? 0;
    }
    for (final entry in wanted.entries) {
      _voices.putIfAbsent(
        entry.key,
        () => _Voice(entry.key, _lengths[entry.key]!)..target = entry.value,
      );
    }
    if (_voices.isNotEmpty || _storm) {
      _timer ??= Timer.periodic(_tick, (_) => _onTick());
    }
  }

  Future<void> _onTick() async {
    if (_busy) return;
    _busy = true;
    try {
      for (final voice in _voices.values.toList()) {
        await _advance(voice);
      }
      await _advanceThunder();
      if (_voices.isEmpty && !_storm && _thunderGain == 0) {
        _timer?.cancel();
        _timer = null;
      }
    } catch (e) {
      // A sound that cannot play must never break the app.
      debugPrint('WeatherSound: $e');
    } finally {
      _busy = false;
    }
  }

  static double _towards(double value, double target) => value < target
      ? math.min(target, value + _step)
      : math.max(target, value - _step);

  Future<void> _advance(_Voice v) async {
    v.gain = _towards(v.gain, v.target);
    if (v.gain == 0 && v.target == 0) {
      _voices.remove(v.name);
      for (final p in v.players) {
        await p.dispose();
      }
      return;
    }

    final source = AssetSource('sounds/${v.name}.mp3');
    if (v.players.isEmpty) {
      v.players.add(await _newPlayer());
      v.players.add(await _newPlayer());
      await v.players[0].play(source, volume: v.gain);
      // The app may have left the screen while the player was starting.
      if (_voices[v.name] != v) {
        for (final p in v.players) {
          await p.dispose();
        }
        return;
      }
      v.played.start();
      return;
    }

    var mix = v.mix;
    final next = v.players[1 - v.current];
    if (mix == null &&
        v.played.elapsedMilliseconds / 1000 >= v.seconds - _Voice.overlap) {
      await next.play(source, volume: 0);
      v.played.reset();
      mix = 0;
    }
    if (mix == null) {
      await v.players[v.current].setVolume(v.gain);
      return;
    }

    mix = math.min(1, mix + _tick.inMilliseconds / 1500);
    // Equal power, so the loudness stays level through the overlap.
    await next.setVolume(v.gain * math.sin(mix * math.pi / 2));
    await v.players[v.current].setVolume(v.gain * math.cos(mix * math.pi / 2));
    if (mix >= 1) {
      await v.players[v.current].stop();
      v.current = 1 - v.current;
      v.mix = null;
    } else {
      v.mix = mix;
    }
  }

  Future<void> _advanceThunder() async {
    final before = _thunderGain;
    _thunderGain = _towards(before, _storm ? .8 : 0);
    // Only while fading out, so each clap keeps its own loudness.
    if (!_storm && _thunderGain != before) {
      for (final p in _thunder) {
        await p.setVolume(_thunderGain);
      }
    }
    if (!_storm) {
      if (_thunderGain == 0 && before > 0) {
        for (final p in _thunder) {
          await p.stop();
        }
      }
      _strike = null;
      _clapAt = null;
      return;
    }

    final now = LightningClock.seconds;
    final strike = LightningClock.strike;
    if (_strike == null) {
      _strike = strike; // wait for the next flash the user can see
    } else if (strike != _strike) {
      _strike = strike;
      // One clap for every flash, later when the strike is farther.
      _clapAt = LightningClock.timeOf(strike) + LightningClock.delayOf(strike);
      _clapStrike = strike;
    }
    final due = _clapAt;
    if (due == null || now < due) return;
    _clapAt = null;
    if (_thunder.length < 3) _thunder.add(await _newPlayer());
    final player = _thunder[_claps++ % _thunder.length];
    // Far thunder is quieter and more drawn out.
    final far = LightningClock.distanceOf(_clapStrike);
    await player.play(
      AssetSource('sounds/thunder.mp3'),
      volume: _thunderGain * (1 - .65 * far),
    );
    await player.setPlaybackRate(1 - .25 * far);
  }

  Future<AudioPlayer> _newPlayer() async {
    final player = AudioPlayer();
    // Keeps the user's music playing. Silent mode is respected, except with
    // background play: iOS only continues in the background in "playback"
    // mode, which also ignores the silent switch.
    await player.setAudioContext(
      AudioContextConfig(
        respectSilence: !widget.inBackground,
        focus: AudioContextConfigFocus.mixWithOthers,
      ).build(),
    );
    await player.setReleaseMode(ReleaseMode.stop);
    return player;
  }

  void _stopNow() {
    _timer?.cancel();
    _timer = null;
    for (final voice in _voices.values) {
      for (final p in voice.players) {
        p.dispose();
      }
    }
    _voices.clear();
    for (final p in _thunder) {
      p.dispose();
    }
    _thunder.clear();
    _thunderGain = 0;
    _strike = null;
    _clapAt = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopNow();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
