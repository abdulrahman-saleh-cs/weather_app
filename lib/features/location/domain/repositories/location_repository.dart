import '../entities/entities.dart';

abstract class LocationRepository {
  /// Reads the position without ever showing a permission dialog.
  Future<LocationResult> getCurrentLocation();

  /// Asks for permission when it can still be asked, then reads the position.
  Future<LocationResult> requestCurrentLocation();

  /// Only checks that location can still be used: no dialog and no position
  /// read. [LocationAccess.granted] here carries no location.
  Future<LocationAccess> checkAccess();

  /// Opens this app's page in the phone's settings.
  Future<bool> openAppSettings();
}
