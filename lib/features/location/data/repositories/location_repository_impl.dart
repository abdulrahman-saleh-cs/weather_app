import 'package:weather_app/core/location/location.dart';
import 'package:weather_app/features/location/domain/domain.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationService service;

  LocationRepositoryImpl({required this.service});

  /// How long to wait for a position. An emulator with no mock location never
  /// answers, so this is what keeps the app from waiting forever.
  static const _timeout = Duration(seconds: 8);

  @override
  Future<LocationResult> getCurrentLocation() => _locate(ask: false);

  @override
  Future<LocationResult> requestCurrentLocation() => _locate(ask: true);

  @override
  Future<bool> openAppSettings() async {
    try {
      return await service.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  /// Checks the services, then the permission (asking when [ask] is set and
  /// the system still allows it), then reads the position. Never throws.
  Future<LocationResult> _locate({required bool ask}) async {
    try {
      if (!await service.isServiceEnabled()) {
        return const LocationResult(LocationAccess.serviceDisabled);
      }

      var permission = await service.checkPermission();
      if (permission == DevicePermission.denied && ask) {
        permission = await service.requestPermission();
      }
      switch (permission) {
        case DevicePermission.deniedForever:
          return const LocationResult(LocationAccess.deniedForever);
        case DevicePermission.denied:
          return const LocationResult(LocationAccess.denied);
        case DevicePermission.granted:
          break;
      }

      final point = await service.getCurrentPosition(timeout: _timeout);
      return LocationResult(
        LocationAccess.granted,
        DeviceLocation(latitude: point.latitude, longitude: point.longitude),
      );
    } catch (_) {
      // Timeout, LocationServiceDisabledException, a missing manifest entry
      // ... all of them mean the same to the app: no position right now.
      return const LocationResult(LocationAccess.failed);
    }
  }
}
