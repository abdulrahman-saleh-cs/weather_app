import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/settings/settings.dart';
import 'package:weather_app/features/weather/presentation/pages/weather/weather.dart';
import 'core/services/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setUp();
  await getIt<CacheHelper>().init();
  runApp(const MyApp());
  // The location step (first-launch permission, or reading the GPS when
  // "Use current location" is on) starts once the first frame is on screen.
  // The home screen waits for it before it loads any weather.
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => getIt<SettingsCubit>().resolveLocationOnStartup(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // One sky for the whole app: the home screen sets it, and every screen
    // (home, cities, notifications, settings) paints it behind itself. The
    // settings are global too: units and language apply everywhere.
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<SkyCubit>()),
        BlocProvider.value(value: getIt<SettingsCubit>()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        // Arabic turns the whole app right-to-left (every screen, dialog and
        // sheet sits below this).
        builder: (context, child) =>
            BlocSelector<SettingsCubit, SettingsState, bool>(
              selector: (state) => state.settings.language.isRtl,
              builder: (context, isRtl) => Directionality(
                textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
                child: OpenSkySplash(child: child!),
              ),
            ),
        home: const WeatherView(),
      ),
    );
  }
}
