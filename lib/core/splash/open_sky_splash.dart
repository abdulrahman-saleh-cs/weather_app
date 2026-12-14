import 'dart:async';

import 'package:flutter/widgets.dart';

import 'open_sky_mark_painter.dart';

/// Wraps the app root with the "Open Sky" splash overlay.
///
/// [child] is built normally underneath, so the app initializes exactly as it
/// would without the splash. The overlay stays until the enter animation has
/// finished, [minDuration] has elapsed since mount, and [ready] has completed
/// (errors are ignored). [maxDuration] is a hard cap so it can never hang.
///
/// Usage: `MaterialApp(builder: (context, child) => OpenSkySplash(child: child!))`
class OpenSkySplash extends StatefulWidget {
  const OpenSkySplash({
    super.key,
    required this.child,
    this.ready,
    this.minDuration = const Duration(milliseconds: 1200),
    this.maxDuration = const Duration(seconds: 8),
    this.onFinished,
  });

  /// The app root, built underneath the overlay.
  final Widget child;

  /// Completes when the app is ready to be revealed. Null means time-based
  /// only (same as an already-completed future).
  final Future<void>? ready;

  /// Minimum time the splash is shown, measured from mount.
  final Duration minDuration;

  /// Hard cap: the exit starts at this point even if [ready] never completes.
  final Duration maxDuration;

  /// Called once, after the overlay has been removed from the tree.
  final VoidCallback? onFinished;

  @override
  State<OpenSkySplash> createState() => _OpenSkySplashState();
}

class _OpenSkySplashState extends State<OpenSkySplash>
    with TickerProviderStateMixin {
  // Flat color shown on the first frame. Identical to the native splash color
  // (flutter_native_splash) so the handoff is invisible.
  static const Color _flatSky = Color(0xFF5F8CC7);
  static const BoxDecoration _skyGradient = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF3F6FB5), Color(0xFF7FA9DA)],
    ),
  );

  static const double _boxSize = 300;
  static const int _enterMs = 900;
  static const Duration _enterDuration = Duration(milliseconds: _enterMs);
  static const Duration _exitDuration = Duration(milliseconds: 350);
  static const Duration _reducedDuration = Duration(milliseconds: 200);

  late final AnimationController _enter; // 900 ms, mount -> settled
  late final AnimationController _exit; // 350 ms, reveal the app
  late final Timer _minTimer;
  late final Timer _maxTimer;

  // Set once in didChangeDependencies (needs MediaQuery).
  late final bool _reduceMotion;
  late final Animation<double> _sky; // gradient layer opacity
  late final Animation<double> _mark; // mark opacity and drift/scale progress
  late final Animation<double> _sun; // sun rise progress
  late final Animation<double> _exitT; // eased exit progress, 0 -> 1
  late final Animation<double> _overlayOpacity; // 1 -> 0
  late final Listenable _markMotion;

  bool _started = false;
  bool _enterDone = false;
  bool _minElapsed = false;
  bool _readyDone = false;
  bool _exiting = false;
  bool _overlayVisible = true;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(vsync: this, duration: _enterDuration)
      ..addStatusListener(_onEnterStatus);
    _exit = AnimationController(vsync: this, duration: _exitDuration)
      ..addStatusListener(_onExitStatus);

    _minTimer = Timer(widget.minDuration, () {
      _minElapsed = true;
      _maybeExit();
    });
    _maxTimer = Timer(widget.maxDuration, _startExit);
    unawaited(_awaitReady());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    _reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (_reduceMotion) {
      // One 200 ms fade in, one 200 ms fade out. No drift, scale or sun motion.
      _enter.duration = _reducedDuration;
      _exit.duration = _reducedDuration;
      final fade = CurveTween(curve: Curves.easeOut).animate(_enter);
      _sky = fade;
      _mark = fade;
      _sun = const AlwaysStoppedAnimation<double>(1);
    } else {
      _sky = CurveTween(
        curve: const Interval(0, 400 / _enterMs, curve: Curves.easeOut),
      ).animate(_enter);
      _mark = CurveTween(
        curve: const Interval(0, 700 / _enterMs, curve: Curves.easeOutQuint),
      ).animate(_enter);
      _sun = CurveTween(
        curve: const Interval(200 / _enterMs, 1, curve: Curves.easeOutCubic),
      ).animate(_enter);
    }
    _exitT = CurveTween(curve: Curves.easeInCubic).animate(_exit);
    _overlayOpacity = Tween<double>(begin: 1, end: 0).animate(_exitT);
    _markMotion = Listenable.merge([_enter, _exit]);

    _enter.forward();
  }

  Future<void> _awaitReady() async {
    try {
      final ready = widget.ready;
      if (ready != null) await ready;
    } catch (_) {
      // A failed `ready` must never block the app.
    }
    _readyDone = true;
    _maybeExit();
  }

  void _onEnterStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _enterDone = true;
      _maybeExit();
    }
  }

  void _maybeExit() {
    if (_enterDone && _minElapsed && _readyDone) _startExit();
  }

  void _startExit() {
    if (_exiting || !mounted) return;
    _minTimer.cancel();
    _maxTimer.cancel();
    setState(() => _exiting = true); // IgnorePointer on
    _exit.forward();
  }

  void _onExitStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    setState(() => _overlayVisible = false);
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _minTimer.cancel();
    _maxTimer.cancel();
    _enter.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Always first, so removing the overlay never rebuilds the app's state.
        widget.child,
        if (_overlayVisible)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _exiting,
              // While the splash is up it also swallows touches meant for the
              // app underneath.
              child: AbsorbPointer(
                child: FadeTransition(
                  opacity: _overlayOpacity,
                  child: _buildSplash(),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSplash() {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: _flatSky),
        FadeTransition(
          opacity: _sky,
          child: const DecoratedBox(decoration: _skyGradient),
        ),
        // Box centered horizontally; Alignment y = -0.12 puts it at 44%.
        Align(
          alignment: const Alignment(0, -0.12),
          child: SizedBox.square(
            dimension: _boxSize,
            child: FadeTransition(
              opacity: _mark,
              child: AnimatedBuilder(
                animation: _markMotion,
                builder: (context, _) {
                  // Enter: +12 dp -> 0 and 0.98 -> 1. Exit: drift up 6 dp.
                  final dy = _reduceMotion
                      ? 0.0
                      : 12 * (1 - _mark.value) - 6 * _exitT.value;
                  final scale =
                      _reduceMotion ? 1.0 : 0.98 + 0.02 * _mark.value;
                  // 512-space units: 14 (about 8 dp) -> 0.
                  final sunDy = _reduceMotion ? 0.0 : 14 * (1 - _sun.value);
                  return Transform.translate(
                    offset: Offset(0, dy),
                    child: Transform.scale(
                      scale: scale,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: const Size.square(_boxSize),
                          painter: OpenSkyMarkPainter(sunDy: sunDy),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
