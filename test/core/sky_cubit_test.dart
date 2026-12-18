import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/core/databases/cache/cache_helper.dart';
import 'package:weather_app/core/sky/sky.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';

Future<CacheHelper> cacheWith(Map<String, Object> saved) async {
  SharedPreferences.setMockInitialValues(saved);
  final cache = CacheHelper();
  await cache.init();
  return cache;
}

DateTime at(int hour) => DateTime(2026, 12, 16, hour);

void main() {
  group('skyFromClock', () {
    const expected = <int, DayPhase>{
      3: DayPhase.night,
      5: DayPhase.night,
      7: DayPhase.morning,
      12: DayPhase.noon,
      17: DayPhase.sunset,
      18: DayPhase.sunset,
      19: DayPhase.night,
      23: DayPhase.night,
    };

    expected.forEach((hour, phase) {
      test('$hour:00 is ${phase.name}', () {
        expect(skyFromClock(at(hour)), SkyState(WeatherCondition.clear, phase));
      });
    });
  });

  group('SkyCubit', () {
    test('a first launch paints a calm sky from the clock', () async {
      final cubit = SkyCubit(cache: await cacheWith({}), clock: () => at(12));
      expect(cubit.state, const SkyState(WeatherCondition.clear, DayPhase.noon));
    });

    test('the last sky that was remembered is painted first', () async {
      final cache = await cacheWith({});
      SkyCubit(cache: cache, clock: () => at(12))
          .show(WeatherCondition.snow, DayPhase.night, remember: true);

      final nextLaunch = SkyCubit(cache: cache, clock: () => at(12));
      expect(nextLaunch.state, const SkyState(WeatherCondition.snow, DayPhase.night));
    });

    test('a preview of another hour is shown but not remembered', () async {
      final cache = await cacheWith({});
      final cubit = SkyCubit(cache: cache, clock: () => at(12));
      cubit.show(WeatherCondition.rain, DayPhase.night); // remember: false

      expect(cubit.state, const SkyState(WeatherCondition.rain, DayPhase.night));
      final nextLaunch = SkyCubit(cache: cache, clock: () => at(12));
      expect(nextLaunch.state, const SkyState(WeatherCondition.clear, DayPhase.noon));
    });

    test('a damaged saved value falls back to the clock sky', () async {
      for (final damaged in ['nonsense', 'snow|midnight', 'blizzard|night', '']) {
        final cache = await cacheWith({'last_sky': damaged});
        final cubit = SkyCubit(cache: cache, clock: () => at(12));
        expect(
          cubit.state,
          const SkyState(WeatherCondition.clear, DayPhase.noon),
          reason: 'saved value "$damaged"',
        );
      }
    });

    test('it only emits when the sky really changes', () async {
      final cubit = SkyCubit(cache: await cacheWith({}), clock: () => at(12));
      final emitted = <SkyState>[];
      final subscription = cubit.stream.listen(emitted.add);

      cubit.show(WeatherCondition.rain, DayPhase.night);
      cubit.show(WeatherCondition.rain, DayPhase.night); // same: no emission
      cubit.show(WeatherCondition.snow, DayPhase.night);
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(emitted, const [
        SkyState(WeatherCondition.rain, DayPhase.night),
        SkyState(WeatherCondition.snow, DayPhase.night),
      ]);
    });
  });
}
