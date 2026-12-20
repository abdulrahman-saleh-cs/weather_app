import 'package:equatable/equatable.dart';
import 'device_location.dart';

/// Why a position could or could not be read. These are normal answers, not
/// errors, so they are an enum and not a `Failure`.
enum LocationAccess {
  /// Allowed, and a position was read.
  granted,

  /// Not allowed (the user said no, or was not asked). Can be asked again.
  denied,

  /// Not allowed, and the system will not ask again: only the phone's
  /// settings can change it.
  deniedForever,

  /// GPS / location services are turned off on the phone.
  serviceDisabled,

  /// Allowed, but no position arrived (timeout, no signal, no mock location
  /// on an emulator, or an unexpected error).
  failed,
}

class LocationResult extends Equatable {
  const LocationResult(this.access, [this.location]);

  final LocationAccess access;

  /// Set only when [access] is [LocationAccess.granted].
  final DeviceLocation? location;

  @override
  List<Object?> get props => [access, location];
}
