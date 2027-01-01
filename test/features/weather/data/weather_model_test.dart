import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/data/models/models.dart';

import '../../../fixtures/weather_fixture.dart';

void main() {
  test('reads the current weather, the hours and the days', () {
    final weather = WeatherModel.fromJson(weatherJson(), 'Tripoli');

    expect(weather.cityName, 'Tripoli');
    expect(weather.temperature, 12.5);
    expect(weather.weatherCode, 61);
    expect(weather.tempMax, 18.6);
    expect(weather.tempMin, 8.4);
    expect(weather.humidity, 60);
    expect(weather.windSpeed, 9.4);
    expect(weather.rainChance, 40);
    expect(weather.isDay, isTrue);
    expect(weather.utcOffsetSeconds, 7200);
    expect(weather.savedAt, isNull);
    expect(weather.hourlyForecast, hasLength(48));
    expect(weather.dailyForecast, hasLength(2));
    expect(weather.dailyForecast.first.maxTemp, 19);
    expect(weather.dailyForecast.first.minTemp, 8);
  });

  test('the slot of the current hour shows the live reading', () {
    final hours = WeatherModel.fromJson(
      weatherJson(),
      'Tripoli',
    ).hourlyForecast;

    expect(hours[7].time, '07:00');
    expect(hours[7].temperature, 12.5);
    expect(hours[7].weatherCode, 61);
    expect(hours[7].isDay, isTrue);
    expect(hours[8].temperature, 10);
    expect(hours[8].weatherCode, 0);
    // The same hour tomorrow keeps its forecast.
    expect(hours[31].temperature, 10);
  });

  test('a missing chance of rain does not break the parsing', () {
    for (final value in <Object?>[
      null,
      <Object?>[],
      <Object?>[null],
    ]) {
      final json = weatherJson();
      json['daily']['precipitation_probability_max'] = value;

      expect(
        WeatherModel.fromJson(json, 'Tripoli').rainChance,
        isNull,
        reason: '$value',
      );
    }
  });

  test('an answer without the current weather is rejected', () {
    final json = weatherJson()..remove('current');

    expect(() => WeatherModel.fromJson(json, 'Tripoli'), throwsA(anything));
  });
}
