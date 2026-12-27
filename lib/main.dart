import 'package:weather_app/di/service_locator.dart';
import 'package:weather_app/core/weather_ui/hover_effect.dart';
import 'package:weather_app/features/tour/presentation/manager/tour_cubit.dart';
import 'package:weather_app/features/tour/presentation/widgets/tour_host.dart';
import 'package:weather_app/features/push/push.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/cities/cities.dart';
import 'package:weather_app/features/settings/settings.dart';
import 'package:weather_app/features/weather/presentation/pages/weather/weather.dart';


/// Lets the app show a banner for a push that arrives while it is open, on top
/// of whatever screen is showing.
final GlobalKey<ScaffoldMessengerState> _messengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Used by the Esc key to go back one screen.
final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

KeyEventResult _goBackOnEscape(FocusNode _, KeyEvent event) {
  if (event is! KeyDownEvent ||
      event.logicalKey != LogicalKeyboardKey.escape) {
    return KeyEventResult.ignored;
  }
  _navigatorKey.currentState?.maybePop();
  return KeyEventResult.handled;
}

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
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    await getIt<SettingsCubit>().resolveLocationOnStartup();
    // Push alerts start after it: two system questions must not clash.
    await getIt<PushCubit>().start();
  });
}

/// A push arrived while the app is open: the system shows nothing then, so the
/// app shows its own banner. Tapping it opens the Notifications screen.
void _showPushBanner(PushMessage message) {
  final messenger = _messengerKey.currentState;
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 8),
        backgroundColor: const Color(0xFF1F2447),
        content: HoverEffect(
          scale: 1,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              messenger.hideCurrentSnackBar();
              getIt<PushCubit>().requestOpen();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (message.title.isNotEmpty)
                  Text(
                    message.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                if (message.body.isNotEmpty) Text(message.body),
              ],
            ),
          ),
        ),
      ),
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
        BlocProvider.value(value: getIt<PushCubit>()),
        BlocProvider.value(value: getIt<TourCubit>()),
      ],
      // The app follows the language chosen in the settings: its texts, its
      // font (Arabic has its own) and its direction (Arabic is right-to-left).
      // Only the app's locale and theme change; the screens keep their state.
      child: BlocListener<PushCubit, PushState>(
        listenWhen: (previous, current) =>
            current.incoming != null && current.incoming != previous.incoming,
        listener: (context, state) => _showPushBanner(state.incoming!),
        child: BlocSelector<SettingsCubit, SettingsState, AppLanguage>(
          selector: (state) => state.settings.language,
          builder: (context, language) => MaterialApp(
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: _messengerKey,
            navigatorKey: _navigatorKey,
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
              // The weather of the sky also lands on the glass cards.
              child: Builder(
                builder: (context) => CardWeather(
                  fx: context.select((SkyCubit c) => c.state.theme.fx),
                  enabled: context.select(
                    (SettingsCubit c) => c.state.settings.cardEffectsEnabled,
                  ),
                  child: WeatherSound(
                    fx: context.select((SkyCubit c) => c.state.theme.fx),
                    enabled: context.select(
                      (SettingsCubit c) => c.state.settings.soundsEnabled,
                    ),
                    inBackground: context.select(
                      (SettingsCubit c) => c.state.settings.soundsInBackground,
                    ),
                    child: Focus(
                      canRequestFocus: false,
                      onKeyEvent: _goBackOnEscape,
                      child: OpenSkySplash(child: child!),
                    ),
                  ),
                ),
              ),
            ),
            home: const TourHost(child: WeatherView()),
          ),
        ),
      ),
    );
  }
}
