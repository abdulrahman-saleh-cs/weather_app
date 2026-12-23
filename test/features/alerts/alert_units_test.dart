import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import 'package:weather_app/features/alerts/presentation/mappers/alert_texts.dart';
import 'package:weather_app/features/settings/domain/entities/app_settings.dart';
import 'package:weather_app/l10n/app_localizations.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  AlertEntity alert(AlertType type, double peak, [double? extra]) =>
      AlertEntity(
        type: type,
        severity: AlertSeverity.caution,
        start: DateTime.utc(2026, 1, 1, 10),
        end: DateTime.utc(2026, 1, 1, 12),
        peak: peak,
        extra: extra,
        values: const [],
        stripStart: DateTime.utc(2026, 1, 1, 10),
      );

  String detail(AlertEntity a) => alertTextFor(
    l,
    a,
    tempUnit: TemperatureUnit.fahrenheit,
    windUnit: WindSpeedUnit.mph,
  ).detail;

  test('wind is shown in mph', () {
    expect(detail(alert(AlertType.wind, 100)), 'Gusts up to 62 mph.');
  });

  test('a temperature is converted to Fahrenheit', () {
    expect(detail(alert(AlertType.heat, 40)), 'Up to 104°.');
  });

  test('a temperature difference has no +32', () {
    expect(
      detail(alert(AlertType.tempSwing, 10, 10)),
      'About 18° warmer than the same time a day earlier.',
    );
  });

  test('the default stays in km/h', () {
    final text = alertTextFor(l, alert(AlertType.wind, 92));
    expect(text.detail, 'Gusts up to 92 km/h.');
  });
}
