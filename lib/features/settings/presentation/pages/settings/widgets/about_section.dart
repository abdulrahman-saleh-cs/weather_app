import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../manager/manager.dart';
import 'settings_row.dart';
import 'settings_section.dart';
import 'settings_style.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const _weatherData = 'Open-Meteo.com';

  @override
  Widget build(BuildContext context) {
    final version = context.select((SettingsCubit c) => c.state.appVersion);
    final l = context.l10n;
    return SettingsSection(
      title: l.settingsAbout,
      children: [
        SettingsRow(
          title: l.settingsApp,
          trailing: Text(l.appName, style: SettingsStyle.value),
        ),
        SettingsRow(
          title: l.settingsVersion,
          trailing: Text(version, style: SettingsStyle.value),
        ),
        SettingsRow(
          title: l.settingsWeatherData,
          trailing: Text(_weatherData, style: SettingsStyle.value),
        ),
      ],
    );
  }
}
