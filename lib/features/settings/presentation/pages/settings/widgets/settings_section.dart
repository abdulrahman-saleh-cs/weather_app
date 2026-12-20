import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'settings_style.dart';

/// A small uppercase header with one card below it. Rows are separated by a
/// thin line.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Semantics(
            header: true,
            child: Text(
              title.toUpperCase(),
              style: SettingsStyle.section.arabicSafe(context),
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: SettingsStyle.cardFill,
            borderRadius: BorderRadius.circular(SettingsStyle.cardRadius),
            border: Border.all(color: SettingsStyle.cardBorder),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(SettingsStyle.cardRadius),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: SettingsStyle.divider,
                    ),
                  children[i],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
