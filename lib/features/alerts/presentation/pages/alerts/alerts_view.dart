import 'package:weather_app/core/weather_ui/hover_effect.dart';
import 'package:weather_app/features/cities/presentation/manager/manager.dart';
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
                              child: OrbitingSunLoader(),
                            ),
                            AlertsStatus.failed => _Failed(
                              message: localizedError(
                                context.l10n,
                                state.errMessage,
                              ),
                            ),
                            AlertsStatus.ready => _Ready(state: state),
                          },
                        ),
                      ),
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
      HoverEffect(
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        child: GestureDetector(
          onTap: onBack,
          child: GlassCard(
            radius: 99,
            // This screen has its own calm sky.
            weatherEffects: false,
            padding: const EdgeInsets.all(10),
            child: const AdaptiveBackIcon(color: Colors.white, size: 22),
          ),
        ),
      ),
      const SizedBox(width: 14),
      Text(context.l10n.alerts, style: AppTextStyles.titleLarge),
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
    final city = context.placeName(state.cityName);
    final l = context.l10n;

    if (alerts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                l.alertsAllClear,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                l.alertsNoneFor(city),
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
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l.alertsPlanAround(alerts.length, city),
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
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.p20,
              0,
              AppDimensions.p20,
              AppDimensions.p20,
            ),
            // The footnote is the last item, so the last card always scrolls
            // fully into view.
            itemCount: alerts.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, i) => i == alerts.length
                ? const _Footnote()
                : AlertCard(alert: alerts[i], now: now),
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
            label: Text(context.l10n.retry),
          ),
        ],
      ),
    ),
  );
}

class _Footnote extends StatelessWidget {
  const _Footnote();

  static final Color _color = Colors.white.withValues(alpha: .78);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2, bottom: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        Icon(Icons.info_outline_rounded, size: 16, color: _color),
        Flexible(
          child: Text(
            context.l10n.basedOnForecast,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 18 / 13, color: _color),
          ),
        ),
      ],
    ),
  );
}
