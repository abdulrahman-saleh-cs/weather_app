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
    return SettingsSection(
      title: 'Notifications',
      children: [
        SettingsRow(
          title: 'Weather alerts',
          subtitle: 'Rain, wind, heat and other warnings from the forecast.',
          trailing: SettingsSwitch(
            value: alertsOn,
            onChanged: context.read<SettingsCubit>().setWeatherAlerts,
          ),
        ),
        SettingsRow(
          title: 'Open notifications',
          trailing: const Icon(
            Icons.chevron_right_rounded,
            size: 22,
            color: Colors.white,
          ),
          onTap: onOpenNotifications,
        ),
      ],
    );
  }
}
