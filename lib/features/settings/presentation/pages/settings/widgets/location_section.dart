import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/platform/platform.dart';
import '../../../manager/manager.dart';
import 'settings_row.dart';
import 'settings_section.dart';
import 'settings_style.dart';
import 'settings_switch.dart';

/// "Use current location", "Last updated" and the button that clears the
/// cached weather. The section only reports taps; the screen checks the
/// permission, shows messages and asks to confirm.
class LocationSection extends StatelessWidget {
  const LocationSection({
    super.key,
    required this.onLocationChanged,
    required this.onClearTap,
  });

  /// The switch was turned on (`true`) or off (`false`). The switch itself
  /// only changes when the settings change, so a refused permission leaves it
  /// off.
  final ValueChanged<bool> onLocationChanged;
  final VoidCallback onClearTap;

  @override
  Widget build(BuildContext context) {
    final useLocation = context.select(
      (SettingsCubit c) => c.state.settings.useCurrentLocation,
    );
    final locating = context.select((SettingsCubit c) => c.state.locating);
    final lastUpdated = context.select((SettingsCubit c) => c.state.lastUpdated);
    final l = context.l10n;
    return SettingsSection(
      title: l.settingsLocationCache,
      children: [
        SettingsRow(
          title: l.settingsUseLocation,
          subtitle: l.settingsUseLocationNote,
          // While the position is being read the switch is replaced by a small
          // spinner of the same size, so nothing moves.
          trailing: locating
              ? const _Locating()
              : SettingsSwitch(value: useLocation, onChanged: onLocationChanged),
        ),
        SettingsRow(
          title: l.settingsLastUpdated,
          trailing: Text(
            _format(context, lastUpdated),
            style: SettingsStyle.value,
          ),
        ),
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: _ClearButton(onTap: onClearTap),
            ),
            SettingsNote(l.settingsClearCacheNote),
          ],
        ),
      ],
    );
  }

  /// "Today, 10:42 AM", "Yesterday, 9:05 PM" or "Dec 3, 4:30 PM".
  static String _format(BuildContext context, DateTime? time) {
    if (time == null) return '—';
    final local = time.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final l = context.l10n;
    final clock = formatDate(context, 'h:mm a', local);
    return switch (today.difference(day).inDays) {
      0 => l.settingsTodayAt(clock),
      1 => l.settingsYesterdayAt(clock),
      _ => '${formatDate(context, 'MMM d', local)}, $clock',
    };
  }
}

class _Locating extends StatelessWidget {
  const _Locating();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 52,
    height: 32,
    child: Center(
      child: AdaptiveSpinner(
        size: 20,
        strokeWidth: 2.2,
        color: SettingsStyle.valueText,
      ),
    ),
  );
}

class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SettingsStyle.dangerFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: SettingsStyle.dangerEdge),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          height: 46,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              const Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: SettingsStyle.dangerText,
              ),
              Text(
                context.l10n.settingsClearCache,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: SettingsStyle.dangerText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
