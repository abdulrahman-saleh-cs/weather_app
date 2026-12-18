import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/core/databases/cache/cache_helper.dart';
import 'package:weather_app/core/sky/sky.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';

Future<SkyCubit> newCubit() async {
  SharedPreferences.setMockInitialValues({});
  final cache = CacheHelper();
  await cache.init();
  return SkyCubit(cache: cache, clock: () => DateTime(2026, 12, 16, 12));
}

void main() {
  testWidgets('SkyBackground paints the sky of the SkyCubit and follows it', (tester) async {
    final cubit = (await tester.runAsync(newCubit))!;
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const Scaffold(body: SkyBackground()),
        ),
      ),
    );

    List<Color> painted() =>
        tester.widget<AnimatedWeatherBackground>(find.byType(AnimatedWeatherBackground)).theme.gradient;

    expect(painted(), themeFor(WeatherCondition.clear, DayPhase.noon).gradient);

    cubit.show(WeatherCondition.rain, DayPhase.night);
    await tester.pump();
    expect(painted(), themeFor(WeatherCondition.rain, DayPhase.night).gradient);

    await tester.pumpWidget(const SizedBox()); // stops the animations
  });

  testWidgets('a scrim can be added on top of the sky', (tester) async {
    final cubit = (await tester.runAsync(newCubit))!;
    for (final scrim in SkyScrim.values) {
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: Scaffold(body: SkyBackground(scrim: scrim)),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 1300));
      expect(find.byType(AnimatedWeatherBackground), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
