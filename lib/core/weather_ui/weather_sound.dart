import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'weather_theme.dart';

/// Plays what the current weather sounds like. Snow, fog, clouds and a clear
/// sky are silent.
class WeatherSound extends StatefulWidget {
  const WeatherSound({
    super.key,
    required this.fx,
    required this.enabled,
    required this.child,
  });

  final Set<Fx> fx;
  final bool enabled;
  final Widget child;

  @override
  State<WeatherSound> createState() => _WeatherSoundState();
}

class _WeatherSoundState extends State<WeatherSound>
    with WidgetsBindingObserver {
  final Map<String, AudioPlayer> _loops = {};
  AudioPlayer? _thunder;
  Timer? _nextThunder;
  bool _foreground = true;

  /// Audio calls are asynchronous, so they run one after another.
  Future<void> _queue = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void didUpdateWidget(WeatherSound old) {
    super.didUpdateWidget(old);
    final changed =
        old.enabled != widget.enabled ||
        old.fx.length != widget.fx.length ||
        !old.fx.containsAll(widget.fx);
    if (changed) _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final foreground = state == AppLifecycleState.resumed;
    if (foreground == _foreground) return;
    _foreground = foreground;
    _refresh();
  }

  /// The loops that should be playing now, with their volume.
  Map<String, double> _wanted() {
    if (!widget.enabled || !_foreground) return {};
    final fx = widget.fx;
    return {
      if (fx.contains(Fx.heavyRain))
        'rain': .8
      else if (fx.contains(Fx.rain))
        'rain': .5
      else if (fx.contains(Fx.drizzle) || fx.contains(Fx.sleet))
        'rain': .22,
      if (fx.contains(Fx.hail))
        'hail': .6
      else if (fx.contains(Fx.sleet))
        'hail': .3,
      if (fx.contains(Fx.wind)) 'wind': .45,
    };
  }

  void _refresh() {
    _queue = _queue.then((_) => _apply()).catchError((Object e) {
      // A sound that cannot play must never break the app.
      debugPrint('WeatherSound: $e');
    });
  }

  Future<AudioPlayer> _newPlayer() async {
    final player = AudioPlayer();
    // Keeps the user's music playing and stays quiet in silent mode.
    await player.setAudioContext(
      AudioContextConfig(
        respectSilence: true,
        focus: AudioContextConfigFocus.mixWithOthers,
      ).build(),
    );
    return player;
  }

  Future<void> _apply() async {
    if (!mounted) return;
    final wanted = _wanted();

    for (final name in _loops.keys.toList()) {
      if (!wanted.containsKey(name)) await _loops.remove(name)!.dispose();
    }
    for (final entry in wanted.entries) {
      var player = _loops[entry.key];
      if (player == null) {
        player = await _newPlayer();
        _loops[entry.key] = player;
        await player.setReleaseMode(ReleaseMode.loop);
        await player.play(
          AssetSource('sounds/${entry.key}.wav'),
          volume: entry.value,
        );
      } else {
        await player.setVolume(entry.value);
      }
    }

    final storm =
        widget.enabled && _foreground && widget.fx.contains(Fx.lightning);
    if (!storm) {
      _nextThunder?.cancel();
      _nextThunder = null;
      await _thunder?.stop();
    } else if (_nextThunder == null) {
      _scheduleThunder(3);
    }
  }

  void _scheduleThunder(int seconds) {
    _nextThunder = Timer(Duration(seconds: seconds), () async {
      try {
        final player = _thunder ??= await _newPlayer();
        if (!mounted || _nextThunder == null) return;
        await player.play(AssetSource('sounds/thunder.wav'), volume: .8);
      } catch (e) {
        debugPrint('WeatherSound: $e');
      }
      if (mounted && _nextThunder != null) {
        _scheduleThunder(12 + math.Random().nextInt(18));
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nextThunder?.cancel();
    for (final player in _loops.values) {
      player.dispose();
    }
    _thunder?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
