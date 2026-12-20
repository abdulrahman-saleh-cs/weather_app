import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/cities/domain/domain.dart';
import 'cities_state.dart';

class CitiesCubit extends Cubit<CitiesState> {
  final SearchCities _searchCities;
  final GetCitiesWeather _getCitiesWeather;
  final GetSavedCities _getSavedCities;
  final SaveCity _saveCity;
  final RemoveCity _removeCity;
  final GetSelectedCity _getSelectedCity;
  final SelectCity _selectCity;

  CitiesCubit({
    required SearchCities searchCities,
    required GetCitiesWeather getCitiesWeather,
    required GetSavedCities getSavedCities,
    required SaveCity saveCity,
    required RemoveCity removeCity,
    required GetSelectedCity getSelectedCity,
    required SelectCity selectCity,
  }) : _searchCities = searchCities,
       _getCitiesWeather = getCitiesWeather,
       _getSavedCities = getSavedCities,
       _saveCity = saveCity,
       _removeCity = removeCity,
       _getSelectedCity = getSelectedCity,
       _selectCity = selectCity,
       super(const CitiesState());

  static const _minQueryLength = 2;
  static const _debounceDuration = Duration(milliseconds: 400);

  Timer? _debounce;
  String _lastQuery = '';

  /// Distance under which a saved city with the same name counts as "the city
  /// the phone is in".
  static const _sameCityKm = 50.0;

  /// Farthest a search result may be from the phone to be taken as its city.
  static const _maxMatchKm = 150.0;

  Future<void>? _loadFuture;

  /// Loads saved cities and the selected one. The first launch saves the default city.
  Future<void> load() => _loadFuture = _load();

  Future<void> _load() async {
    final selected = (await _getSelectedCity()).getOrElse(
      () => CityEntity.defaultCity,
    );
    var saved = (await _getSavedCities()).getOrElse(() => const []);

    if (!saved.contains(selected)) {
      await _saveCity(selected);
      saved = [selected, ...saved];
    }
    emit(state.copyWith(saved: saved, selected: selected));
  }

  /// Fetches current weather for every saved city (one request).
  /// Failures are ignored: cards simply keep their previous values.
  Future<void> loadWeather() async {
    final cities = state.saved;
    if (cities.isEmpty) return;

    final result = await _getCitiesWeather(cities);
    if (isClosed) return;
    result.fold((_) {}, (list) {
      emit(
        state.copyWith(
          weather: {
            ...state.weather,
            for (var i = 0; i < cities.length && i < list.length; i++)
              cities[i]: list[i],
          },
        ),
      );
    });
  }

  /// The phone is in the city called [name] (found from its GPS position). Adds
  /// that city to the saved cities when it is not there yet, and selects it (so
  /// the Cities screen marks it and it stays the city when the GPS switch is
  /// turned off). Never throws; if anything fails the list stays as it was.
  Future<void> addDetectedCity({
    required String name,
    required double latitude,
    required double longitude,
  }) async {
    try {
      // Wait for the saved cities to be loaded, so this change is not lost.
      await _loadFuture;
      if (isClosed) return;

      final lowerName = name.toLowerCase();
      final matches = state.saved.where(
        (c) =>
            c.name.toLowerCase() == lowerName &&
            _distanceKm(c.latitude, c.longitude, latitude, longitude) <
                _sameCityKm,
      );
      if (matches.isNotEmpty) {
        await _select(matches.first); // already in the list: just select it
        return;
      }

      // Use the search result of that name that is nearest to the phone, so the
      // saved city has the same coordinates every time (and is never added twice).
      final found = (await _searchCities(name)).getOrElse(() => const []);
      CityEntity? nearest;
      var best = double.infinity;
      for (final c in found) {
        final d = _distanceKm(c.latitude, c.longitude, latitude, longitude);
        if (d < best) {
          best = d;
          nearest = c;
        }
      }
      final city = (nearest != null && best <= _maxMatchKm)
          ? nearest
          : CityEntity(
              name: name,
              country: '',
              region: '',
              latitude: (latitude * 100).roundToDouble() / 100,
              longitude: (longitude * 100).roundToDouble() / 100,
            );
      if (isClosed) return;

      await _saveCity(city);
      final saved = (await _getSavedCities()).getOrElse(
        () => [city, ...state.saved],
      );
      if (isClosed) return;
      emit(state.copyWith(saved: saved));
      await _select(city);
      await loadWeather();
    } catch (_) {
      // The list simply stays as it was.
    }
  }

  Future<void> _select(CityEntity city) async {
    if (state.selected == city) return;
    await _selectCity(city);
    if (!isClosed) emit(state.copyWith(selected: city));
  }

  static double _distanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    double rad(double degrees) => degrees * math.pi / 180;
    final dLat = rad(lat2 - lat1);
    final dLon = rad(lon2 - lon1);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat1)) *
            math.cos(rad(lat2)) *
            math.pow(math.sin(dLon / 2), 2);
    return 2 * 6371.0 * math.asin(math.sqrt(a));
  }

  /// Debounced search; ignores answers that arrive after a newer query.
  void search(String query) {
    _debounce?.cancel();
    final q = query.trim();
    _lastQuery = q;

    if (q.length < _minQueryLength) {
      emit(state.copyWith(results: const [], searchStatus: SearchStatus.idle));
      return;
    }

    emit(state.copyWith(searchStatus: SearchStatus.loading));
    _debounce = Timer(_debounceDuration, () async {
      final result = await _searchCities(q);
      if (isClosed || q != _lastQuery) return;
      result.fold(
        (failure) => emit(
          state.copyWith(
            results: const [],
            searchStatus: SearchStatus.failure,
            errorMessage: failure.errMessage,
          ),
        ),
        (cities) => emit(
          state.copyWith(results: cities, searchStatus: SearchStatus.success),
        ),
      );
    });
  }

  /// Saves (if new) and selects a city. The weather screen reacts to [CitiesState.selected].
  Future<void> choose(CityEntity city) async {
    await _saveCity(city);
    await _selectCity(city);
    final saved = (await _getSavedCities()).getOrElse(() => [city]);
    emit(
      state.copyWith(
        saved: saved,
        selected: city,
        results: const [],
        searchStatus: SearchStatus.idle,
      ),
    );
  }

  /// Removes a saved city. The last remaining city cannot be removed.
  /// The list updates immediately; saving happens afterwards (a swiped card
  /// must leave the widget tree in the same frame).
  Future<void> remove(CityEntity city) async {
    if (state.saved.length <= 1) return;

    final remaining = [
      for (final c in state.saved)
        if (c != city) c,
    ];
    final removedSelected = state.selected == city;
    final selected = removedSelected ? remaining.first : state.selected;
    emit(state.copyWith(saved: remaining, selected: selected));

    await _removeCity(city);
    if (removedSelected && selected != null) await _selectCity(selected);
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
