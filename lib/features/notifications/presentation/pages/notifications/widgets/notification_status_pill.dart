import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import '../../../mappers/notification_texts.dart';
import 'notification_style.dart';

/// "Upcoming", "Active now", "Ended" ... as a small tinted pill.
class NotificationStatusPill extends StatelessWidget {
  const NotificationStatusPill({
    super.key,
    required this.status,
    required this.severity,
  });

  final NotificationStatus status;
  final AlertSeverity severity;

  @override
  Widget build(BuildContext context) {
    final (Color fill, Color text) = switch (status) {
      NotificationStatus.upcoming => (
        NotificationStyle.skyFill,
        NotificationStyle.skyText,
      ),
      NotificationStatus.activeNow => switch (severity) {
        AlertSeverity.severe => (
          NotificationStyle.redFill,
          NotificationStyle.redText,
        ),
        AlertSeverity.caution => (
          NotificationStyle.amberFill,
          NotificationStyle.amberText,
        ),
        AlertSeverity.notice => (
          NotificationStyle.skyFill,
          NotificationStyle.skyText,
        ),
      },
      NotificationStatus.ended || NotificationStatus.noLongerExpected => (
        NotificationStyle.neutralFill,
        NotificationStyle.neutralText,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(11),
      ),
      child: SizedBox(
        height: 22,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9),
          child: Center(
            widthFactor: 1,
            child: Text(
              statusLabel(context.l10n, status),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                height: 1,
                color: text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
