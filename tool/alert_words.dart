// The words of an alert for the push, in the same two languages as the app.
//
// The code from "class AlertText" down is a COPY of the first part of
// lib/features/alerts/presentation/mappers/alert_texts.dart (everything before
// its "Look" section), with `AppLocalizations l` replaced by `dynamic l`. The
// app gets its texts from the generated AppLocalizations class; here
// [ArbStrings] answers the same calls (`l.alertWindDetail(...)`) from the same
// translation files, so the push says exactly what the app says. When
// alert_texts.dart changes, copy the change here.
import 'dart:convert';
import 'dart:io';

import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';

/// Looks texts up in the translation files (`lib/l10n/app_en.arb` and
/// `lib/l10n/app_ar.arb`). Any `l.someKey` or
/// `l.someKey(a, b)` works: placeholders are filled in the order they appear in
/// the English file.
class ArbStrings {
  ArbStrings._(this._messages, this._fallback, this._order);

  factory ArbStrings.load(String language) {
    final english = _read('en');
    final order = <String, List<String>>{};
    for (final e in english.entries) {
      if (!e.key.startsWith('@') || e.key == '@@locale') continue;
      final value = e.value;
      if (value is! Map) continue;
      final placeholders = value['placeholders'];
      if (placeholders is Map) {
        order[e.key.substring(1)] = placeholders.keys.cast<String>().toList();
      }
    }
    return ArbStrings._(
      language == 'en' ? english : _read(language),
      english,
      order,
    );
  }

  final Map<String, dynamic> _messages;
  final Map<String, dynamic> _fallback;
  final Map<String, List<String>> _order;

  static Map<String, dynamic> _read(String language) =>
      jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
          as Map<String, dynamic>;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final match = RegExp(r'Symbol\("(.*)"\)')
        .firstMatch(invocation.memberName.toString());
    final key = match?.group(1) ?? '';
    var text = (_messages[key] ?? _fallback[key]) as String?;
    if (text == null) return key; // never crash the run for a missing text
    final names = _order[key] ?? const <String>[];
    final args = invocation.positionalArguments;
    for (var i = 0; i < names.length && i < args.length; i++) {
      text = text!.replaceAll('{${names[i]}}', '${args[i]}');
    }
    return text;
  }
}

/// The words of one alert, in the app's language. The alert logic never builds
/// text, so everything the user reads about an alert comes from this file and
/// from the translation files (`lib/l10n`).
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

