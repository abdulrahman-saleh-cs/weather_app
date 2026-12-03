import 'package:flutter/material.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';

/// English words for one alert. The alert logic never builds text, so adding
/// another language later only touches this file.
class AlertText {
  const AlertText({
    required this.title,
    required this.detail,
    required this.tip,
  });

  final String title;
  final String detail;
  final String tip;
}

T _by<T>(AlertSeverity s, T notice, T caution, T severe) => switch (s) {
      AlertSeverity.notice => notice,
      AlertSeverity.caution => caution,
      AlertSeverity.severe => severe,
    };

String _n(double v) => v.round().toString();

String _dec(double v) {
  if (v >= 10) return v.round().toString();
  final t = v.toStringAsFixed(1);
  return t.endsWith('.0') ? t.substring(0, t.length - 2) : t;
}

AlertText alertTextFor(AlertEntity a) {
  final s = a.severity;
  final p = a.peak;
  final x = a.extra ?? 0;

  return switch (a.type) {
    AlertType.wind => AlertText(
        title: _by(s, 'Gusty wind', 'Strong gusts', 'Damaging gusts'),
        detail: 'Gusts up to ${_n(p)} km/h.',
        tip: _by(
          s,
          'Keep an eye on light items outside.',
          'Bring in anything light from the balcony or garden.',
          'Stay indoors if you can and keep away from trees and signs.',
        ),
      ),
    AlertType.rainLikely => AlertText(
        title: 'Rain likely',
        detail: '${_n(p)}% chance of rain, up to ${_dec(x)} mm an hour.',
        tip: 'Pack an umbrella before you head out.',
      ),
    AlertType.heavyRain => AlertText(
        title: _by(s, 'Heavy rain', 'Heavy rain', 'Very heavy rain'),
        detail: 'Up to ${_dec(p)} mm of rain an hour.',
        tip: _by(
          s,
          'Allow extra time to get around.',
          'Allow extra time and avoid low roads that flood.',
          'Avoid travel if you can and stay away from flooded roads.',
        ),
      ),
    AlertType.lotsOfRain => AlertText(
        title: _by(s, 'A lot of rain', 'A lot of rain', 'Extreme rainfall'),
        detail: '${_n(p)} mm of rain over 24 hours.',
        tip: _by(
          s,
          'Streets may stay wet for a while.',
          'Flooding is possible in low-lying areas.',
          'Serious flooding is possible, so stay away from rivers and low ground.',
        ),
      ),
    AlertType.thunderstorm => AlertText(
        title: s == AlertSeverity.severe ? 'Thunderstorm with hail' : 'Thunderstorm',
        detail: s == AlertSeverity.severe
            ? 'Lightning, heavy rain and hail are possible.'
            : 'Lightning and heavy rain are possible.',
        tip: s == AlertSeverity.severe
            ? 'Stay indoors and park your car under cover if you can.'
            : 'Stay indoors and away from open ground and tall trees.',
      ),
    AlertType.stormPotential => const AlertText(
        title: 'Storms could form',
        detail: 'The air is unstable, so sudden storms are possible.',
        tip: 'Check the sky before heading out.',
      ),
    AlertType.snow => AlertText(
        title: s == AlertSeverity.caution ? 'Heavy snow' : 'Snow',
        detail: s == AlertSeverity.caution
            ? 'Heavy snow is expected.'
            : 'Snow is expected.',
        tip: s == AlertSeverity.caution
            ? 'Take it slow on the road and allow extra time.'
            : 'Wear warm, waterproof shoes.',
      ),
    AlertType.heavySnowfall => AlertText(
        title: _by(s, 'Heavy snowfall', 'Heavy snowfall', 'Very heavy snowfall'),
        detail: 'Up to ${_dec(p)} cm of snow an hour.',
        tip: 'Avoid travel if you can, and keep warm.',
      ),
    AlertType.freezingRain => AlertText(
        title: s == AlertSeverity.severe ? 'Heavy freezing rain' : 'Freezing rain',
        detail: 'Rain freezes as it lands, so surfaces turn icy.',
        tip: 'Stay off the roads if you can and walk carefully.',
      ),
    AlertType.icyRoads => AlertText(
        title: 'Icy roads',
        detail: 'Wet ground near ${_n(p)}° can turn to ice.',
        tip: 'Drive slowly and watch your step.',
      ),
    AlertType.cold => AlertText(
        title: _by(s, 'Cold', 'Freezing temperatures', 'Extreme cold'),
        detail: 'Down to ${_n(p)}°.',
        tip: _by(
          s,
          'Dress warmly.',
          'Wear a warm coat and take it slow.',
          'Limit time outside and cover up well.',
        ),
      ),
    AlertType.heat => AlertText(
        title: _by(s, 'Warm weather', 'Hot weather', 'Extreme heat'),
        detail: 'Up to ${_n(p)}°.',
        tip: _by(
          s,
          'Drink water and find shade.',
          'Drink plenty of water and stay out of the midday sun.',
          'Avoid being outside in the afternoon.',
        ),
      ),
    AlertType.feelsLike => AlertText(
        title: x < 0
            ? _by(s, 'Cold wind chill', 'Bitter wind chill', 'Dangerous wind chill')
            : _by(s, 'Hot and humid', 'Very hot and humid', 'Dangerous heat'),
        detail: 'It will feel like ${_n(x)}°.',
        tip: x < 0
            ? 'Cover exposed skin when you go out.'
            : 'Take breaks in the shade and drink water.',
      ),
    AlertType.tempSwing => AlertText(
        title: x > 0 ? 'Sharp warm-up' : 'Sharp cooldown',
        detail:
            'About ${_n(p)}° ${x > 0 ? 'warmer' : 'colder'} than the same time a day earlier.',
        tip: 'Dress in layers.',
      ),
    AlertType.warmNight => AlertText(
        title: 'Warm night',
        detail: 'It stays around ${_n(p)}° overnight.',
        tip: 'Keep your room ventilated and drink water.',
      ),
    AlertType.fog => const AlertText(
        title: 'Foggy',
        detail: 'Fog is expected, so visibility will be low.',
        tip: 'Drive slowly with your lights on.',
      ),
    AlertType.lowVisibility => AlertText(
        title: _by(s, 'Reduced visibility', 'Poor visibility', 'Very poor visibility'),
        detail: 'Visibility down to ${_n(p)} m.',
        tip: 'Drive slowly and keep your distance.',
      ),
    AlertType.uv => AlertText(
        title: _by(s, 'High UV', 'Very high UV', 'Extreme UV'),
        detail: 'UV index up to ${_n(p)}.',
        tip: _by(
          s,
          'Wear sunscreen and sunglasses.',
          'Wear sunscreen and a hat, and seek shade at midday.',
          'Avoid the sun around midday and cover up.',
        ),
      ),
    AlertType.pressureDrop => AlertText(
        title: 'Pressure dropping fast',
        detail:
            'Falling about ${_n(p)} hPa in 3 hours, which often comes before stormy weather.',
        tip: 'Expect the weather to change soon.',
      ),
    AlertType.dust => AlertText(
        title: _by(s, 'Dusty air', 'Dust storm', 'Severe dust storm'),
        detail: 'Dust levels up to ${_n(p)} µg/m³.',
        tip: _by(
          s,
          'Sensitive people may want to stay indoors.',
          'Keep windows closed and wear a mask outside.',
          'Stay indoors and keep windows closed.',
        ),
      ),
    AlertType.airQuality => AlertText(
        title: _by(s, 'Unhealthy for sensitive people', 'Unhealthy air', 'Very unhealthy air'),
        detail: 'Air quality index up to ${_n(p)}.',
        tip: 'Limit time outside, especially with asthma or heart problems.',
      ),
    AlertType.highWaves => AlertText(
        title: _by(s, 'Rough sea', 'High waves', 'Dangerous waves'),
        detail: 'Waves up to ${_dec(p)} m.',
        tip: 'Stay away from the shore and keep out of the water.',
      ),
  };
}

