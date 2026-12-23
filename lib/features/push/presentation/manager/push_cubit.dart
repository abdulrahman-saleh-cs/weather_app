import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/push/domain/domain.dart';

import 'push_state.dart';

/// Keeps this phone registered for push alerts:
///  - asks for the notification permission when "Weather alerts" is on,
///  - tells the server this phone's token, language and saved cities, and again
///    whenever one of them changes,
///  - tells the server to stop when the switch is turned off,
///  - reports the pushes that arrive while the app is open, and the taps on
///    pushes.
///
/// It does nothing on a phone that cannot get pushes (iPhone, no Firebase).
class PushCubit extends Cubit<PushState> {
  PushCubit({
    required PushRepository repository,
    required PushInputs initial,
    required Stream<PushInputs> changes,
    required Future<bool> Function() openAppSettings,
  }) : _repository = repository,
       _inputs = initial,
       _openAppSettings = openAppSettings,
       super(const PushState()) {
    _inputsSub = changes.listen(_onInputs);
  }

  final PushRepository _repository;
  final Future<bool> Function() _openAppSettings;

  static const _maxCities = 20;
  static const _maxFailures = 3;

  PushInputs _inputs;
  List<PushCity> _cities = const [];
  PushRegistration? _registered;
  bool _started = false;
  bool _ready = false;
  int _failures = 0;
  Timer? _debounce;
  Timer? _retry;
  StreamSubscription<PushInputs>? _inputsSub;
  final List<StreamSubscription<dynamic>> _subs = [];

  /// Call once, after the start-up location step (two system questions at the
  /// same time would clash).
  Future<void> start() async {
    if (_started) return;
    _started = true;
    _ready = await _repository.start();
    if (isClosed) return;
    if (!_ready) {
      emit(state.copyWith(permission: PushPermission.unsupported));
      return;
    }
    _subs.add(
      _repository.tokenRefreshes.listen((_) {
        _registered = null;
        _scheduleSync();
      }),
    );
    _subs.add(
      _repository.foregroundMessages.listen(
        (message) => emit(state.copyWith(incoming: message)),
      ),
    );
    _subs.add(
      _repository.opened.listen(
        (_) => emit(state.copyWith(openRequested: true)),
      ),
    );
    if (await _repository.launchedFromNotification() && !isClosed) {
      emit(state.copyWith(openRequested: true));
    }
    await _apply(ask: true);
  }

  /// The saved cities changed (or their names in the app's language did).
  void updateCities(List<PushCity> cities) {
    _cities = cities;
    _scheduleSync();
  }

  void requestOpen() => emit(state.copyWith(openRequested: true));

  void consumeOpenRequest() => emit(state.copyWith(openRequested: false));

  Future<void> openSettings() => _openAppSettings();

  void _onInputs(PushInputs next) {
    final turnedOn = next.alertsOn && !_inputs.alertsOn;
    _inputs = next;
    if (!_ready) return;
    if (turnedOn || !next.alertsOn) {
      _apply(ask: turnedOn);
    } else {
      _scheduleSync(); // the language or units changed
    }
  }

  /// Switch on: make sure the permission is there (asking when it was never
  /// asked), then register. Switch off: tell the server to stop.
  Future<void> _apply({bool ask = false}) async {
    if (!_ready || isClosed) return;
    if (!_inputs.alertsOn) {
      _registered = null;
      await _repository.disable();
      return;
    }
    var permission = await _repository.permission();
    if (permission == PushPermission.notAsked && ask) {
      permission = await _repository.requestPermission();
    }
    if (isClosed) return;
    emit(state.copyWith(permission: permission));
    if (permission != PushPermission.granted) {
      _registered = null;
      await _repository.disable();
      return;
    }
    _scheduleSync();
  }

  /// Several changes often come together (a city, then its name): one write.
  void _scheduleSync() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 2), _sync);
  }

  Future<void> _sync() async {
    if (!_ready || isClosed || !_inputs.alertsOn) return;
    if (state.permission != PushPermission.granted || _cities.isEmpty) return;

    final next = PushRegistration(
      language: _inputs.language,
      temperatureUnit: _inputs.temperatureUnit,
      windUnit: _inputs.windUnit,
      cities: _cities.take(_maxCities).toList(),
    );
    if (next == _registered) return;

    if (await _repository.register(next)) {
      _registered = next;
      _failures = 0;
    } else if (++_failures < _maxFailures) {
      _retry?.cancel();
      _retry = Timer(const Duration(seconds: 60), _scheduleSync);
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _retry?.cancel();
    _inputsSub?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
