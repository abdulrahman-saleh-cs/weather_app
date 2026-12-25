import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';
import 'package:weather_app/features/cities/cities.dart';
import 'package:weather_app/features/cities/presentation/manager/country_names_ar.dart';
import 'package:weather_app/features/settings/settings.dart';
import 'package:weather_app/features/weather/weather.dart';

import 'widget_bridge.dart';

/// Sends what the home screen shows to the phone's widgets, again whenever the
/// weather, the city's name, the unit or the language changes.
class DeviceWidgetSync extends StatefulWidget {
  const DeviceWidgetSync({super.key, required this.child});

  final Widget child;

  @override
  State<DeviceWidgetSync> createState() => _DeviceWidgetSyncState();
}

class _DeviceWidgetSyncState extends State<DeviceWidgetSync> {
  Map<String, String>? _sent;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WeatherCubit>().state;
    final settings = context.watch<SettingsCubit>().state.settings;
    final labels = context.watch<PlaceLabelsCubit>().state;

    if (state is WeatherSuccess) {
      final weather = state.weather;
      final time = state.updatedAt ?? DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');

      final values = {
        'city': countryName(
          labels.nameOf(weather.cityName),
          Localizations.localeOf(context).languageCode,
        ),
        'temp':
            '${settings.temperatureUnit.fromCelsius(weather.temperature)}°',
        'condition': conditionFromWmo(
          weather.weatherCode,
          windKmh: weather.windSpeed,
        ).localized(context.l10n),
        'updated': '${two(time.hour)}:${two(time.minute)}',
        'rtl': '${settings.language.isRtl}',
      };

      if (!mapEquals(values, _sent)) {
        _sent = values;
        WidgetBridge.send(values);
      }
    }
    return widget.child;
  }
}
