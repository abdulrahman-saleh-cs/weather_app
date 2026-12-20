import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/responsive/responsive.dart';
import 'package:weather_app/core/theme/theme.dart';
import 'package:weather_app/core/weather_ui/weather_ui.dart';
import 'package:weather_app/features/cities/cities.dart';
import 'package:weather_app/features/notifications/notifications.dart';
import 'package:weather_app/features/settings/settings.dart';
import '../layouts/layouts.dart';
import 'skeleton_shimmer.dart';
import 'weather_data_card.dart';
import 'weather_header.dart';

/// What the home screen shows while a city loads: the same layout as the real
/// screen, drawn as soft glass shapes with a light sweep. The header is real
/// and already shows the NEW city, so a tap on the header still works.
class WeatherSkeleton extends StatelessWidget {
  const WeatherSkeleton({super.key, required this.cityName});

  /// The city being loaded. Empty only for the very first moment of a launch.
  final String cityName;

  @override
  Widget build(BuildContext context) {
    final header = WeatherPlaceholderHeader(cityName: cityName);
    final wideHeader = WeatherPlaceholderHeader(cityName: cityName, wide: true);
    Future<void> noRefresh() async {}

    // Shown only after a short delay, so a fast load never flashes it.
    return DelayedFadeIn(
      child: SkeletonShimmer(
        child: SafeArea(
          child: ResponsiveBuilder(
            mobile: (_) => WeatherMobileLayout(
              onRefresh: noRefresh,
              header: header,
              hero: const _HeroSkeleton(),
              metrics: const _MetricsSkeleton(),
              hourly: const _HourlySkeleton(),
              daily: const _DailySkeleton(),
            ),
            tablet: (_) => WeatherTabletLayout(
              onRefresh: noRefresh,
              header: wideHeader,
              hero: const _HeroSkeleton(),
              metrics: const _MetricsSkeleton(),
              hourly: const _HourlySkeleton(),
              daily: const _DailySkeleton(),
            ),
            desktop: (_) => WeatherDesktopLayout(
              onRefresh: noRefresh,
              sidebar: const _SidebarSkeleton(),
              header: wideHeader,
              hero: const _HeroSkeleton(),
              metrics: const _MetricsSkeleton(),
              hourly: const _HourlySkeleton(),
              daily: const _DailySkeleton(),
            ),
          ),
        ),
      ),
    );
  }
}

/// The real header (city pill, bell) for the loading and error views. It shows
/// the new city at once; before the city is known it shows a shape instead.
class WeatherPlaceholderHeader extends StatelessWidget {
  const WeatherPlaceholderHeader({
    super.key,
    required this.cityName,
    this.wide = false,
  });

  final String cityName;

  /// Tablet and desktop headers have a refresh button.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    if (cityName.isEmpty) {
      return const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SkeletonBox(width: 150, height: 44, radius: 22),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              SkeletonBox(width: 44, height: 44, radius: 22),
              SkeletonBox(width: 44, height: 44, radius: 22),
            ],
          ),
        ],
      );
    }
    final alertCount = context.select(
      (NotificationsCubit c) => c.state.unseenCount,
    );
    return WeatherHeader(
      cityName: cityName,
      onCityTap: () => CitiesView.open(context),
      onBellTap: () => NotificationsView.open(context),
      onSettingsTap: () => SettingsView.open(context),
      // The refresh button keeps its place, so nothing moves when data arrives.
      onRefreshTap: wide ? () {} : null,
      alertCount: alertCount,
    );
  }
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) {
    final m = context.layoutMetrics;
    return Column(
      children: [
        BreathingOrb(size: m.heroIconSize),
        const SizedBox(height: 8),
        SkeletonBox(width: m.tempFontSize * 1.7, height: m.tempFontSize * .95, radius: 26),
        const SizedBox(height: 14),
        const SkeletonBox(width: 112, height: 16),
        const SizedBox(height: 14),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 10,
          children: [
            SkeletonBox(width: 64, height: 26, radius: 13),
            SkeletonBox(width: 64, height: 26, radius: 13),
          ],
        ),
      ],
    );
  }
}

class _MetricsSkeleton extends StatelessWidget {
  const _MetricsSkeleton();

  @override
  Widget build(BuildContext context) => const Row(
    spacing: 10,
    children: [
      Expanded(child: _MetricTileSkeleton()),
      Expanded(child: _MetricTileSkeleton()),
      Expanded(child: _MetricTileSkeleton()),
    ],
  );
}

class _MetricTileSkeleton extends StatelessWidget {
  const _MetricTileSkeleton();

  @override
  Widget build(BuildContext context) => const GlassCard(
    radius: 20,
    padding: EdgeInsets.symmetric(vertical: 12, horizontal: 6),
    child: Column(
      children: [
        SkeletonBox(width: 34, height: 34, radius: 12),
        SizedBox(height: 8),
        SkeletonBox(width: 52, height: 14),
        SizedBox(height: 8),
        SkeletonBox(width: 66, height: 10),
      ],
    ),
  );
}

class _HourlySkeleton extends StatelessWidget {
  const _HourlySkeleton();

  @override
  Widget build(BuildContext context) {
    final m = context.layoutMetrics;
    final slots = (m.hourlyCount ?? 4) - 1;
    return WeatherDataCard(
      child: Column(
        spacing: AppDimensions.p10,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 70, height: 20),
              SkeletonBox(width: 62, height: 14),
            ],
          ),
          SizedBox(
            height: 150,
            child: Row(
              spacing: 14,
              children: [
                const SkeletonBox(width: 66, height: 150, radius: 33),
                for (var i = 0; i < slots; i++) const Expanded(child: _HourSlotSkeleton()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HourSlotSkeleton extends StatelessWidget {
  const _HourSlotSkeleton();

  @override
  Widget build(BuildContext context) => const Column(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      SkeletonBox(width: 28, height: 14),
      SkeletonBox(width: 34, height: 34, radius: 17),
      SkeletonBox(width: 36, height: 10),
    ],
  );
}

class _DailySkeleton extends StatelessWidget {
  const _DailySkeleton();

  @override
  Widget build(BuildContext context) {
    final m = context.layoutMetrics;
    return WeatherDataCard(
      child: Column(
        spacing: 14,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SkeletonBox(width: 120, height: 20),
              SkeletonBox(width: 22, height: 22, radius: 7),
            ],
          ),
          for (var i = 0; i < m.forecastDays; i++)
            const Row(
              spacing: 12,
              children: [
                SkeletonBox(width: 70, height: 16),
                SkeletonBox(width: 32, height: 32, radius: 16),
                Expanded(child: SkeletonBox(height: 8, radius: 4)),
                SkeletonBox(width: 40, height: 14),
              ],
            ),
        ],
      ),
    );
  }
}

class _SidebarSkeleton extends StatelessWidget {
  const _SidebarSkeleton();

  @override
  Widget build(BuildContext context) {
    final m = context.layoutMetrics;
    return SizedBox(
      width: m.sidebarWidth,
      child: const Padding(
        padding: EdgeInsets.fromLTRB(16, 20, 0, 20),
        child: GlassCard(
          radius: 24,
          padding: EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 18,
            children: [
              SkeletonBox(width: 110, height: 22),
              SkeletonBox(width: double.infinity, height: 16),
              SkeletonBox(width: double.infinity, height: 16),
              SkeletonBox(width: double.infinity, height: 16),
              SkeletonBox(width: double.infinity, height: 16),
              SkeletonBox(width: double.infinity, height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
