import 'package:weather_app/features/cities/presentation/manager/manager.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/settings/presentation/manager/manager.dart';
import 'package:weather_app/features/alerts/presentation/mappers/alert_texts.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';
import '../../../mappers/notification_texts.dart';
import 'notification_icon_badge.dart';
import 'notification_meta_line.dart';
import 'notification_status_pill.dart';
import 'notification_style.dart';
import 'notification_unread_dot.dart';

/// One notification card. Unread: lighter surface, bright edge, bold title and
/// a dot. Read: darker, calmer and without the dot.
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.item, required this.onTap});

  final NotificationEntity item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (tempUnit, windUnit) = context.select(
      (SettingsCubit c) => (
        c.state.settings.temperatureUnit,
        c.state.settings.windSpeedUnit,
      ),
    );
    final text = alertTextFor(
      l,
      item.alert,
      tempUnit: tempUnit,
      windUnit: windUnit,
    );
    final unread = !item.read;

    return Padding(
      padding: const EdgeInsets.only(bottom: NotificationStyle.cardGap),
      child: Material(
        color: unread
            ? NotificationStyle.unreadFill
            : NotificationStyle.readFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NotificationStyle.cardRadius),
          side: BorderSide(
            color: unread
                ? NotificationStyle.unreadBorder
                : NotificationStyle.readBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: unread
              ? const BoxDecoration(gradient: NotificationStyle.unreadSheen)
              : null,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  NotificationIconBadge(
                    icon: alertIcon(item.alert.type),
                    colors: alertTileColors(item.alert),
                    dimmed: !unread,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: NotificationStyle.title(unread),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          text.detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: NotificationStyle.description(unread),
                        ),
                        const SizedBox(height: 6),
                        NotificationMetaLine(
                          cityName: context.placeName(item.cityName),
                          whenText: item.whenText(l),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          spacing: 8,
                          children: [
                            Text(
                              timeAgo(l, item.foundAt),
                              style: NotificationStyle.ago(unread),
                            ),
                            NotificationStatusPill(
                              status: item.status,
                              severity: item.alert.severity,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (unread)
                    const Padding(
                      padding: EdgeInsets.only(top: 3, left: 2, right: 2),
                      child: NotificationUnreadDot(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
