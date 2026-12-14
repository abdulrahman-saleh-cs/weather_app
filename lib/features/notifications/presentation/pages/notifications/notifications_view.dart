import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/theme/theme.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import '../../manager/manager.dart';
import 'widgets/widgets.dart';

/// The notifications list (Facebook style): unread rows are highlighted, the
/// list is split into "New" and "Earlier", and history stays after an alert
/// is over. This file only puts the pieces together; each piece lives in
/// `widgets/`.
class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  static const double _maxContentWidth = 560;

  /// Opens the screen using the cubits of the calling screen. The bell number
  /// goes away as soon as the list opens.
  static Future<void> open(BuildContext context) {
    final notifications = context.read<NotificationsCubit>();
    final alerts = context.read<AlertsCubit>();
    notifications.markAllSeen();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: notifications),
            BlocProvider.value(value: alerts),
          ],
          child: const NotificationsView(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Something new arrived while the list is open: it is being seen right now.
    return BlocListener<NotificationsCubit, NotificationsState>(
      listenWhen: (_, current) => current.unseenCount > 0,
      listener: (context, _) =>
          context.read<NotificationsCubit>().markAllSeen(),
      child: Scaffold(
        body: NotificationsBackdrop(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: _maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.only(top: 10),
                  child: Column(
                    spacing: AppDimensions.p16,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppDimensions.p20,
                        ),
                        child: NotificationsTopBar(),
                      ),
                      NotificationsForecastBanner(),
                      Expanded(child: _ListWithFooter()),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The list with the disclaimer pinned over its bottom edge.
class _ListWithFooter extends StatelessWidget {
  const _ListWithFooter();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [
        Positioned.fill(child: NotificationsList()),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: NotificationsDisclaimer(),
        ),
      ],
    );
  }
}