// ---------------------------------------------------------------------------
// When
// ---------------------------------------------------------------------------

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String clockLabel(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h ${t.hour < 12 ? 'AM' : 'PM'}';
}

String _dayName(DateTime day, DateTime now) {
  final diff = DateTime.utc(day.year, day.month, day.day)
      .difference(DateTime.utc(now.year, now.month, now.day))
      .inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  return _weekdays[day.weekday - 1];
}

String _inline(String day) => day == 'Tomorrow' ? 'tomorrow' : day;

/// "Today, 2 PM – 7 PM", "Until tomorrow, 8 AM", "Until 7 PM".
String alertWhen(AlertEntity a, DateTime now) {
  final lastHour = a.end.subtract(const Duration(minutes: 1));
  final endDay = _dayName(lastHour, now);

  if (!a.start.isAfter(now)) {
    return endDay == 'Today'
        ? 'Until ${clockLabel(a.end)}'
        : 'Until ${_inline(endDay)}, ${clockLabel(a.end)}';
  }
  final startDay = _dayName(a.start, now);
  return startDay == endDay
      ? '$startDay, ${clockLabel(a.start)} – ${clockLabel(a.end)}'
      : '$startDay ${clockLabel(a.start)} – ${_inline(endDay)} ${clockLabel(a.end)}';
}

