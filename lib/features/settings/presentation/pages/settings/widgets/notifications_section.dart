import 'package:weather_app/features/push/push.dart';
import 'package:weather_app/core/platform/platform.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../manager/manager.dart';
import 'settings_row.dart';
import 'settings_section.dart';
import 'settings_switch.dart';

/// "Weather alerts" and the way to the notifications list.
class NotificationsSection extends StatelessWidget {
  const NotificationsSection({super.key, required this.onOpenNotifications});

  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    final alertsOn = context.select(
      (SettingsCubit c) => c.state.settings.weatherAlertsEnabled,
    );
    final pushPermission = context.select((PushCubit c) => c.state.permission);
    final l = context.l10n;
    return SettingsSection(
      title: l.notifications,
      children: [
        SettingsRow(
          title: l.settingsWeatherAlerts,
          subtitle: l.settingsWeatherAlertsNote,
          trailing: SettingsSwitch(
            value: alertsOn,
            onChanged: context.read<SettingsCubit>().setWeatherAlerts,
          ),
        ),
        // The phone blocks notifications: alerts only show inside the app.
        if (alertsOn && pushPermission == PushPermission.denied) ...[
          SettingsNote(l.pushBlockedNote),
          SettingsRow(
            title: l.openSettings,
            trailing: const AdaptiveForwardIcon(size: 22, color: Colors.white),
            onTap: context.read<PushCubit>().openSettings,
          ),
        ],
        SettingsRow(
          title: l.settingsOpenNotifications,
          trailing: const AdaptiveForwardIcon(size: 22, color: Colors.white),
          onTap: onOpenNotifications,
        ),
      ],
    );
  }
}