AlertText alertTextFor(
  dynamic l,
  AlertEntity a, {
  TemperatureUnit tempUnit = TemperatureUnit.celsius,
  WindSpeedUnit windUnit = WindSpeedUnit.kmh,
}) {
  final s = a.severity;
  final p = a.peak;
  final x = a.extra ?? 0;
  final severe = s == AlertSeverity.severe;

  // The alert rules work in °C and km/h; only the text is converted.
  String degrees(double celsius) => '${tempUnit.fromCelsius(celsius)}';
  // A difference between two temperatures: no +32 for Fahrenheit.
  String degreesApart(double celsius) =>
      _n(tempUnit == TemperatureUnit.fahrenheit ? celsius * 9 / 5 : celsius);
  String speed(double kmh) =>
      '${windUnit.fromKmh(kmh)} '
      '${windUnit == WindSpeedUnit.mph ? l.windUnitMph : l.windUnitKmh}';

  return switch (a.type) {
    AlertType.wind => AlertText(
      title: _by(
        s,
        l.alertWindTitleNotice,
        l.alertWindTitleCaution,
        l.alertWindTitleSevere,
      ),
      detail: l.alertWindDetail(speed(p)),
      tip: _by(
        s,
        l.alertWindTipNotice,
        l.alertWindTipCaution,
        l.alertWindTipSevere,
      ),
    ),
    AlertType.rainLikely => AlertText(
      title: l.alertRainLikelyTitle,
      detail: l.alertRainLikelyDetail(_n(p), _dec(x)),
      tip: l.alertRainLikelyTip,
    ),
    AlertType.heavyRain => AlertText(
      title: severe ? l.alertHeavyRainTitleSevere : l.alertHeavyRainTitle,
      detail: l.alertHeavyRainDetail(_dec(p)),
      tip: _by(
        s,
        l.alertHeavyRainTipNotice,
        l.alertHeavyRainTipCaution,
        l.alertHeavyRainTipSevere,
      ),
    ),
    AlertType.lotsOfRain => AlertText(
      title: severe ? l.alertLotsOfRainTitleSevere : l.alertLotsOfRainTitle,
      detail: l.alertLotsOfRainDetail(_n(p)),
      tip: _by(
        s,
        l.alertLotsOfRainTipNotice,
        l.alertLotsOfRainTipCaution,
        l.alertLotsOfRainTipSevere,
      ),
    ),
    AlertType.thunderstorm => AlertText(
      title: severe ? l.alertThunderstormTitleSevere : l.alertThunderstormTitle,
      detail: a.extra != null
          ? (severe
                ? l.alertThunderstormRainDetailSevere(_dec(x))
                : l.alertThunderstormRainDetail(_dec(x)))
          : severe
          ? l.alertThunderstormDetailSevere
          : l.alertThunderstormDetail,
      tip: severe ? l.alertThunderstormTipSevere : l.alertThunderstormTip,
    ),
    AlertType.stormPotential => AlertText(
      title: l.alertStormPotentialTitle,
      detail: l.alertStormPotentialDetail,
      tip: l.alertStormPotentialTip,
    ),
    AlertType.snow => AlertText(
      title: s == AlertSeverity.caution
          ? l.alertSnowTitleHeavy
          : l.alertSnowTitle,
      detail: s == AlertSeverity.caution
          ? l.alertSnowDetailHeavy
          : l.alertSnowDetail,
      tip: s == AlertSeverity.caution ? l.alertSnowTipHeavy : l.alertSnowTip,
    ),
    AlertType.heavySnowfall => AlertText(
      title: severe
          ? l.alertHeavySnowfallTitleSevere
          : l.alertHeavySnowfallTitle,
      detail: l.alertHeavySnowfallDetail(_dec(p)),
      tip: l.alertHeavySnowfallTip,
    ),
    AlertType.freezingRain => AlertText(
      title: severe ? l.alertFreezingRainTitleSevere : l.alertFreezingRainTitle,
      detail: l.alertFreezingRainDetail,
      tip: l.alertFreezingRainTip,
    ),
    AlertType.icyRoads => AlertText(
      title: l.alertIcyRoadsTitle,
      detail: l.alertIcyRoadsDetail(degrees(p)),
      tip: l.alertIcyRoadsTip,
    ),
    AlertType.cold => AlertText(
      title: _by(
        s,
        l.alertColdTitleNotice,
        l.alertColdTitleCaution,
        l.alertColdTitleSevere,
      ),
      detail: l.alertColdDetail(degrees(p)),
      tip: _by(
        s,
        l.alertColdTipNotice,
        l.alertColdTipCaution,
        l.alertColdTipSevere,
      ),
    ),
    AlertType.heat => AlertText(
      title: _by(
        s,
        l.alertHeatTitleNotice,
        l.alertHeatTitleCaution,
        l.alertHeatTitleSevere,
      ),
      detail: l.alertHeatDetail(degrees(p)),
      tip: _by(
        s,
        l.alertHeatTipNotice,
        l.alertHeatTipCaution,
        l.alertHeatTipSevere,
      ),
    ),
    AlertType.feelsLike => AlertText(
      title: x < 0
          ? _by(
              s,
              l.alertFeelsLikeColdTitleNotice,
              l.alertFeelsLikeColdTitleCaution,
              l.alertFeelsLikeColdTitleSevere,
            )
          : _by(
              s,
              l.alertFeelsLikeHotTitleNotice,
              l.alertFeelsLikeHotTitleCaution,
              l.alertFeelsLikeHotTitleSevere,
            ),
      detail: l.alertFeelsLikeDetail(degrees(x)),
      tip: x < 0 ? l.alertFeelsLikeColdTip : l.alertFeelsLikeHotTip,
    ),
    AlertType.tempSwing => AlertText(
      title: x > 0 ? l.alertTempSwingWarmTitle : l.alertTempSwingCoolTitle,
      detail: x > 0
          ? l.alertTempSwingWarmDetail(degreesApart(p))
          : l.alertTempSwingCoolDetail(degreesApart(p)),
      tip: l.alertTempSwingTip,
    ),
    AlertType.warmNight => AlertText(
      title: l.alertWarmNightTitle,
      detail: l.alertWarmNightDetail(degrees(p)),
      tip: l.alertWarmNightTip,
    ),
    AlertType.fog => AlertText(
      title: l.alertFogTitle,
      detail: l.alertFogDetail,
      tip: l.alertFogTip,
    ),
    AlertType.lowVisibility => AlertText(
      title: _by(
        s,
        l.alertLowVisibilityTitleNotice,
        l.alertLowVisibilityTitleCaution,
        l.alertLowVisibilityTitleSevere,
      ),
      detail: l.alertLowVisibilityDetail(_n(p)),
      tip: l.alertLowVisibilityTip,
    ),
    AlertType.uv => AlertText(
      title: _by(
        s,
        l.alertUvTitleNotice,
        l.alertUvTitleCaution,
        l.alertUvTitleSevere,
      ),
      detail: l.alertUvDetail(_n(p)),
      tip: _by(s, l.alertUvTipNotice, l.alertUvTipCaution, l.alertUvTipSevere),
    ),
    AlertType.pressureDrop => AlertText(
      title: l.alertPressureDropTitle,
      detail: l.alertPressureDropDetail(_n(p)),
      tip: l.alertPressureDropTip,
    ),
    AlertType.dust => AlertText(
      title: _by(
        s,
        l.alertDustTitleNotice,
        l.alertDustTitleCaution,
        l.alertDustTitleSevere,
      ),
      detail: l.alertDustDetail(_n(p)),
      tip: _by(
        s,
        l.alertDustTipNotice,
        l.alertDustTipCaution,
        l.alertDustTipSevere,
      ),
    ),
    AlertType.airQuality => AlertText(
      title: _by(
        s,
        l.alertAirQualityTitleNotice,
        l.alertAirQualityTitleCaution,
        l.alertAirQualityTitleSevere,
      ),
      detail: l.alertAirQualityDetail(_n(p)),
      tip: l.alertAirQualityTip,
    ),
    AlertType.highWaves => AlertText(
      title: _by(
        s,
        l.alertHighWavesTitleNotice,
        l.alertHighWavesTitleCaution,
        l.alertHighWavesTitleSevere,
      ),
      detail: l.alertHighWavesDetail(_dec(p)),
      tip: l.alertHighWavesTip,
    ),
  };
}

