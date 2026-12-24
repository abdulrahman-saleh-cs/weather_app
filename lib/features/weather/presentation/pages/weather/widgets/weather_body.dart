import 'package:weather_app/features/tour/presentation/tour_cubit.dart';
import 'package:weather_app/features/tour/presentation/tour_target.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import 'package:weather_app/features/cities/cities.dart';
import 'package:weather_app/features/notifications/notifications.dart';
import 'package:weather_app/features/settings/settings.dart';
import '../../../manager/manager.dart';
import '../../../mappers/precipitation_kind.dart';
import '../../../mappers/weather_sky.dart';
import '../../../mappers/weather_ui_mapper.dart';
import '../layouts/layouts.dart';
import 'current_weather_section.dart';
import 'hourly_forecast_card.dart';
import 'next_forecast_card.dart';
import 'weather_error_view.dart';
import 'weather_header.dart';
import 'weather_metrics_bar.dart';
import 'weather_skeleton.dart';

class WeatherBody extends StatelessWidget {
  const WeatherBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // One sky for the whole screen. It is never rebuilt when the state
        // changes, so a new city or hour morphs it instead of cutting.
        const SkyBackground(),
        BlocListener<WeatherCubit, WeatherState>(
          // Tell every screen which sky to paint: the selected hour of the city.
          listenWhen: (_, current) => current is WeatherSuccess,
          listener: (context, state) {
            final sky = skyFor(state as WeatherSuccess);
            context.read<SkyCubit>().show(
              sky.condition,
              sky.phase,
              remember: sky.isNow,
            );
            // "Last updated" in the settings (no change when only the selected
            // hour changed).
            context.read<SettingsCubit>().markUpdated(
              state.updatedAt ?? DateTime.now(),
            );
          },
          child: BlocBuilder<WeatherCubit, WeatherState>(
            builder: (context, state) => AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              layoutBuilder: (current, previous) => Stack(
                fit: StackFit.expand,
                children: [...previous, if (current != null) current],
              ),
              child: switch (state) {
                final WeatherSuccess success => _Content(
                  key: const ValueKey('content'),
                  state: success,
                ),
                final WeatherFailure failure => WeatherErrorView(
                  key: const ValueKey('error'),
                  message: localizedError(context.l10n, failure.errMessage),
                  cityName: context.placeName(failure.cityName),
                ),
                final WeatherLoading loading => WeatherSkeleton(
                  key: const ValueKey('skeleton'),
                  cityName: context.placeName(loading.cityName),
                ),
                _ => const WeatherSkeleton(
                  key: ValueKey('skeleton'),
                  cityName: '',
                ),
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({super.key, required this.state});
  final WeatherSuccess state;

  @override
  Widget build(BuildContext context) {
    final weather = state.weather;
    final hour = weather.hourlyForecast[state.selectedHour];
    final cubit = context.read<WeatherCubit>();
    // The weather service sends Celsius and km/h; the user's choice is applied
    // only when a number is shown.
    final settings = context.select((SettingsCubit c) => c.state.settings);
    final tempUnit = settings.temperatureUnit;

    // The look of the selected hour (the same one the sky is showing).
    final condition = skyFor(state).condition;

    // Sections are built once; each layout only decides where they go.
    // The city's name in the app's language.
    final cityName = context.placeName(weather.cityName);
    final hero = CurrentWeatherSection(
      condition: condition,
      isNight: hour.isNight,
      currentDegree: tempUnit.fromCelsius(hour.temperature),
      maxDegree: tempUnit.fromCelsius(weather.tempMax),
      minDegree: tempUnit.fromCelsius(weather.tempMin),
    );
    // The chance is the day's highest, so the tile names what the DAY brings
    // (rain, snow, hail ...), not what falls this minute.
    final dayCode = weather.dailyForecast.isNotEmpty
        ? weather.dailyForecast.first.weatherCode
        : weather.weatherCode;
    final metrics = WeatherMetricsBar(
      precipitationChance: weather.rainChance,
      precipitationKind: precipitationKindFor(kDebugWeatherCode ?? dayCode),
      humidity: weather.humidity,
      windSpeed: weather.windSpeed,
      windUnit: settings.windSpeedUnit,
    );
    final hourly = TourTarget(
      step: TourStep.hourly,
      child: HourlyForecastCard(
        hours: weather.hourlyForecast,
        onSelected: cubit.selectHour,
        selectedIndex: state.selectedHour,
        cityNow: weather.cityNow,
      ),
    );
    final daily = NextForecastCard(days: weather.dailyForecast);
    // Mouse users cannot pull to refresh, so wide layouts get a refresh button.
    final openCities = () => CitiesView.open(context);
    // The bell number counts notifications the user has not seen yet.
    final alertCount = context.select(
      (NotificationsCubit c) => c.state.unseenCount,
    );
    void openAlerts() => NotificationsView.open(context);
    void openSettings() => SettingsView.open(context);
    final alerts = context.read<AlertsCubit>();
    // Pull-to-refresh and the refresh button reload the alerts too.
    Future<void> refresh() {
      alerts.refresh();
      return cubit.refresh();
    }

    final wideHeader = WeatherHeader(
      cityName: cityName,
      onCityTap: openCities,
      onRefreshTap: refresh,
      onBellTap: openAlerts,
      onSettingsTap: openSettings,
      alertCount: alertCount,
    );

    // The sky is painted by WeatherBody, behind this.
    return SafeArea(
          child: ResponsiveBuilder(
            mobile: (_) => WeatherMobileLayout(
              onRefresh: refresh,
              header: WeatherHeader(
                cityName: cityName,
                onCityTap: openCities,
                onBellTap: openAlerts,
                onSettingsTap: openSettings,
                alertCount: alertCount,
              ),
              hero: hero,
              metrics: metrics,
              hourly: hourly,
              daily: daily,
            ),
            tablet: (_) => WeatherTabletLayout(
              onRefresh: refresh,
              header: wideHeader,
              hero: hero,
              metrics: metrics,
              hourly: hourly,
              daily: daily,
            ),
            desktop: (_) => WeatherDesktopLayout(
              onRefresh: refresh,
              sidebar: WeatherSidebar(
                cityName: cityName,
                temperature: tempUnit.fromCelsius(hour.temperature),
                condition: condition,
                isNight: hour.isNight,
                // Like the bell: nothing happens while alerts are off.
                onAlertsTap: settings.weatherAlertsEnabled ? openAlerts : null,
                onSettingsTap: openSettings,
              ),
              header: wideHeader,
              hero: hero,
              metrics: metrics,
              hourly: hourly,
              daily: daily,
            ),
          ),
    );
  }
}
