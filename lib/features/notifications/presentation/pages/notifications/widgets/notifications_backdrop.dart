import 'package:flutter/material.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';
import 'notification_style.dart';

/// The animated night sky with a dark scrim on top, so the stars no longer
/// cut into the text. The [child] is drawn above both.
class NotificationsBackdrop extends StatelessWidget {
  const NotificationsBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedWeatherBackground(
          theme: themeFor(WeatherCondition.clear, DayPhase.night),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                NotificationStyle.scrimTop,
                NotificationStyle.scrimBottom,
              ],
            ),
          ),
        ),
        child,
      ],
    );
  }
}
