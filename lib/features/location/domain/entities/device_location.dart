import 'package:equatable/equatable.dart';

/// Where the phone is right now.
class DeviceLocation extends Equatable {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    this.name,
  });

  final double latitude;
  final double longitude;

  /// The city the phone is in (for example "Benghazi"). `null` when it could
  /// not be found (no internet, or the service did not answer in time); the
  /// screen then shows a generic label.
  final String? name;

  @override
  List<Object?> get props => [latitude, longitude, name];
}
