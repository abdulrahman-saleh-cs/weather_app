import 'package:weather_app/core/weather_ui/hover_effect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/features/tour/presentation/manager/tour_cubit.dart';

import 'settings_row.dart';
import 'settings_section.dart';

/// Shows the walkthrough of the home screen again.
class TourSection extends StatelessWidget {
  const TourSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SettingsSection(
      title: l.tourSection,
      children: [
        Semantics(
          button: true,
          child: HoverEffect(
            scale: 1.02,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                context.read<TourCubit>().replay();
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: SettingsRow(
                title: l.tourReplayTitle,
                subtitle: l.tourReplayBody,
                trailing: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
