import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/theme/theme.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';
import '../../../manager/manager.dart';
import 'weather_skeleton.dart';

/// What the home screen shows when the weather could not be loaded. It stays on
/// the same sky, keeps the real header (so another city can be picked), and
/// offers Retry.
class WeatherErrorView extends StatelessWidget {
  const WeatherErrorView({
    super.key,
    required this.message,
    required this.cityName,
  });

  final String message;
  final String cityName;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.p20,
              10,
              AppDimensions.p20,
              0,
            ),
            child: WeatherPlaceholderHeader(cityName: cityName),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p20),
                  child: GlassCard(
                    radius: 26,
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 52,
                          color: Colors.white,
                        ),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodyMedium,
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Accent.coral,
                          ),
                          onPressed: context.read<WeatherCubit>().retry,
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(context.l10n.retry),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
