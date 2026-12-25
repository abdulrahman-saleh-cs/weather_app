import 'package:weather_app/features/push/push.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import 'package:weather_app/features/cities/cities.dart';
import 'package:weather_app/features/cities/presentation/manager/country_names_ar.dart';
import 'package:weather_app/features/notifications/notifications.dart';
import 'package:weather_app/features/settings/settings.dart';
import 'package:weather_app/features/weather/weather.dart';
import 'package:weather_app/core/services/services.dart';

import 'package:weather_app/features/device_widgets/device_widget_sync.dart';

import 'widgets/auto_refresh.dart';
import 'widgets/open_tapped_alert.dart';

/// Tells the push feature which cities are saved, and how they are called in the
/// app's language (the server writes the text of the push with that name).
void _syncPushCities(BuildContext context) {
  final labels = context.read<PlaceLabelsCubit>().state;
  context.read<PushCubit>().updateCities([
    for (final c in context.read<CitiesCubit>().state.saved)
      PushCity(
        name: c.name,
        label: countryName(
          labels.nameOf(c.name),
          Localizations.localeOf(context).languageCode,
        ),
        // About 1 km is precise enough for a forecast, and tells less.
        latitude: double.parse(c.latitude.toStringAsFixed(2)),
        longitude: double.parse(c.longitude.toStringAsFixed(2)),
      ),
  ]);
}

/// The place whose weather the home screen shows.
typedef _Place = ({double lat, double lon, String name});

/// - While the start-up location step is running: `null` (wait, so the home
///   screen never shows one city and then jumps to another).
/// - "Use current location" on and a position known: the phone's position.
/// - Otherwise: the selected city (`null` until the saved cities are loaded).
///
/// [currentLocationLabel] names the phone's position when the name of the city
/// could not be found.
_Place? _placeFor(
  SettingsState settings,
  CityEntity? selected,
  String currentLocationLabel,
) {
  if (settings.startupPending) return null;
  final gps = settings.settings.useCurrentLocation
      ? settings.deviceLocation
      : null;
  if (gps != null) {
    return (
      lat: gps.latitude,
      lon: gps.longitude,
      name: gps.name ?? currentLocationLabel,
    );
  }
  if (selected == null) return null;
  return (lat: selected.latitude, lon: selected.longitude, name: selected.name);
}

void _showPlace(BuildContext context) {
  final place = _placeFor(
    context.read<SettingsCubit>().state,
    context.read<CitiesCubit>().state.selected,
    context.l10n.currentLocation,
  );
  if (place == null) return;
  // The name of this place in the app's language (shown instead of the name
  // it is saved with; the weather and the alerts keep using the saved one).
  context.read<PlaceLabelsCubit>().ensure([
    PlaceRef(name: place.name, latitude: place.lat, longitude: place.lon),
  ]);
  context.read<WeatherCubit>().getWeather(
    lat: place.lat,
    lon: place.lon,
    cityName: place.name,
  );
  context.read<AlertsCubit>().load(
    lat: place.lat,
    lon: place.lon,
    cityName: place.name,
  );
}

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
          // Whenever the place on screen changes (the selected city, or the
          // phone's position), load the weather for it. Both listeners ask the
          // same question, `_placeFor`, so a change that does not move the
          // place (a city picked while the GPS is on) loads nothing.
          BlocListener<CitiesCubit, CitiesState>(
            listenWhen: (previous, current) =>
                _placeFor(
                  context.read<SettingsCubit>().state,
                  previous.selected,
                  context.l10n.currentLocation,
                ) !=
                _placeFor(
                  context.read<SettingsCubit>().state,
                  current.selected,
                  context.l10n.currentLocation,
                ),
            listener: (context, _) => _showPlace(context),
          ),
          BlocListener<SettingsCubit, SettingsState>(
            // Only what can move the place (CitiesCubit is not readable from
            // here, so `_showPlace` does the rest with the real selected city).
            listenWhen: (previous, current) =>
                previous.startupPending != current.startupPending ||
                previous.settings.useCurrentLocation !=
                    current.settings.useCurrentLocation ||
                previous.deviceLocation != current.deviceLocation,
            listener: (context, _) => _showPlace(context),
          ),
          // The saved cities: find their names in the app's language.
          BlocListener<CitiesCubit, CitiesState>(
            listenWhen: (previous, current) => previous.saved != current.saved,
            listener: (context, state) {
              context.read<PlaceLabelsCubit>().ensure([
                for (final c in state.saved)
                  PlaceRef(
                    name: c.name,
                    latitude: c.latitude,
                    longitude: c.longitude,
                  ),
              ]);
              _syncPushCities(context);
            },
          ),
          // A city got its name in the app's language: tell the push feature.
          BlocListener<PlaceLabelsCubit, PlaceLabelsState>(
            listener: (context, _) => _syncPushCities(context),
          ),
          // A push was tapped: open the Notifications screen.
          BlocListener<PushCubit, PushState>(
            listenWhen: (previous, current) =>
                current.openRequested && !previous.openRequested,
            listener: (context, _) {
              context.read<PushCubit>().consumeOpenRequest();
              openTappedAlert(context);
            },
          ),
          // The phone is in a named city: make sure it is in the Cities list.
          BlocListener<SettingsCubit, SettingsState>(
            listenWhen: (previous, current) =>
                current.settings.useCurrentLocation &&
                current.deviceLocation?.name != null &&
                previous.deviceLocation != current.deviceLocation,
            listener: (context, state) {
              final gps = state.deviceLocation!;
              context.read<CitiesCubit>().addDetectedCity(
                name: gps.name!,
                latitude: gps.latitude,
                longitude: gps.longitude,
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
        child: DeviceWidgetSync(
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
      ),
    );
  }
}
