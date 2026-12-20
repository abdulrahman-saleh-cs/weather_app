import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/core/databases/api/api.dart';

abstract class PlaceNameRemoteDataSource {
  /// The name of the city at this position, or `null` when the answer has none.
  /// Throws when the request fails.
  Future<String?> getPlaceName({
    required double latitude,
    required double longitude,
  });
}

class PlaceNameRemoteDataSourceImpl implements PlaceNameRemoteDataSource {
  final ApiConsumer api;

  /// Tells which language the name of the city should come in.
  final LanguageCodeProvider language;

  PlaceNameRemoteDataSourceImpl({required this.api, required this.language});

  @override
  Future<String?> getPlaceName({
    required double latitude,
    required double longitude,
  }) async {
    final response = await api.get(
      '${EndPoints.reverseGeocodingBaseUrl}${EndPoints.reverseGeocode}',
      queryParameters: {
        ApiKeys.lat: latitude,
        ApiKeys.lon: longitude,
        'localityLanguage': language.code,
      },
    );
    if (response is! Map) return null;

    // From the most to the least specific name the answer can hold.
    for (final key in const ['city', 'locality', 'principalSubdivision']) {
      final value = response[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }
}
