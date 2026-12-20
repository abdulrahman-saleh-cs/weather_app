import 'package:equatable/equatable.dart';

/// Where the phone is right now.
class DeviceLocation extends Equatable {
  const DeviceLocation({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [latitude, longitude];
}
