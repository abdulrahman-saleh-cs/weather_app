import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/params/params.dart';
import 'package:weather_app/features/alerts/domain/domain.dart';
import 'alerts_state.dart';

class AlertsCubit extends Cubit<AlertsState> {
  final GetAlerts _getAlerts;
  WeatherParams? _last;

  /// When the alerts were last calculated successfully.
  DateTime? _lastLoaded;

  AlertsCubit({required GetAlerts getAlerts})
    : _getAlerts = getAlerts,
      super(const AlertsState());

  /// A new city: forget the old alerts and load the new ones.
  Future<void> load({
    required double lat,
    required double lon,
    required String cityName,
  }) async {
    _last = WeatherParams(lat: lat, lon: lon, cityName: cityName);
    _lastLoaded = null; // a new city: nothing is loaded yet
    emit(AlertsState(cityName: cityName));
    await _fetch();
  }

  /// Same city again (pull-to-refresh): keeps the current alerts visible.
  Future<void> refresh() => _fetch();

  /// Automatic refresh (the app comes back to the foreground, or a timer):
  /// only reloads when the alerts are older than [maxAge].
  Future<void> refreshIfStale(Duration maxAge) {
    final last = _lastLoaded;
    if (last != null && DateTime.now().difference(last) < maxAge) {
      return Future.value();
    }
    return _fetch();
  }

  /// "Retry" button on the error message.
  Future<void> retry() async {
    final p = _last;
    if (p == null) return;
    await load(lat: p.lat, lon: p.lon, cityName: p.cityName);
  }

  Future<void> _fetch() async {
    final params = _last;
    if (params == null) return;

    final result = await _getAlerts(params);

    // A newer city was chosen (or the screen closed) while we were waiting.
    if (isClosed || params != _last) return;

    result.fold(
      (failure) {
        if (state.status != AlertsStatus.ready) {
          emit(
            state.copyWith(
              status: AlertsStatus.failed,
              errMessage: failure.errMessage,
              errorType: failure.type,
            ),
          );
        }
      },
      (report) {
        _lastLoaded = DateTime.now();
        emit(
          AlertsState(
            status: AlertsStatus.ready,
            cityName: params.cityName,
            alerts: report.alerts,
            utcOffsetSeconds: report.utcOffsetSeconds,
          ),
        );
      },
    );
  }
}
