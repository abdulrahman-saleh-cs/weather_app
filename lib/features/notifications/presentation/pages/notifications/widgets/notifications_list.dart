import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/theme/theme.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';
import '../../../manager/manager.dart';
import '../../../mappers/notification_texts.dart';
import 'notification_detail_sheet.dart';
import 'notification_section_header.dart';
import 'notification_tile.dart';
import 'notifications_empty_state.dart';
import 'notifications_disclaimer.dart';

/// The list: a "NEW" section (not seen before this visit), an "EARLIER"
/// section, or the empty state.
class NotificationsList extends StatelessWidget {
  const NotificationsList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        if (state.items.isEmpty) return const NotificationsEmptyState();

        final freshIds = context.read<NotificationsCubit>().freshIds;
        final fresh = [
          for (final n in state.items)
            if (freshIds.contains(n.id)) n,
        ];
        final older = [
          for (final n in state.items)
            if (!freshIds.contains(n.id)) n,
        ];

        return ListView(
          // The disclaimer is the last item, so the last card always scrolls
          // fully into view.
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.p20,
            0,
            AppDimensions.p20,
            AppDimensions.p20,
          ),
          children: [
            if (fresh.isNotEmpty) ...[
              NotificationSectionHeader(
                label: context.l10n.notificationsNew,
                topGap: 0,
              ),
              for (final n in fresh)
                NotificationTile(item: n, onTap: () => _open(context, n)),
            ],
            if (older.isNotEmpty) ...[
              NotificationSectionHeader(
                label: context.l10n.notificationsEarlier,
                topGap: fresh.isEmpty ? 0 : 8,
              ),
              for (final n in older)
                NotificationTile(item: n, onTap: () => _open(context, n)),
            ],
            const NotificationsDisclaimer(),
          ],
        );
      },
    );
  }

  /// Tapping a row marks it read and shows the full alert.
  void _open(BuildContext context, NotificationEntity n) {
    context.read<NotificationsCubit>().markRead(n.id);
    showNotificationDetails(context, n);
  }
}
