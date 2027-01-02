import 'package:flutter/foundation.dart';
import 'package:weather_app/core/location/location.dart';
import 'package:weather_app/features/location/domain/domain.dart';
import '../data_sources/data_sources.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationService service;
  final PlaceNameRemoteDataSource placeNames;

  LocationRepositoryImpl({required this.service, required this.placeNames});

  /// How long to wait for a position. An emulator with no mock location never
  /// answers, so this is what keeps the app from waiting forever.
  static const _timeout = Duration(seconds: 8);

  /// Web only: how long to wait for an answer to the browser's question. It
  /// can be ignored or closed, and the home screen waits for this step. A
  /// phone's dialog has to be answered, so there is no limit there.
  static const _webAnswerTimeout = Duration(seconds: 15);

  /// How long to wait for the city name. It is only a label, so the app does
  /// not wait long for it.
  static const _nameTimeout = Duration(seconds: 4);

  /// Debug builds only: these lines can hold the user's coordinates and place
  /// name (also inside an error's text), and `debugPrint` prints in release too.
  void _log(String message) {
    if (kDebugMode) debugPrint('[location] $message');
  }

  @override
  Future<LocationResult> getCurrentLocation() => _locate(ask: false);

  @override
  Future<LocationResult> requestCurrentLocation() => _locate(ask: true);

  @override
  Future<LocationAccess> checkAccess() async {
    try {
      // Location turned off for the whole phone is temporary: not a refusal.
      if (!await service.isServiceEnabled()) {
        return LocationAccess.serviceDisabled;
      }
      final permission = await service.checkPermission();
      _log('permission re-check: $permission');
      return switch (permission) {
        DevicePermission.granted => LocationAccess.granted,
        DevicePermission.denied => LocationAccess.denied,
        DevicePermission.deniedForever => LocationAccess.deniedForever,
      };
    } catch (error) {
      _log('could not re-check the permission: $error');
      return LocationAccess.failed;
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await service.openAppSettings();
    } catch (error) {
      _log('openAppSettings failed: $error');
      return false;
    }
  }

  /// Checks the services, then the permission (asking when [ask] is set and
  /// the system still allows it), then reads the position. Never throws.
  Future<LocationResult> _locate({required bool ask}) async {
    try {
      if (!await service.isServiceEnabled()) {
        _log('location services are off');
        return const LocationResult(LocationAccess.serviceDisabled);
      }

      var permission = await service.checkPermission();
      _log('permission: $permission (ask: $ask)');
      if (permission == DevicePermission.denied && ask) {
        final answer = service.requestPermission();
        permission = await (kIsWeb
            ? answer.timeout(_webAnswerTimeout)
            : answer);
        _log('permission after asking: $permission');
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
      _log('position: ${point.latitude}, ${point.longitude}');
      final name = await _placeName(point);
      return LocationResult(
        LocationAccess.granted,
        DeviceLocation(
          latitude: point.latitude,
          longitude: point.longitude,
          name: name,
        ),
      );
    } catch (error) {
      // Timeout, LocationServiceDisabledException, a missing manifest entry
      // ... all of them mean the same to the app: no position right now. The
      // real reason is printed so it can be found in the console.
      _log('could not read a position: $error');
      return const LocationResult(LocationAccess.failed);
    }
  }

  /// The name of the city at [point], or `null` (no internet, slow answer...).
  /// Never throws: a missing name must not stop the weather from loading.
  Future<String?> _placeName(GpsPoint point) async {
    try {
      final name = await placeNames
          .getPlaceName(latitude: point.latitude, longitude: point.longitude)
          .timeout(_nameTimeout);
      _log('place name: $name');
      return name;
    } catch (error) {
      _log('could not find the place name: $error');
      return null;
    }
  }
}
