import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/notifications/notifications.dart';
import 'package:weather_app/features/notifications/presentation/pages/notifications/widgets/notification_detail_sheet.dart';
import 'package:weather_app/features/push/push.dart';

/// Opens the Notifications screen and, over it, the alert that was tapped.
Future<void> openTappedAlert(BuildContext context) async {
  final tapped = PushTap.take();
  final cubit = context.read<NotificationsCubit>();
  await cubit.load();
  if (!context.mounted) return;
  NotificationsView.open(context); // not awaited: it ends when the list closes
  if (tapped == null) return;

  // Newest first, so this is the latest alert of that kind for that city.
  for (final item in cubit.state.items) {
    if (item.alert.type.name != tapped['type'] ||
        item.cityName != tapped['city']) {
      continue;
    }
    cubit.markRead(item.id);
    showNotificationDetails(context, item);
    return;
  }
}