// ---------------------------------------------------------------------------
// When
// ---------------------------------------------------------------------------

/// The short name of a weekday (`DateTime.monday` ... `DateTime.sunday`).
String weekdayName(dynamic l, int weekday) => switch (weekday) {
  DateTime.monday => l.weekdayMon,
  DateTime.tuesday => l.weekdayTue,
  DateTime.wednesday => l.weekdayWed,
  DateTime.thursday => l.weekdayThu,
  DateTime.friday => l.weekdayFri,
  DateTime.saturday => l.weekdaySat,
  _ => l.weekdaySun,
};

/// "3 PM" (English) or "3 م" (Arabic).
String clockLabel(dynamic l, DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h ${t.hour < 12 ? l.timeAm : l.timePm}';
}

enum _Day { today, tomorrow, other }

_Day _dayKind(DateTime day, DateTime now) {
  final diff = DateTime.utc(
    day.year,
    day.month,
    day.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  if (diff == 0) return _Day.today;
  if (diff == 1) return _Day.tomorrow;
  return _Day.other;
}

String _dayLabel(dynamic l, DateTime day, _Day kind) => switch (kind) {
  _Day.today => l.today,
  _Day.tomorrow => l.tomorrow,
  _Day.other => weekdayName(l, day.weekday),
};

/// The day inside a sentence ("Until tomorrow, 8 AM").
String _dayInline(dynamic l, DateTime day, _Day kind) =>
    kind == _Day.tomorrow ? l.tomorrowInline : _dayLabel(l, day, kind);

/// "Today, 2 PM – 7 PM", "Until tomorrow, 8 AM", "Until 7 PM".
String alertWhen(dynamic l, AlertEntity a, DateTime now) {
  final lastHour = a.end.subtract(const Duration(minutes: 1));
  final endKind = _dayKind(lastHour, now);

  if (!a.start.isAfter(now)) {
    return endKind == _Day.today
        ? l.whenUntil(clockLabel(l, a.end))
        : l.whenUntilDay(
            _dayInline(l, lastHour, endKind),
            clockLabel(l, a.end),
          );
  }
  final startKind = _dayKind(a.start, now);
  final startLabel = _dayLabel(l, a.start, startKind);
  final endLabel = _dayLabel(l, lastHour, endKind);
  return startLabel == endLabel
      ? l.whenSameDay(startLabel, clockLabel(l, a.start), clockLabel(l, a.end))
      : l.whenDifferentDays(
          startLabel,
          clockLabel(l, a.start),
          _dayInline(l, lastHour, endKind),
          clockLabel(l, a.end),
        );
}