// ---------------------------------------------------------------------------
// Look
// ---------------------------------------------------------------------------

String severityLabel(AlertSeverity s) =>
    _by(s, 'Good to know', 'Be careful', 'Important');

Color severityColor(AlertSeverity s) => _by(
      s,
      const Color(0xFF9FD4FF),
      const Color(0xFFFFC983),
      const Color(0xFFFFA096),
    );

IconData alertIcon(AlertType t) => switch (t) {
      AlertType.wind => Icons.air_rounded,
      AlertType.rainLikely => Icons.umbrella_rounded,
      AlertType.heavyRain => Icons.water_drop_rounded,
      AlertType.lotsOfRain => Icons.flood_rounded,
      AlertType.thunderstorm => Icons.thunderstorm_rounded,
      AlertType.stormPotential => Icons.bolt_rounded,
      AlertType.snow => Icons.ac_unit_rounded,
      AlertType.heavySnowfall => Icons.snowing,
      AlertType.freezingRain => Icons.grain_rounded,
      AlertType.icyRoads => Icons.severe_cold_rounded,
      AlertType.cold => Icons.thermostat_rounded,
      AlertType.heat => Icons.wb_sunny_rounded,
      AlertType.feelsLike => Icons.device_thermostat_rounded,
      AlertType.tempSwing => Icons.swap_vert_rounded,
      AlertType.warmNight => Icons.nights_stay_rounded,
      AlertType.fog => Icons.foggy,
      AlertType.lowVisibility => Icons.visibility_off_rounded,
      AlertType.uv => Icons.light_mode_rounded,
      AlertType.pressureDrop => Icons.speed_rounded,
      AlertType.dust => Icons.blur_on_rounded,
      AlertType.airQuality => Icons.masks_rounded,
      AlertType.highWaves => Icons.waves_rounded,
    };

const _warm = [Color(0xFFFFB066), Color(0xFFFF8660)];
const _ice = [Color(0xFF8BD2FF), Color(0xFF5B9CFF)];
const _blue = [Color(0xFF7FB8FF), Color(0xFF6B86F2)];
const _dusk = [Color(0xFFC9C3F2), Color(0xFF9A93E0)];

/// Gradient behind the icon: warm for heat and wind, icy for cold, blue for
/// water and storms, lilac for air and visibility.
List<Color> alertTileColors(AlertEntity a) => switch (a.type) {
      AlertType.wind ||
      AlertType.heat ||
      AlertType.uv ||
      AlertType.warmNight ||
      AlertType.dust =>
        _warm,
      AlertType.feelsLike || AlertType.tempSwing =>
        (a.extra ?? 0) < 0 ? _ice : _warm,
      AlertType.snow ||
      AlertType.heavySnowfall ||
      AlertType.freezingRain ||
      AlertType.icyRoads ||
      AlertType.cold =>
        _ice,
      AlertType.rainLikely ||
      AlertType.heavyRain ||
      AlertType.lotsOfRain ||
      AlertType.thunderstorm ||
      AlertType.stormPotential ||
      AlertType.highWaves =>
        _blue,
      AlertType.fog ||
      AlertType.lowVisibility ||
      AlertType.pressureDrop ||
      AlertType.airQuality =>
        _dusk,
    };

extension AlertTypeUi on AlertType {
  /// Types where a higher number is worse, so a bar strip makes sense.
  bool get hasStrip => const {
        AlertType.wind,
        AlertType.rainLikely,
        AlertType.heavyRain,
        AlertType.lotsOfRain,
        AlertType.stormPotential,
        AlertType.heavySnowfall,
        AlertType.heat,
        AlertType.uv,
        AlertType.dust,
        AlertType.airQuality,
        AlertType.highWaves,
      }.contains(this);
}
