import 'package:flutter/material.dart';
import 'notification_style.dart';

/// The small blue dot on unread notifications, with a soft halo.
class NotificationUnreadDot extends StatelessWidget {
  const NotificationUnreadDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: NotificationStyle.dot,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: NotificationStyle.dotHalo, spreadRadius: 4),
        ],
      ),
    );
  }
}
