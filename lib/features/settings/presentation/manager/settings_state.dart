import 'package:equatable/equatable.dart';
import 'package:weather_app/features/location/location.dart';
import 'package:weather_app/features/settings/domain/domain.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.settings = const AppSettings(),
    this.lastUpdated,
    this.appVersion = fallbackVersion,
    this.deviceLocation,
    this.locating = false,
    this.startupPending = false,
  });

  /// Shown until the real version is read, or when it cannot be read.
  static const fallbackVersion = '1.0.0';

  final AppSettings settings;

  /// When the weather was last loaded. `null` when it never was (or after the
  /// cached data was cleared and nothing has loaded since).
  final DateTime? lastUpdated;
  final String appVersion;

  /// The phone's position, read in this run. `null` until it was read, and
  /// again when reading it failed.
  final DeviceLocation? deviceLocation;

  /// A position is being read right now (the switch shows a spinner).
  final bool locating;

  /// The start-up location step (first-launch permission, or the GPS read when
  /// the switch is on) has not finished. The home screen waits for it, so it
  /// never shows one city and then jumps to another.
  final bool startupPending;

  SettingsState copyWith({
    AppSettings? settings,
    DateTime? lastUpdated,
    bool clearLastUpdated = false,
    String? appVersion,
    DeviceLocation? deviceLocation,
    bool clearDeviceLocation = false,
    bool? locating,
    bool? startupPending,
  }) => SettingsState(
    settings: settings ?? this.settings,
    lastUpdated: clearLastUpdated ? null : lastUpdated ?? this.lastUpdated,
    appVersion: appVersion ?? this.appVersion,
    deviceLocation: clearDeviceLocation
        ? null
        : deviceLocation ?? this.deviceLocation,
    locating: locating ?? this.locating,
    startupPending: startupPending ?? this.startupPending,
  );

  @override
  List<Object?> get props => [
    settings,
    lastUpdated,
    appVersion,
    deviceLocation,
    locating,
    startupPending,
  ];
}
