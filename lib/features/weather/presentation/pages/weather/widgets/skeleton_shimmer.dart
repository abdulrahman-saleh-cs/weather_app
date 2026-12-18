import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// One animation for a whole skeleton: every [SkeletonBox] below it shares the
/// same light sweep. With "remove animations" turned on, the shapes stay still.
class SkeletonShimmer extends StatefulWidget {
  const SkeletonShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  bool _animate = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animate = !MediaQuery.of(context).disableAnimations;
    if (_animate) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ShimmerScope(
    animation: _controller,
    animate: _animate,
    child: widget.child,
  );
}

class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({
    required this.animation,
    required this.animate,
    required super.child,
  });

  final Animation<double> animation;
  final bool animate;

  static _ShimmerScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerScope>();

  @override
  bool updateShouldNotify(_ShimmerScope old) =>
      animate != old.animate || animation != old.animation;
}

/// Slides a gradient sideways: the "light sweep".
class _Slide extends GradientTransform {
  const _Slide(this.percent);

  final double percent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * percent, 0, 0);
}

/// A soft glass shape that stands in for text, an icon or a number.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, this.height, this.radius = 10});

  final double? width;
  final double? height;
  final double radius;

  static const _base = Color(0x2EFFFFFF); //      white at 18%
  static const _highlight = Color(0x61FFFFFF); // white at 38%

  @override
  Widget build(BuildContext context) {
    final scope = _ShimmerScope.maybeOf(context);
    final shape = BorderRadius.circular(radius);

    if (scope == null || !scope.animate) {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: _base, borderRadius: shape),
      );
    }
    return AnimatedBuilder(
      animation: scope.animation,
      builder: (context, _) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: shape,
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: const [_base, _highlight, _base],
            stops: const [.3, .5, .7],
            transform: _Slide(-1 + 2 * scope.animation.value),
          ),
        ),
      ),
    );
  }
}

/// A glowing orb that slowly breathes, where the weather icon will be.
class BreathingOrb extends StatefulWidget {
  const BreathingOrb({super.key, required this.size});

  final double size;

  @override
  State<BreathingOrb> createState() => _BreathingOrbState();
}

class _BreathingOrbState extends State<BreathingOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          // 0 -> 1 -> 0 smoothly, once per cycle.
          final wave = .5 - .5 * math.cos(2 * math.pi * _controller.value);
          return Opacity(
            opacity: .75 + .25 * wave,
            child: Transform.scale(scale: .94 + .12 * wave, child: child),
          );
        },
        child: const DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [Color(0xBFFFFFFF), Color(0x47FFFFFF), Color(0x00FFFFFF)],
              stops: [0, .45, .72],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows its child only after [delay], fading in. A load that finishes quickly
/// never flashes a skeleton at all.
class DelayedFadeIn extends StatefulWidget {
  const DelayedFadeIn({
    super.key,
    required this.child,
    this.delay = const Duration(milliseconds: 250),
    this.duration = const Duration(milliseconds: 250),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  State<DelayedFadeIn> createState() => _DelayedFadeInState();
}

class _DelayedFadeInState extends State<DelayedFadeIn> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: _visible ? 1 : 0,
    duration: widget.duration,
    curve: Curves.easeOut,
    child: widget.child,
  );
}
