import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/settings/domain/domain.dart';
import '../../../manager/manager.dart';
import 'settings_row.dart';
import 'settings_section.dart';
import 'settings_segmented.dart';

/// Temperature, wind speed and language.
class UnitsSection extends StatelessWidget {
  const UnitsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.select((SettingsCubit c) => c.state.settings);
    final cubit = context.read<SettingsCubit>();
    return SettingsSection(
      title: 'Units & display',
      children: [
        SettingsRow(
          title: 'Temperature',
          trailing: SettingsSegmented<TemperatureUnit>(
            options: [for (final u in TemperatureUnit.values) (u, u.label)],
            selected: settings.temperatureUnit,
            onChanged: cubit.setTemperatureUnit,
          ),
        ),
        SettingsRow(
          title: 'Wind speed',
          trailing: SettingsSegmented<WindSpeedUnit>(
            options: [for (final u in WindSpeedUnit.values) (u, u.label)],
            selected: settings.windSpeedUnit,
            onChanged: cubit.setWindSpeedUnit,
          ),
        ),
        Column(
          children: [
            SettingsRow(
              title: 'Language',
              trailing: SettingsSegmented<AppLanguage>(
                options: [for (final l in AppLanguage.values) (l, l.label)],
                selected: settings.language,
                onChanged: cubit.setLanguage,
              ),
            ),
            const SettingsNote('Arabic switches the whole app to right-to-left.'),
          ],
        ),
      ],
    );
  }
}
