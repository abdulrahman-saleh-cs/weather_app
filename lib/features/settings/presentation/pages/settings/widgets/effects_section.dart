import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/l10n/l10n.dart';

import '../../../manager/manager.dart';
import 'settings_row.dart';
import 'settings_section.dart';
import 'settings_switch.dart';

/// Turns the weather on the glass cards on or off. The sky animation behind
/// the screens is not affected.
class EffectsSection extends StatelessWidget {
  const EffectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final on = context.select(
      (SettingsCubit c) => c.state.settings.cardEffectsEnabled,
    );
    final sounds = context.select(
      (SettingsCubit c) => c.state.settings.soundsEnabled,
    );
    final background = context.select(
      (SettingsCubit c) => c.state.settings.soundsInBackground,
    );
    final l = context.l10n;
    return SettingsSection(
      title: l.settingsEffects,
      children: [
        SettingsRow(
          title: l.settingsCardEffects,
          subtitle: l.settingsCardEffectsNote,
          trailing: SettingsSwitch(
            value: on,
            onChanged: context.read<SettingsCubit>().setCardEffects,
          ),
        ),
        SettingsRow(
          title: l.settingsSounds,
          subtitle: l.settingsSoundsNote,
          trailing: SettingsSwitch(
            value: sounds,
            onChanged: context.read<SettingsCubit>().setSounds,
          ),
        ),
        // Only means something while the sounds are on.
        if (sounds)
          SettingsRow(
            title: l.settingsBackgroundSounds,
            subtitle: l.settingsBackgroundSoundsNote,
            trailing: SettingsSwitch(
              value: background,
              onChanged: context.read<SettingsCubit>().setSoundsInBackground,
            ),
          ),
      ],
    );
  }
}
