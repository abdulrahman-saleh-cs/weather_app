import 'package:weather_app/features/cities/presentation/manager/manager.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:weather_app/core/platform/platform.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';
import '../../../mappers/notification_texts.dart';
import 'notification_style.dart';

/// Opens the full alert card (details, hourly strip and advice) for one
/// notification. iPhones get the iOS popup sheet (slides up over a dimmed
/// screen); Android keeps the Material bottom sheet.
Future<void> showNotificationDetails(
  BuildContext context,
  NotificationEntity item,
) {
  if (useIosStyle(context)) {
    return showCupertinoModalPopup<void>(
      context: context,
      // The popup has no Material around it, which the texts need.
      builder: (_) => Material(
        type: MaterialType.transparency,
        child: _DetailSheet(item: item),
      ),
    );
  }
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
    final l = context.l10n;
    final justNow =
        DateTime.now().toUtc().difference(item.foundAt).inMinutes < 1;
    final found = justNow
        ? l.foundJustNow
        : l.foundAgo(timeAgo(l, item.foundAt));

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
                '${context.placeName(item.cityName)} · $found',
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
                whenOverride: item.isOver ? item.whenText(l) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
