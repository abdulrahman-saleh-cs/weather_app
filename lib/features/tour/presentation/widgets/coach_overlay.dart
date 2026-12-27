import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';

import 'package:weather_app/features/tour/presentation/manager/tour_cubit.dart';
import 'package:weather_app/features/tour/presentation/widgets/tour_target.dart';

/// Dims the screen, cuts a spotlight around one control and explains it.
class CoachOverlay extends StatefulWidget {
  const CoachOverlay({super.key, required this.step});

  final TourStep step;

  @override
  State<CoachOverlay> createState() => _CoachOverlayState();
}

class _CoachOverlayState extends State<CoachOverlay> {
  Rect? _hole;
  TourStep? _scrolledTo;

  /// Runs after layout, so the position is the real one. It runs again after
  /// every rebuild (rotation, language change, keyboard).
  Future<void> _measure() async {
    if (!mounted) return;
    final step = widget.step;
    final target = TourTarget.of(step);
    if (target == null || !target.mounted) return;
    if (_scrolledTo != step) {
      _scrolledTo = step;
      await Scrollable.ensureVisible(target, alignment: .4);
      if (!mounted || !target.mounted || step != widget.step) return;
    }
    final box = target.findRenderObject() as RenderBox?;
    final own = context.findRenderObject() as RenderBox?;
    if (box == null || own == null || !box.hasSize) return;
    final rect =
        (box.localToGlobal(Offset.zero) -
            own.localToGlobal(Offset.zero)) &
        box.size;
    if (rect != _hole) setState(() => _hole = rect);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());

    return Material(
      type: MaterialType.transparency,
      child: LayoutBuilder(
        builder: (context, box) {
          final hole = _hole?.inflate(6);
          // Blocks taps on the app underneath.
          if (hole == null) {
            return const ModalBarrier(dismissible: false);
          }
          const gap = 16.0;
          final width = math.min(300.0, box.maxWidth - 32);
          final below =
              box.maxHeight - hole.bottom - media.padding.bottom >=
              hole.top - media.padding.top;
          final double left = (hole.center.dx - width / 2).clamp(
            16.0,
            math.max(16.0, box.maxWidth - 16 - width),
          )
              .toDouble();
          final double arrowX = hole.center.dx.clamp(left + 24, left + width - 24)
              .toDouble();
          final room = below
              ? box.maxHeight - hole.bottom - gap - media.padding.bottom - 8
              : hole.top - gap - media.padding.top - 8;

          return TweenAnimationBuilder<double>(
            key: ValueKey(widget.step),
            tween: Tween(begin: 0, end: 1),
            duration: media.disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            builder: (context, v, child) => Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {},
                    child: CustomPaint(painter: _SpotlightPainter(hole)),
                  ),
                ),
                Positioned(
                  left: arrowX - 8,
                  top: below ? hole.bottom + gap - 8 : null,
                  bottom: below ? null : box.maxHeight - hole.top + gap - 8,
                  child: Opacity(
                    opacity: v,
                    child: Transform.rotate(
                      angle: math.pi / 4,
                      child: Container(
                        width: 16,
                        height: 16,
                        color: const Color(0xEB2A3358),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: left,
                  width: width,
                  top: below ? hole.bottom + gap : null,
                  bottom: below ? null : box.maxHeight - hole.top + gap,
                  child: Opacity(
                    opacity: v,
                    child: Transform.scale(
                      scale: .94 + .06 * v,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: math.max(120.0, room),
                        ),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            child: _CoachCard(step: widget.step),
          );
        },
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter(this.hole);

  final Rect hole;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(
      hole,
      Radius.circular(math.min(28.0, hole.shortestSide / 2)),
    );
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Offset.zero & size),
        Path()..addRRect(shape),
      ),
      Paint()..color = const Color(0xAD050816),
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Accent.ice.withValues(alpha: .7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Accent.ice,
    );
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) => old.hole != hole;
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({required this.step});

  final TourStep step;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<TourCubit>();
    final (title, body) = switch (step) {
      TourStep.city => (l.tourCityTitle, l.tourCityBody),
      TourStep.hourly => (l.tourHourlyTitle, l.tourHourlyBody),
      TourStep.alerts => (l.tourAlertsTitle, l.tourAlertsBody),
      TourStep.settings => (l.tourSettingsTitle, l.tourSettingsBody),
    };
    final total = TourStep.values.length;
    final last = step == TourStep.values.last;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Accent.ice.withValues(alpha: .18),
            blurRadius: 24,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xEB242E52),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white24),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${step.index + 1}/$total',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: Accent.ice, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    body,
                    style: const TextStyle(
                      color: Color(0xFFD5DCF5),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: cubit.finish,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFB9C2E2),
                        ),
                        child: Text(l.tourSkip),
                      ),
                      FilledButton(
                        onPressed: cubit.next,
                        style: FilledButton.styleFrom(
                          backgroundColor: Accent.ice,
                          foregroundColor: const Color(0xFF0E1A33),
                        ),
                        child: Text(last ? l.tourDone : l.tourNext),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
