import 'package:geolocator/geolocator.dart';

/// Where the phone is. Plain numbers, so nothing outside this file needs to
/// know about the `geolocator` package.
class GpsPoint {
  const GpsPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

/// What the user allowed. [denied] can still be asked again; [deniedForever]
/// can only be changed in the phone's settings.
enum DevicePermission { granted, denied, deniedForever }

/// The only place that talks to the phone's location services.
abstract class LocationService {
  /// `false` when GPS / location services are turned off on the phone.
  Future<bool> isServiceEnabled();

  Future<DevicePermission> checkPermission();

  /// Shows the system permission dialog (when the system allows it).
  Future<DevicePermission> requestPermission();

  /// Throws when no position arrives within [timeout] (for example on an
  /// emulator without a mock location), so nothing waits forever.
  Future<GpsPoint> getCurrentPosition({required Duration timeout});

  /// Opens this app's page in the phone's settings.
  Future<bool> openAppSettings();
}

class GeolocatorLocationService implements LocationService {
  @override
  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<DevicePermission> checkPermission() async =>
      _map(await Geolocator.checkPermission());

  @override
  Future<DevicePermission> requestPermission() async =>
      _map(await Geolocator.requestPermission());

  @override
  Future<GpsPoint> getCurrentPosition({required Duration timeout}) async {
    final position = await Geolocator.getCurrentPosition(
      // A city-level position is enough for weather, and it arrives faster.
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: timeout,
      ),
      // The plugin's own limit is not honoured on every platform, so this one
      // is the safety net: it always ends.
    ).timeout(timeout + const Duration(seconds: 2));
    return GpsPoint(position.latitude, position.longitude);
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  static DevicePermission _map(LocationPermission permission) =>
      switch (permission) {
        LocationPermission.whileInUse ||
        LocationPermission.always => DevicePermission.granted,
        LocationPermission.deniedForever => DevicePermission.deniedForever,
        LocationPermission.denied ||
        LocationPermission.unableToDetermine => DevicePermission.denied,
      };
}
