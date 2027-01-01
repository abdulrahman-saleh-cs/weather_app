import 'package:weather_app/core/weather_ui/degrees.dart';
import 'package:weather_app/core/weather_ui/hover_effect.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/settings/settings.dart';
import 'package:weather_app/features/weather/domain/domain.dart';
import '../../../mappers/weather_ui_mapper.dart';
import '../layouts/weather_layout_metrics.dart';

import 'hourly_item_widget.dart';
import 'weather_data_card.dart';

class HourlyForecastCard extends StatelessWidget {
  const HourlyForecastCard({
    super.key,
    required this.hours,
    required this.selectedIndex,
    required this.onSelected,
    required this.cityNow,
  });

  final List<HourlyForecastEntity> hours;

  /// Index into [hours] (the full list, not the filtered one).
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Current date and time in the city (not on the phone).
  final DateTime cityNow;
  static const double _listHeight = 150;

  /// Indexes (into [hours]) of the current hour and the 23 hours after it.
  /// [hours] starts at midnight today and continues into tomorrow.
  List<int> get _upcomingIndexes {
    final start = cityNow.hour < hours.length ? cityNow.hour : 0;
    return [for (var i = start; i < hours.length && i < start + 24; i++) i];
  }

  /// One tappable hour. [position] is its place in the visible list.
  Widget _tile(
    BuildContext context,
    List<int> indexes,
    int position,
    TemperatureUnit unit, {
    double? width = 66,
  }) {
    final realIndex = indexes[position];
    final hour = hours[realIndex];

    return HoverEffect(
      scale: 1.05,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(realIndex),
        child: HourlyItemWidget(
          temperature: degrees(unit.fromCelsius(hour.temperature)),
          condition: hour.conditionAt(),
          isNight: hour.isNight,
          time: position == 0
              ? context.l10n.now
              : hour.time.replaceAll(':', '.'),
          isNow: realIndex == selectedIndex,
          width: width,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final indexes = _upcomingIndexes;
    final slots = context.layoutMetrics.hourlyCount;
    final unit = context.select(
      (SettingsCubit c) => c.state.settings.temperatureUnit,
    );

    return WeatherDataCard(
      child: _ScrollableHours(
        date: cityNow,
        slots: slots,
        itemCount: indexes.length,
        itemBuilder: (position) => _tile(
          context,
          indexes,
          position,
          unit,
          width: slots == null ? 66 : null,
        ),
      ),
    );
  }
}

class _HourlyHeader extends StatelessWidget {
  const _HourlyHeader({required this.date, this.arrows});

  final DateTime date;
  final Widget? arrows;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(context.l10n.today, style: AppTextStyles.titleLarge),
      const Spacer(),
      Text(
        formatDate(context, 'MMM d', date),
        style: AppTextStyles.bodyMedium,
      ),
      ?arrows,
    ],
  );
}

/// The header and the horizontally scrolling list of hours.
///
/// Phones use narrow tiles. Tablet and desktop ([slots] is set) fit [slots]
/// tiles in the card and show two arrows in the header to reach the rest.
class _ScrollableHours extends StatefulWidget {
  const _ScrollableHours({
    required this.date,
    required this.slots,
    required this.itemCount,
    required this.itemBuilder,
  });

  final DateTime date;
  final int? slots;
  final int itemCount;
  final Widget Function(int position) itemBuilder;

  @override
  State<_ScrollableHours> createState() => _ScrollableHoursState();
}

class _ScrollableHoursState extends State<_ScrollableHours> {
  static const double _gap = 8;

  /// Room around the tiles, so the selected one (moved up a little) and the
  /// hovered one (a little bigger) are not cut off.
  static const _edge = EdgeInsets.symmetric(horizontal: 2, vertical: 8);

  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Moves one full page of tiles: [direction] is 1 (later) or -1 (earlier).
  void _page(int direction) {
    final position = _controller.position;
    final step = position.viewportDimension - _edge.horizontal + _gap;
    _controller.animateTo(
      (position.pixels + step * direction).clamp(0, position.maxScrollExtent),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _arrow(IconData icon, int direction, bool enabled) => IconButton(
    onPressed: enabled ? () => _page(direction) : null,
    icon: Icon(icon, size: 16),
    color: Colors.white,
    disabledColor: Colors.white30,
    visualDensity: VisualDensity.compact,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 28, height: 28),
  );

  Widget _arrows() => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final position = _controller.hasClients ? _controller.position : null;
      final atStart = position == null || position.pixels <= 0;
      final atEnd =
          position != null && position.pixels >= position.maxScrollExtent;

      return Padding(
        padding: const EdgeInsetsDirectional.only(start: 12),
        child: Row(
          spacing: 4,
          children: [
            _arrow(Icons.arrow_back_ios_new, -1, !atStart),
            _arrow(Icons.arrow_forward_ios, 1, !atEnd),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final slots = widget.slots;
    final wide = slots != null;

    return Column(
      children: [
        _HourlyHeader(date: widget.date, arrows: wide ? _arrows() : null),
        SizedBox(
          height: HourlyForecastCard._listHeight + _edge.vertical,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = wide
                  ? (constraints.maxWidth -
                            _edge.horizontal -
                            _gap * (slots - 1)) /
                        slots
                  : null;

              // A mouse cannot drag a list by default, so it is allowed here.
              return ScrollConfiguration(
                behavior: ScrollConfiguration.of(
                  context,
                ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                child: ListView.separated(
                  controller: _controller,
                  // Wide screens: tiles must not draw over the next column.
                  clipBehavior: wide ? Clip.hardEdge : Clip.none,
                  padding: _edge,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.itemCount,
                  separatorBuilder: (_, _) => const SizedBox(width: _gap),
                  itemBuilder: (_, position) => SizedBox(
                    width: tileWidth,
                    child: widget.itemBuilder(position),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
