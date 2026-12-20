import 'package:flutter/material.dart';
import 'package:weather_app/core/core.dart';
import 'weather_layout_metrics.dart';

/// Desktop navigation panel: logo, navigation entries and the current city.
/// Entries are visual only until the app has other destinations.
class WeatherSidebar extends StatelessWidget {
  const WeatherSidebar({
    super.key,
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.isNight,
    this.onAlertsTap,
    this.onSettingsTap,
  });

  final String cityName;
  final int temperature;
  final WeatherCondition condition;
  final bool isNight;
  final VoidCallback? onAlertsTap;
  final VoidCallback? onSettingsTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = <(IconData, String, VoidCallback?)>[
      (Icons.home_rounded, l.today, null),
      (Icons.calendar_month_rounded, l.forecast, null),
      (Icons.map_rounded, l.map, null),
      (Icons.notifications_rounded, l.alerts, onAlertsTap),
      (Icons.settings_rounded, l.settings, onSettingsTap),
    ];
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 18, 0, 18),
      child: SizedBox(
        width: context.layoutMetrics.sidebarWidth,
        child: GlassCard(
          padding: const EdgeInsets.all(14),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Logo(),
                for (var i = 0; i < items.length; i++)
                  _NavItem(
                    icon: items[i].$1,
                    label: items[i].$2,
                    selected: i == 0,
                    onTap: items[i].$3,
                  ),
                _SectionLabel(l.currentCity),
                _CityTile(
                  name: cityName,
                  temperature: temperature,
                  condition: condition,
                  isNight: isNight,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 4, 8, 14),
    child: Row(
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(11)),
            gradient: LinearGradient(colors: [Color(0xFFFFB86B), Accent.coral]),
          ),
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(Icons.wb_sunny_rounded, color: Colors.white, size: 19),
          ),
        ),
        const SizedBox(width: 10),
        Text(context.l10n.weather, style: AppTextStyles.titleLarge),
      ],
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: selected ? Colors.white.withValues(alpha: .22) : null,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: Colors.white.withValues(alpha: selected ? 1 : .85),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: Colors.white.withValues(alpha: selected ? 1 : .85),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 16, 8, 6),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        letterSpacing: .8,
        color: Colors.white.withValues(alpha: .65),
      ).arabicSafe(context),
    ),
  );
}

class _CityTile extends StatelessWidget {
  const _CityTile({
    required this.name,
    required this.temperature,
    required this.condition,
    required this.isNight,
  });

  final String name;
  final int temperature;
  final WeatherCondition condition;
  final bool isNight;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .18),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        WeatherIcon(
          condition: condition,
          isNight: isNight,
          size: 30,
          animate: false,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            name,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, color: Colors.white),
          ),
        ),
        Text(
          '$temperature°',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}
