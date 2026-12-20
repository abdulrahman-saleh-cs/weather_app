import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/databases/cache/cache_helper.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';

/// The sky every screen paints behind itself: a weather look and a time of day.
class SkyState extends Equatable {
  const SkyState(this.condition, this.phase);

  final WeatherCondition condition;
  final DayPhase phase;

  WeatherTheme get theme => themeFor(condition, phase);

  @override
  List<Object?> get props => [condition, phase];
}

/// A calm sky from the phone's clock, with no weather effects. Used only on
/// the very first launch, before any real sky has been seen.
SkyState skyFromClock(DateTime now) {
  final hour = now.hour;
  final isDay = hour >= 6 && hour < 19;
  return SkyState(WeatherCondition.clear, phaseFromHour(hour, isDay));
}

/// Holds the sky of the selected city and remembers the last real one, so the
/// next launch can paint it immediately (before any weather has loaded).
class SkyCubit extends Cubit<SkyState> {
  SkyCubit({required CacheHelper cache, DateTime Function()? clock})
      : _cache = cache,
        super(_decode(cache.getString(key: cacheKey)) ??
            skyFromClock((clock ?? DateTime.now)()));

  final CacheHelper _cache;

  /// Where the last real sky is stored. Public because "Clear cached data"
  /// in the settings removes it.
  static const cacheKey = 'last_sky';

  /// Shows [condition] and [phase] behind every screen.
  ///
  /// Set [remember] for the real "now" of the city, so the next launch starts
  /// with it. Leave it off for a preview of another hour.
  void show(WeatherCondition condition, DayPhase phase, {bool remember = false}) {
    final next = SkyState(condition, phase);
    if (next != state) emit(next);
    if (remember) _remember(next);
  }

  void _remember(SkyState sky) {
    final encoded = _encode(sky);
    // Compared with what is really stored (it can be cleared from outside),
    // so the same sky is never written twice.
    if (encoded == _cache.getString(key: cacheKey)) return;
    _cache.saveData(key: cacheKey, value: encoded);
  }

  static String _encode(SkyState sky) => '${sky.condition.name}|${sky.phase.name}';

  /// Null when nothing is stored or the text is not a sky we know.
  static SkyState? _decode(String? text) {
    if (text == null) return null;
    final parts = text.split('|');
    if (parts.length != 2) return null;
    final condition = WeatherCondition.values.asNameMap()[parts[0]];
    final phase = DayPhase.values.asNameMap()[parts[1]];
    if (condition == null || phase == null) return null;
    return SkyState(condition, phase);
  }
}
