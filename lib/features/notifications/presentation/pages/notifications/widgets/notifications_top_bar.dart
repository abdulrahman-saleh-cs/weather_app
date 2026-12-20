import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/platform/platform.dart';
import '../../../manager/manager.dart';
import 'notification_style.dart';

/// Back button, title and "Mark all as read" (only while something is unread).
class NotificationsTopBar extends StatelessWidget {
  const NotificationsTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: context.l10n.back,
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(adaptiveBackIcon(context), size: 22),
          color: Colors.white,
          style: IconButton.styleFrom(
            fixedSize: const Size(44, 44),
            backgroundColor: const Color(0x1AFFFFFF),
            side: const BorderSide(color: Color(0x29FFFFFF)),
            shape: const CircleBorder(),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            context.l10n.notifications,
            style: NotificationStyle.screenTitle,
          ),
        ),
        BlocBuilder<NotificationsCubit, NotificationsState>(
          buildWhen: (previous, current) =>
              (previous.unreadCount > 0) != (current.unreadCount > 0),
          builder: (context, state) {
            if (state.unreadCount == 0) return const SizedBox.shrink();
            return TextButton(
              onPressed: context.read<NotificationsCubit>().markAllRead,
              child: Text(
                context.l10n.markAllRead,
                style: NotificationStyle.markAll,
              ),
            );
          },
        ),
      ],
    );
  }
}
