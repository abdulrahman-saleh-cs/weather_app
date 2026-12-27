import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:weather_app/features/tour/domain/repositories/tour_repository.dart';

/// The highlighted controls, in the order they are explained.
enum TourStep { city, hourly, alerts, settings }

class TourState extends Equatable {
  const TourState({this.step, this.pending = false});

  /// The step on screen, or null when the tour is not running.
  final TourStep? step;

  /// Waiting for the home screen to be ready.
  final bool pending;

  @override
  List<Object?> get props => [step, pending];
}

class TourCubit extends Cubit<TourState> {
  TourCubit(this._repository)
    : super(TourState(pending: !_repository.seen));

  final TourRepository _repository;

  void begin() => emit(TourState(step: TourStep.values.first));

  void next() {
    final step = state.step;
    if (step == null) return;
    if (step == TourStep.values.last) {
      finish();
    } else {
      emit(TourState(step: TourStep.values[step.index + 1]));
    }
  }

  /// "Done" and "Skip" both mean: do not show it again by itself.
  void finish() {
    emit(const TourState());
    _repository.markSeen();
  }

  void replay() => emit(const TourState(pending: true));
}
