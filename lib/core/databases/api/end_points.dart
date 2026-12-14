class EndPoints {
  static const String forecastBaseUrl = 'https://api.open-meteo.com/v1/';
  static const String geocodingBaseUrl =
      'https://geocoding-api.open-meteo.com/v1/';
  static const String airQualityBaseUrl =
      'https://air-quality-api.open-meteo.com/v1/';
  static const String marineBaseUrl = 'https://marine-api.open-meteo.com/v1/';
  static const String forecast = 'forecast';
  static const String search = 'search';
  static const String airQuality = 'air-quality';
  static const String marine = 'marine';
}

class ApiKeys {
  static const String lat = 'latitude';
  static const String lon = 'longitude';
  static const String current = 'current';
  static const String hourly = 'hourly';
  static const String daily = 'daily';
  static const String timezone = 'timezone';
  static const String forecastDays = 'forecast_days';
}
