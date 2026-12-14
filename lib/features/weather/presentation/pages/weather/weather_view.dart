import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import 'package:weather_app/features/cities/cities.dart';
import 'package:weather_app/features/notifications/notifications.dart';
import 'package:weather_app/features/weather/weather.dart';
import 'package:weather_app/core/services/services.dart';
import 'widgets/auto_refresh.dart';

class WeatherView extends StatelessWidget {
  const WeatherView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<WeatherCubit>()),
        BlocProvider(create: (_) => getIt<CitiesCubit>()..load()),
        BlocProvider(create: (_) => getIt<AlertsCubit>()),
        BlocProvider(
          lazy: false,
          create: (_) => getIt<NotificationsCubit>()..load(),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          // Whenever the selected city changes (first load, or picked by the
          // user), load the weather for it.
          BlocListener<CitiesCubit, CitiesState>(
            listenWhen: (previous, current) =>
                current.selected != null &&
                previous.selected != current.selected,
            listener: (context, state) {
              final city = state.selected!;
              context.read<WeatherCubit>().getWeather(
                lat: city.latitude,
                lon: city.longitude,
                cityName: city.name,
              );
              context.read<AlertsCubit>().load(
                lat: city.latitude,
                lon: city.longitude,
                cityName: city.name,
              );
            },
          ),
          // Whenever the alerts of a city are (re)calculated, update the
          // notifications: add the new ones, mark the finished ones.
          BlocListener<AlertsCubit, AlertsState>(
            listenWhen: (previous, current) =>
                current.status == AlertsStatus.ready && previous != current,
            listener: (context, state) =>
                context.read<NotificationsCubit>().sync(
                  cityName: state.cityName,
                  utcOffsetSeconds: state.utcOffsetSeconds,
                  alerts: state.alerts,
                ),
          ),
        ],
        // Refreshes the weather and alerts when the app comes back to the
        // foreground and every few minutes while it stays open.
        child: AutoRefresh(
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
            ),
            child: const Scaffold(body: WeatherBody()),
          ),
        ),
      ),
    );
  }
}
