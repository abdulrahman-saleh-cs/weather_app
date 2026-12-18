import 'package:flutter/material.dart';
import 'package:weather_app/core/sky/sky.dart';

/// The sky of the selected city with a stronger dark veil on top, so the
/// section headers and the title stay readable even on a bright sky. The cards
/// are nearly solid and do not depend on it. The [child] is drawn above both.
class NotificationsBackdrop extends StatelessWidget {
  const NotificationsBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const SkyBackground(scrim: SkyScrim.strong),
        child,
      ],
    );
  }
}
