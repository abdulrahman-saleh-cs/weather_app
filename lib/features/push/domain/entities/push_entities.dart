import 'package:equatable/equatable.dart';

/// Can the app show push notifications on this phone?
enum PushPermission {
  /// Not checked yet.
  unknown,

  /// This phone cannot get pushes (iPhone, web, or Firebase did not start).
  unsupported,

  /// The question has not been asked yet.
  notAsked,
  granted,
  denied,
}

/// One saved city, as the server needs it to look up its forecast.
class PushCity extends Equatable {
  const PushCity({
    required this.name,
    required this.label,
    required this.latitude,
    required this.longitude,
  });

  /// The name the city is saved with.
  final String name;

  /// The name in the app's language (used in the text of the push).
  final String label;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [name, label, latitude, longitude];
}

/// Everything the server needs to know about this phone (besides its token).
class PushRegistration extends Equatable {
  const PushRegistration({
    required this.language,
    required this.cities,
    this.temperatureUnit = 'celsius',
    this.windUnit = 'kmh',
  });

  final String language;
  final String temperatureUnit;
  final String windUnit;
  final List<PushCity> cities;

  @override
  List<Object?> get props => [language, cities, temperatureUnit, windUnit];
}

/// A push that arrived while the app is open.
class PushMessage extends Equatable {
  const PushMessage({
    required this.id,
    required this.title,
    required this.body,
  });

  final String id;
  final String title;
  final String body;

  @override
  List<Object?> get props => [id, title, body];
}

/// The settings that decide if and how this phone is registered.
class PushInputs extends Equatable {
  const PushInputs({
    required this.alertsOn,
    required this.language,
    this.temperatureUnit = 'celsius',
    this.windUnit = 'kmh',
  });

  /// The "Weather alerts" switch.
  final bool alertsOn;
  final String language;
  final String temperatureUnit;
  final String windUnit;

  @override
  List<Object?> get props => [alertsOn, language, temperatureUnit, windUnit];
}

/// The alert of the notification the user tapped, until a screen takes it.
class PushTap {
  static Map<String, dynamic>? data;

  static Map<String, dynamic>? take() {
    final tapped = data;
    data = null;
    return tapped;
  }
}
