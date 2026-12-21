import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/cities/cities.dart';
import 'package:weather_app/features/settings/settings.dart';
import 'package:weather_app/features/weather/presentation/pages/weather/weather.dart';
import 'core/services/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setUp();
  await getIt<CacheHelper>().init();
  // Month and day names for every language the app supports.
  await initializeDateFormatting();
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
        // City names in the app's language, for every screen.
        BlocProvider.value(value: getIt<PlaceLabelsCubit>()),
      ],
      // The app follows the language chosen in the settings: its texts, its
      // font (Arabic has its own) and its direction (Arabic is right-to-left).
      // Only the app's locale and theme change; the screens keep their state.
      child: BlocSelector<SettingsCubit, SettingsState, AppLanguage>(
        selector: (state) => state.settings.language,
        builder: (context, language) => MaterialApp(
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => context.l10n.appName,
          locale: Locale(language.languageCode),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.forLanguage(language.languageCode),
          // Every screen, dialog and sheet sits below this.
          builder: (context, child) => Directionality(
            textDirection: language.isRtl
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: OpenSkySplash(child: child!),
          ),
          home: const WeatherView(),
        ),
      ),
    );
  }
}
