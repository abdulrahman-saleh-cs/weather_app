import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/core/platform/platform.dart';
import 'settings_style.dart';

/// Back button and the title.
class SettingsTopBar extends StatelessWidget {
  const SettingsTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: context.l10n.back,
          onPressed: () => Navigator.of(context).pop(),
          icon: const AdaptiveBackIcon(
            material: Icons.chevron_left_rounded,
            materialRtl: Icons.chevron_right_rounded,
            size: 26,
          ),
          color: Colors.white,
          style: IconButton.styleFrom(
            fixedSize: const Size(44, 44),
            backgroundColor: const Color(0x1AFFFFFF),
            side: const BorderSide(color: Color(0x29FFFFFF)),
            shape: const CircleBorder(),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(context.l10n.settings, style: SettingsStyle.screenTitle),
        ),
      ],
    );
  }
}
