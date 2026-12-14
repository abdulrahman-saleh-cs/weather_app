import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Paints the "Open Sky" mark (tilted cloud + sun) with no image asset.
///
/// Geometry is authored in a 512x512 unit space and scaled to the paint box
/// by `k = size.width / 512`. The mark has no background of its own: the sky
/// behind it shows through the gap around the sun.
class OpenSkyMarkPainter extends CustomPainter {
  const OpenSkyMarkPainter({this.sunDy = 0});

  /// Vertical sun offset in 512-space units: 14 = tucked low behind the
  /// cloud, 0 = final resting position.
  final double sunDy;

  static const double _space = 512;
  static const Color _shade = Color(0xFFA7BADF);
  static const Color _litTop = Color(0xFFFFFFFF);
  static const Color _litBottom = Color(0xFFDCE6F6);
  static const Color _sunStart = Color(0xFFFFA24A);
  static const Color _sunEnd = Color(0xFFF59E0B);

  // The cloud silhouette, and the same silhouette grown by 10 units, which is
  // the sky-colored gap between cloud and sun. Both are static so the gap
  // never moves while the sun rises behind it.
  static final Path _cloud = _cloudPath(0);
  static final Path _gap = _cloudPath(10);

  static final Paint _shadePaint = Paint()..color = _shade;

  // Lit side: vertical gradient in mark space (y=180 -> y=396).
  static final Paint _litPaint = Paint()
    ..shader = ui.Gradient.linear(
      const Offset(0, 180),
      const Offset(0, 396),
      const [_litTop, _litBottom],
    );

  /// Union of one rounded rect and two circles, each grown by [inflate].
  /// (RRect.inflate also grows the corner radius: 48 -> 58 for the gap.)
  static Path _cloudPath(double inflate) => Path()
    ..addRRect(
      RRect.fromLTRBR(
        100,
        300,
        412,
        396,
        const Radius.circular(48),
      ).inflate(inflate),
    )
    ..addOval(
      Rect.fromCircle(center: const Offset(215, 264), radius: 84 + inflate),
    )
    ..addOval(
      Rect.fromCircle(center: const Offset(318, 282), radius: 62 + inflate),
    );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _space);

    // Whole-mark transform, in this order: translate(0, -5), then rotate
    // -6 degrees around the pivot (256, 265).
    canvas.translate(0, -5);
    canvas.translate(256, 265);
    canvas.rotate(-6 * math.pi / 180);
    canvas.translate(-256, -265);

    // Sun first, cut by the static gap so it stays cleanly separated from
    // the cloud while it moves. Its gradient runs corner to corner of the
    // sun's own bounds, so it travels with the sun.
    final sun = Rect.fromCircle(center: Offset(322, 194 + sunDy), radius: 60);
    final sunPath = Path.combine(
      ui.PathOperation.difference,
      Path()..addOval(sun),
      _gap,
    );
    canvas.drawPath(
      sunPath,
      Paint()
        ..shader = ui.Gradient.linear(sun.topLeft, sun.bottomRight, const [
          _sunStart,
          _sunEnd,
        ]),
    );

    // Cloud on top: shade fill, then the big "lit" circle, both clipped to
    // the silhouette. The circle's curved edge is the sunlit/shade boundary.
    canvas.save();
    canvas.clipPath(_cloud);
    canvas.drawPaint(_shadePaint);
    canvas.drawCircle(const Offset(322, 194), 170, _litPaint);
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(OpenSkyMarkPainter oldDelegate) =>
      oldDelegate.sunDy != sunDy;
}
