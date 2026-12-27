import 'package:flutter/widgets.dart';

import 'package:weather_app/features/tour/presentation/manager/tour_cubit.dart';

/// Marks a control the tour can point at. It changes nothing on screen.
class TourTarget extends StatefulWidget {
  const TourTarget({super.key, required this.step, required this.child});

  final TourStep step;
  final Widget child;

  static final Map<TourStep, List<BuildContext>> _found = {};

  /// The newest mounted widget of [step], if any.
  static BuildContext? of(TourStep step) => _found[step]?.lastOrNull;

  @override
  State<TourTarget> createState() => _TourTargetState();
}

class _TourTargetState extends State<TourTarget> {
  @override
  void initState() {
    super.initState();
    TourTarget._found.putIfAbsent(widget.step, () => []).add(context);
  }

  @override
  void dispose() {
    TourTarget._found[widget.step]?.remove(context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
