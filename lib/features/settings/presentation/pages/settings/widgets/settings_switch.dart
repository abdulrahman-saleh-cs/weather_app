import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/core/platform/platform.dart';
import 'settings_style.dart';

/// White knob; blue track when ON, grey track when OFF. The iOS switch on
/// iPhones, the Material switch on Android.
class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    if (useIosStyle(context)) {
      return CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        thumbColor: Colors.white,
        activeTrackColor: SettingsStyle.switchOn,
        inactiveTrackColor: SettingsStyle.switchOff,
      );
    }
    return Switch(
      value: value,
      onChanged: onChanged,
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? SettingsStyle.switchOn
            : SettingsStyle.switchOff,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}
