import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/settings/domain/domain.dart';
import 'package:weather_app/features/settings/presentation/mappers/unit_texts.dart';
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
    final l = context.l10n;
    return SettingsSection(
      title: l.settingsUnitsDisplay,
      children: [
        SettingsRow(
          title: l.settingsTemperature,
          trailing: SettingsSegmented<TemperatureUnit>(
            options: [for (final u in TemperatureUnit.values) (u, u.label)],
            selected: settings.temperatureUnit,
            onChanged: cubit.setTemperatureUnit,
          ),
        ),
        SettingsRow(
          title: l.settingsWindSpeed,
          trailing: SettingsSegmented<WindSpeedUnit>(
            options: [for (final u in WindSpeedUnit.values) (u, u.localized(l))],
            selected: settings.windSpeedUnit,
            onChanged: cubit.setWindSpeedUnit,
          ),
        ),
        Column(
          children: [
            SettingsRow(
              title: l.settingsLanguage,
              trailing: SettingsSegmented<AppLanguage>(
                options: [for (final lang in AppLanguage.values) (lang, lang.label)],
                selected: settings.language,
                onChanged: cubit.setLanguage,
              ),
            ),
            SettingsNote(l.settingsLanguageNote),
          ],
        ),
      ],
    );
  }
}
