class EndPoints {
  static const String forecastBaseUrl = 'https://api.open-meteo.com/v1/';
  static const String geocodingBaseUrl =
      'https://geocoding-api.open-meteo.com/v1/';
  static const String airQualityBaseUrl =
      'https://air-quality-api.open-meteo.com/v1/';
  static const String marineBaseUrl = 'https://marine-api.open-meteo.com/v1/';
  // Open-Meteo has no reverse lookup (position -> place name), so this free,
  // key-less service is used for the name of the city the phone is in.
  static const String reverseGeocodingBaseUrl =
      'https://api.bigdatacloud.net/data/';
  static const String forecast = 'forecast';
  static const String search = 'search';
  static const String airQuality = 'air-quality';
  static const String marine = 'marine';
  static const String reverseGeocode = 'reverse-geocode-client';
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
