import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'notification_style.dart';

/// "Based on the forecast, not official warnings." The last item of the list,
/// centered under the cards. It scrolls with them, so it never covers a card.
class NotificationsDisclaimer extends StatelessWidget {
  const NotificationsDisclaimer({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 14, 0, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 8,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: NotificationStyle.disclaimerText,
          ),
          Flexible(
            child: Text(
              context.l10n.basedOnForecast,
              textAlign: TextAlign.center,
              style: NotificationStyle.disclaimer,
            ),
          ),
        ],
      ),
    );
  }
}
