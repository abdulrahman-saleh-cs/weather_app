import 'package:equatable/equatable.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/features/cities/domain/domain.dart';

/// A place we want the name of in the app's language: the name it was saved
/// with (the key everything else uses) and where it is.
class PlaceRef extends Equatable {
  const PlaceRef({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [name, latitude, longitude];
}

/// How a place is written in the app's language.
class PlaceLabel extends Equatable {
  const PlaceLabel({required this.name, required this.subtitle});

  /// "Benghazi" or "بنغازي".
  final String name;

  /// "Banghazi, Libya" or "بنغازي، ليبيا" (may be empty).
  final String subtitle;

  @override
  List<Object?> get props => [name, subtitle];
}

/// The names found so far, for the current language only.
class PlaceLabelsState extends Equatable {
  const PlaceLabelsState({this.byCoords = const {}, this.byName = const {}});

  /// Exact: by the coordinates of the place.
  final Map<String, PlaceLabel> byCoords;

  /// By the name the place was saved with, for screens that only know the name
  /// (the home screen, the alerts, the notifications).
  final Map<String, PlaceLabel> byName;

  static String keyOf(double latitude, double longitude) =>
      '$latitude|$longitude';

  /// The label of a saved city, or `null` when its name is not known yet.
  PlaceLabel? forCity(CityEntity city) =>
      byCoords[keyOf(city.latitude, city.longitude)] ?? byName[city.name];

  /// The name to show for a place saved as [storedName]. Until the name in the
  /// app's language is known, the saved name itself. Without tashkeel.
  String nameOf(String storedName) =>
      withoutTashkeel(byName[storedName]?.name ?? storedName);

  @override
  List<Object?> get props => [byCoords, byName];
}
