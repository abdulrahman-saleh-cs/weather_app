import 'package:equatable/equatable.dart';
import 'package:weather_app/features/settings/domain/domain.dart';

class SettingsState extends Equatable {
  const SettingsState({
    this.settings = const AppSettings(),
    this.lastUpdated,
    this.appVersion = fallbackVersion,
  });

  /// Shown until the real version is read, or when it cannot be read.
  static const fallbackVersion = '1.0.0';

  final AppSettings settings;

  /// When the weather was last loaded. `null` when it never was (or after the
  /// cached data was cleared and nothing has loaded since).
  final DateTime? lastUpdated;
  final String appVersion;

  SettingsState copyWith({
    AppSettings? settings,
    DateTime? lastUpdated,
    bool clearLastUpdated = false,
    String? appVersion,
  }) => SettingsState(
    settings: settings ?? this.settings,
    lastUpdated: clearLastUpdated ? null : lastUpdated ?? this.lastUpdated,
    appVersion: appVersion ?? this.appVersion,
  );

  @override
  List<Object?> get props => [settings, lastUpdated, appVersion];
}
