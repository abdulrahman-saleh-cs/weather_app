import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/params/params.dart';
import 'package:weather_app/features/weather/domain/domain.dart';
import 'weather_state.dart';
import '../mappers/weather_ui_mapper.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final GetWeather _getWeatherUseCase;
  WeatherParams? _lastParams;

  /// Counts requests, so a slow old answer can never replace a newer one.
  int _requestId = 0;

  /// When the weather was last loaded successfully.
  DateTime? _lastLoaded;

  WeatherCubit({required GetWeather getWeatherUseCase})
    : _getWeatherUseCase = getWeatherUseCase,
      super(WeatherInitial());

  /// First load (shows the loading screen).
  Future<void> getWeather({
    required double lat,
    required double lon,
    required String cityName,
  }) async {
    _lastParams = WeatherParams(lat: lat, lon: lon, cityName: cityName);
    _lastLoaded = null; // a new city: nothing is loaded yet
    emit(WeatherLoading(cityName: cityName));
    await _load(showError: true);
  }

  /// Pull-to-refresh: keeps the current screen visible while loading.
  /// Returns false when no fresh weather could be loaded.
  Future<bool> refresh() async {
    if (_lastParams == null) return true;
    return _load(showError: state is! WeatherSuccess);
  }

  /// Automatic refresh (the app comes back to the foreground, or a timer):
  /// only reloads when the data is older than [maxAge], and keeps the hour the
  /// user has selected.
  Future<void> refreshIfStale(Duration maxAge) async {
    if (_lastParams == null) return;
    final last = _lastLoaded;
    if (last != null && DateTime.now().difference(last) < maxAge) return;
    await _load(showError: state is! WeatherSuccess, keepSelectedHour: true);
  }

  /// "Retry" button on the error screen.
  Future<void> retry() async {
    final p = _lastParams;
    if (p == null) return;
    await getWeather(lat: p.lat, lon: p.lon, cityName: p.cityName);
  }

  Future<bool> _load({
    required bool showError,
    bool keepSelectedHour = false,
  }) async {
    final id = ++_requestId;
    final result = await _getWeatherUseCase(_lastParams!);
    // A newer request (for example another city) replaced this one.
    if (isClosed || id != _requestId) return true;
    return result.fold(
      (failure) {
        if (showError) {
          emit(
            WeatherFailure(
              failure.errMessage,
              type: failure.type,
              cityName: _lastParams?.cityName ?? '',
            ),
          );
        }
        return false;
      },
      (weather) {
        final current = state;
        final fromSavedCopy = weather.savedAt != null;
        // Offline refresh: never replace what is on screen with an older saved
        // copy of the same city.
        if (fromSavedCopy &&
            current is WeatherSuccess &&
            current.weather.cityName == weather.cityName) {
          return false;
        }
        // A saved copy is not "loaded": the next automatic refresh tries again.
        _lastLoaded = fromSavedCopy ? null : DateTime.now();
        final keep = keepSelectedHour && current is WeatherSuccess
            ? current.selectedHour
            : null;
        final hour = keep != null && keep < weather.hourlyForecast.length
            ? keep
            : _nowIndex(weather);
        emit(
          WeatherSuccess(
            weather,
            selectedHour: hour,
            updatedAt: weather.savedAt ?? _lastLoaded,
          ),
        );
        return !fromSavedCopy;
      },
    );
  }

  void selectHour(int index) {
    final s = state;
    if (s is WeatherSuccess) emit(s.copyWith(selectedHour: index));
  }

  int _nowIndex(WeatherEntity weather) {
    final nowHour = weather.cityNow.hour;
    final index = weather.hourlyForecast.indexWhere(
      (h) => int.parse(h.time.split(':').first) == nowHour,
    );
    return index < 0 ? 0 : index;
  }
}
