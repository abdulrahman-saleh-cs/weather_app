import 'package:flutter/material.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';
import '../../../mappers/notification_texts.dart';
import 'notification_style.dart';

/// Opens the full alert card (details, hourly strip and advice) for one
/// notification.
Future<void> showNotificationDetails(
  BuildContext context,
  NotificationEntity item,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _DetailSheet(item: item),
  );
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({required this.item});
  final NotificationEntity item;

  @override
  Widget build(BuildContext context) {
    final ago = timeAgo(item.foundAt);
    final found = ago == 'Just now' ? 'Found just now' : 'Found $ago ago';

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: NotificationStyle.sheetFill,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: NotificationStyle.readBorder),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0x4DFFFFFF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '${item.cityName} · $found',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: NotificationStyle.metaText,
                ),
              ),
              const SizedBox(height: 10),
              AlertCard(
                alert: item.alert,
                now: item.cityNow,
                // An alert that is over must not say "Until 7 PM".
                whenOverride: item.isOver ? item.whenText : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
