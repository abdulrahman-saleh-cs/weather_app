import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/theme/theme.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import 'notification_style.dart';

/// Shown only when the forecast could not be checked (for example no
/// internet), so an empty list is not mistaken for "all clear".
class NotificationsForecastBanner extends StatelessWidget {
  const NotificationsForecastBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlertsCubit, AlertsState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        if (state.status != AlertsStatus.failed) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p20),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: NotificationStyle.unreadFill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: NotificationStyle.unreadBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
              child: Row(
                spacing: 10,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    size: 22,
                    color: Color(0xB3FFFFFF),
                  ),
                  Expanded(
                    child: Text(
                      context.l10n.forecastCheckFailed(
                        localizedError(
                          context.l10n,
                          state.errorType,
                          state.errMessage,
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        height: 18 / 13,
                        color: Color(0xD9FFFFFF),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: context.read<AlertsCubit>().retry,
                    child: Text(
                      context.l10n.retry,
                      style: NotificationStyle.markAll,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
