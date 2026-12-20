import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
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
    return SettingsSection(
      title: 'Location & cache',
      children: [
        SettingsRow(
          title: 'Use current location',
          subtitle: 'Shows the weather where you are. Asks for permission once.',
          // While the position is being read the switch is replaced by a small
          // spinner of the same size, so nothing moves.
          trailing: locating
              ? const _Locating()
              : SettingsSwitch(value: useLocation, onChanged: onLocationChanged),
        ),
        SettingsRow(
          title: 'Last updated',
          trailing: Text(_format(lastUpdated), style: SettingsStyle.value),
        ),
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: _ClearButton(onTap: onClearTap),
            ),
            const SettingsNote(
              'Removes the weather saved on this phone. Your cities stay. '
              'You will be asked to confirm.',
            ),
          ],
        ),
      ],
    );
  }

  /// "Today, 10:42 AM", "Yesterday, 9:05 PM" or "Dec 3, 4:30 PM".
  static String _format(DateTime? time) {
    if (time == null) return '—';
    final local = time.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(local.year, local.month, local.day);
    final clock = DateFormat('h:mm a').format(local);
    return switch (today.difference(day).inDays) {
      0 => 'Today, $clock',
      1 => 'Yesterday, $clock',
      _ => '${DateFormat('MMM d').format(local)}, $clock',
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
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: SettingsStyle.valueText,
        ),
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
        child: const SizedBox(
          height: 46,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              Icon(
                Icons.delete_outline_rounded,
                size: 18,
                color: SettingsStyle.dangerText,
              ),
              Text(
                'Clear cached data',
                style: TextStyle(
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
