import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'weather_theme.dart';

/// The app's loading indicator (not a skeleton): a small sun going round a thin
/// orbit. It looks the same on Android and iOS.
///
/// The sun stands still when the device asks for no animations.
class OrbitingSunLoader extends StatefulWidget {
  const OrbitingSunLoader({super.key, this.size = 44, this.color = Colors.white});

  /// Width and height.
  final double size;

  /// Colour of the orbit. The sun is always amber.
  final Color color;

  @override
  State<OrbitingSunLoader> createState() => _OrbitingSunLoaderState();
}

class _OrbitingSunLoaderState extends State<OrbitingSunLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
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
    return SizedBox.square(
      dimension: widget.size,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _OrbitPainter(turn: _controller, color: widget.color),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter({required this.turn, required this.color})
    : super(repaint: turn);

  final Animation<double> turn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final sunRadius = size.shortestSide * 0.11;
    final orbitRadius = size.shortestSide / 2 - sunRadius;

    canvas.drawCircle(
      center,
      orbitRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, size.shortestSide * 0.025)
        ..color = color.withValues(alpha: 0.25),
    );

    // Starts at the top of the orbit and moves clockwise.
    final angle = turn.value * 2 * math.pi - math.pi / 2;
    canvas.drawCircle(
      center + Offset.fromDirection(angle, orbitRadius),
      sunRadius,
      Paint()..color = Accent.amber,
    );
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) => oldDelegate.color != color;
}
