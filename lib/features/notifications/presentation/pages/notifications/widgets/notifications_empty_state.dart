import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/alerts/alerts.dart';

/// Nothing to show: "All clear" when the forecast was checked, otherwise a
/// neutral first-time message.
class NotificationsEmptyState extends StatelessWidget {
  const NotificationsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.watch<AlertsCubit>().state;
    final allClear = alerts.status == AlertsStatus.ready;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 60),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              size: 56,
              color: Color(0xB3FFFFFF),
            ),
            Text(
              allClear ? 'All clear' : 'No notifications yet',
              style: const TextStyle(
                fontSize: 22,
                height: 28 / 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              allClear
                  ? 'Nothing to plan around in ${alerts.cityName} for the next two days.'
                  : 'When the forecast shows rain, wind, heat or anything else worth planning around, it will appear here.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 22 / 15,
                color: Color(0xBFFFFFFF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
