import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../manager/manager.dart';
import 'settings_row.dart';
import 'settings_section.dart';
import 'settings_style.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const _appName = 'Weather App';
  static const _weatherData = 'Open-Meteo.com';

  @override
  Widget build(BuildContext context) {
    final version = context.select((SettingsCubit c) => c.state.appVersion);
    return SettingsSection(
      title: 'About',
      children: [
        const SettingsRow(
          title: 'App',
          trailing: Text(_appName, style: SettingsStyle.value),
        ),
        SettingsRow(
          title: 'Version',
          trailing: Text(version, style: SettingsStyle.value),
        ),
        const SettingsRow(
          title: 'Weather data',
          trailing: Text(_weatherData, style: SettingsStyle.value),
        ),
      ],
    );
  }
}
