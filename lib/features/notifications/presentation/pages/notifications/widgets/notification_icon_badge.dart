import 'package:flutter/material.dart';
import 'notification_style.dart';

/// The rounded square with the alert's icon. Read notifications are a little
/// faded and less saturated.
class NotificationIconBadge extends StatelessWidget {
  const NotificationIconBadge({
    super.key,
    required this.icon,
    required this.colors,
    this.dimmed = false,
  });

  final IconData icon;
  final List<Color> colors;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final shown = dimmed
        ? [
            for (final c in colors)
              Color.lerp(c, NotificationStyle.badgeGrey, .28)!,
          ]
        : colors;
    return Opacity(
      opacity: dimmed ? .75 : 1,
      child: Container(
        width: NotificationStyle.badgeSize,
        height: NotificationStyle.badgeSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(NotificationStyle.badgeRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: shown,
          ),
        ),
        child: Icon(icon, size: 24, color: NotificationStyle.badgeIcon),
      ),
    );
  }
}
