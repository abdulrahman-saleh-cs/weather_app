import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/core.dart';
import '../../manager/manager.dart';
import 'widgets/widgets.dart';

class AlertsView extends StatelessWidget {
  const AlertsView({super.key});

  /// Opens the screen using the [AlertsCubit] of the calling screen.
  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<AlertsCubit>(),
          child: const AlertsView(),
        ),
      ),
    );
  }

  static const double _maxContentWidth = 560;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedWeatherBackground(
            theme: themeFor(WeatherCondition.clear, DayPhase.night),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    spacing: AppDimensions.p16,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.p20,
                        ),
                        child: _TopBar(
                          onBack: () => Navigator.of(context).pop(),
                        ),
                      ),
                      Expanded(
                        child: BlocBuilder<AlertsCubit, AlertsState>(
                          builder: (context, state) => switch (state.status) {
                            AlertsStatus.loading => const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                            AlertsStatus.failed => _Failed(
                              message: state.errMessage,
                            ),
                            AlertsStatus.ready => _Ready(state: state),
                          },
                        ),
                      ),
                      const _Footnote(),
                    ],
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

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      GestureDetector(
        onTap: onBack,
        child: const GlassCard(
          radius: 99,
          padding: EdgeInsets.all(10),
          child: Icon(Icons.arrow_back_rounded, color: Colors.white, size: 22),
        ),
      ),
      const SizedBox(width: 14),
      const Text('Alerts', style: AppTextStyles.titleLarge),
    ],
  );
}

class _Ready extends StatelessWidget {
  const _Ready({required this.state});
  final AlertsState state;

  @override
  Widget build(BuildContext context) {
    final alerts = state.live;
    final now = state.cityNow;
    final city = state.cityName;

    if (alerts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const Text(
                'All clear',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                'No alerts for $city in the next two days.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.white.withValues(alpha: .75),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      spacing: AppDimensions.p16,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p20),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              alerts.length == 1
                  ? 'One thing to plan around in $city over the next two days.'
                  : '${alerts.length} things to plan around in $city over the next two days.',
              style: TextStyle(
                fontSize: 16,
                height: 1.45,
                color: Colors.white.withValues(alpha: .82),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.p20),
            itemCount: alerts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, i) => AlertCard(alert: alerts[i], now: now),
          ),
        ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 56, color: Colors.white70),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium,
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: Accent.coral),
            onPressed: context.read<AlertsCubit>().retry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    ),
  );
}

class _Footnote extends StatelessWidget {
  const _Footnote();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 16,
          color: Colors.white.withValues(alpha: .66),
        ),
        Flexible(
          child: Text(
            'Based on the forecast, not official warnings.',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: .66),
            ),
          ),
        ),
      ],
    ),
  );
}
