import 'package:flutter/material.dart';
import 'notification_style.dart';

/// "Based on the forecast, not official warnings." pinned to the bottom over a
/// fade, so it never covers a card. Taps go through it to the list.
class NotificationsDisclaimer extends StatelessWidget {
  const NotificationsDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 26, 20, 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              NotificationStyle.footerFade.withValues(alpha: 0),
              NotificationStyle.footerFade.withValues(alpha: .96),
            ],
            stops: const [0, .45],
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 14,
              color: NotificationStyle.disclaimerText,
            ),
            Flexible(
              child: Text(
                'Based on the forecast, not official warnings.',
                style: NotificationStyle.disclaimer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
