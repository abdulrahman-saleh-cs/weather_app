import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:weather_app/features/tour/presentation/widgets/coach_overlay.dart';
import 'package:weather_app/features/tour/presentation/manager/tour_cubit.dart';
import 'package:weather_app/features/tour/presentation/widgets/tour_target.dart';

/// Lays the tour over the home screen, once everything it points at exists.
class TourHost extends StatefulWidget {
  const TourHost({super.key, required this.child});

  final Widget child;

  @override
  State<TourHost> createState() => _TourHostState();
}

class _TourHostState extends State<TourHost> {
  Timer? _timer;
  int _readyTicks = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => _check());
  }

  void _check() {
    final cubit = context.read<TourCubit>();
    if (!cubit.state.pending) return;
    // The weather is loaded, the targets are built and nothing covers them.
    final ready =
        (ModalRoute.of(context)?.isCurrent ?? false) &&
        TourStep.values.every((s) => TourTarget.of(s) != null);
    _readyTicks = ready ? _readyTicks + 1 : 0;
    // Two ticks in a row, so the layout has settled.
    if (_readyTicks >= 2) {
      _readyTicks = 0;
      cubit.begin();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = context.select((TourCubit c) => c.state.step);
    return PopScope(
      // The back button skips the tour instead of closing the app.
      canPop: step == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.read<TourCubit>().finish();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          if (step != null) CoachOverlay(step: step),
        ],
      ),
    );
  }
}
