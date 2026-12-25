import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/location/location.dart';
import 'package:weather_app/features/settings/domain/domain.dart';
import 'settings_state.dart';

/// The user's choices, for the whole app. One instance lives for the whole run
/// (the language changes the app itself), and it starts with the saved values
/// already in place, so nothing flashes on launch.
///
/// It also decides when the phone's position is read: once at the first launch,
/// at every launch while "Use current location" is on, and when the user turns
/// that switch on.
class SettingsCubit extends Cubit<SettingsState> {
  final SaveSettings _saveSettings;
  final SaveLastUpdated _saveLastUpdated;
  final ClearCachedData _clearCachedData;
  final GetAppVersion _getAppVersion;
  final GetCurrentLocation _getCurrentLocation;
  final RequestCurrentLocation _requestCurrentLocation;
  final OpenLocationSettings _openLocationSettings;
  final CheckLocationAccess _checkLocationAccess;

  SettingsCubit({
    required GetSettings getSettings,
    required SaveSettings saveSettings,
    required GetLastUpdated getLastUpdated,
    required SaveLastUpdated saveLastUpdated,
    required ClearCachedData clearCachedData,
    required GetAppVersion getAppVersion,
    required GetCurrentLocation getCurrentLocation,
    required RequestCurrentLocation requestCurrentLocation,
    required OpenLocationSettings openLocationSettings,
    required CheckLocationAccess checkLocationAccess,
  }) : _saveSettings = saveSettings,
       _saveLastUpdated = saveLastUpdated,
       _clearCachedData = clearCachedData,
       _getAppVersion = getAppVersion,
       _getCurrentLocation = getCurrentLocation,
       _requestCurrentLocation = requestCurrentLocation,
       _openLocationSettings = openLocationSettings,
       _checkLocationAccess = checkLocationAccess,
       super(_initialState(getSettings, getLastUpdated));

  /// The saved values. When a location step is due at start-up, the state says
  /// so from the very first frame, so the home screen waits for it.
  static SettingsState _initialState(
    GetSettings getSettings,
    GetLastUpdated getLastUpdated,
  ) {
    final settings = getSettings().getOrElse(() => const AppSettings());
    final locationStepDue =
        !settings.hasAskedLocationOnFirstLaunch || settings.useCurrentLocation;
    return SettingsState(
      settings: settings,
      lastUpdated: getLastUpdated().getOrElse(() => null),
      locating: locationStepDue,
      startupPending: locationStepDue,
    );
  }

  void setTemperatureUnit(TemperatureUnit unit) =>
      _update(state.settings.copyWith(temperatureUnit: unit));

  void setWindSpeedUnit(WindSpeedUnit unit) =>
      _update(state.settings.copyWith(windSpeedUnit: unit));

  void setLanguage(AppLanguage language) =>
      _update(state.settings.copyWith(language: language));

  void setWeatherAlerts(bool value) =>
      _update(state.settings.copyWith(weatherAlertsEnabled: value));

  void setSoundsInBackground(bool value) =>
      _update(state.settings.copyWith(soundsInBackground: value));

  void setSounds(bool value) =>
      _update(state.settings.copyWith(soundsEnabled: value));

  void setCardEffects(bool value) =>
      _update(state.settings.copyWith(cardEffectsEnabled: value));

  /// Shows the new choice straight away, then saves it. If saving fails the
  /// choice still works until the app is closed.
  Future<void> _update(AppSettings next) async {
    if (next == state.settings) return;
    emit(state.copyWith(settings: next));
    await _saveSettings(next);
  }

  // ---------------------------------------------------------------- location

  Future<void>? _startup;

  /// The start-up location step. Call it once, after the first frame. Safe to
  /// call again: it runs only once.
  ///
  /// - First launch: asks for the permission (once, ever). Allowed: the switch
  ///   turns on and the weather of the phone's position loads. Anything else:
  ///   the switch stays off and the selected city (Benghazi at first) loads.
  /// - Later launches with the switch on: reads the position, and falls back to
  ///   the selected city when that fails.
  /// - Later launches with the switch off: nothing to do.
  Future<void> resolveLocationOnStartup() => _startup ??= _resolveStartup();

  Future<void> _resolveStartup() async {
    if (!state.startupPending) return;
    try {
      if (!state.settings.hasAskedLocationOnFirstLaunch) {
        await _firstLaunchLocation();
      } else {
        await _startupLocation();
      }
    } catch (_) {
      // Whatever went wrong, the app opens on the selected city.
    } finally {
      if (!isClosed) {
        emit(state.copyWith(locating: false, startupPending: false));
      }
    }
  }

  Future<void> _firstLaunchLocation() async {
    // Saved BEFORE asking: even if the app is closed while the system dialog is
    // open, the user is never asked on its own again.
    await _update(state.settings.copyWith(hasAskedLocationOnFirstLaunch: true));

    final result = await _requestCurrentLocation();
    final location = result.location;
    if (isClosed || location == null) return; // stays off; selected city loads

    final next = state.settings.copyWith(useCurrentLocation: true);
    emit(state.copyWith(settings: next, deviceLocation: location));
    await _saveSettings(next);
  }

  Future<void> _startupLocation() async {
    if (!state.settings.useCurrentLocation) return;

    // Never shows a permission dialog: the user was already asked.
    final result = await _getCurrentLocation();
    if (isClosed) return;

    final location = result.location;
    if (location != null) {
      emit(state.copyWith(deviceLocation: location));
      return;
    }
    // The permission was taken away in the phone's settings: show that the
    // switch is off. A timeout or GPS switched off is temporary, so the switch
    // stays on and the selected city is used this time.
    if (result.access == LocationAccess.denied ||
        result.access == LocationAccess.deniedForever) {
      await _update(state.settings.copyWith(useCurrentLocation: false));
    }
  }

  /// The user turned "Use current location" ON. Checks the services and the
  /// permission (asking when the system allows it) and reads the position. The
  /// switch only turns on when that worked; otherwise nothing changes and the
  /// answer says why, so the screen can tell the user.
  Future<LocationAccess> enableCurrentLocation() async {
    if (state.locating) return LocationAccess.failed;
    emit(state.copyWith(locating: true));

    final result = await _requestCurrentLocation();
    if (isClosed) return result.access;

    final location = result.location;
    if (location == null) {
      emit(state.copyWith(locating: false));
      return result.access;
    }

    // One emit, so the home screen sees the switch and the position together.
    final next = state.settings.copyWith(useCurrentLocation: true);
    emit(
      state.copyWith(settings: next, deviceLocation: location, locating: false),
    );
    await _saveSettings(next);
    return LocationAccess.granted;
  }

  /// The app came back to the foreground. If "Use current location" is on but
  /// the permission was taken away in the phone's settings meanwhile, the
  /// switch goes off and the app returns to the selected city. Shows no dialog
  /// and does not read the position. Location services being off is temporary,
  /// so the switch stays on then.
  Future<void> recheckLocationPermission() async {
    if (!state.settings.useCurrentLocation || state.locating) return;
    if (state.startupPending) return;

    final access = await _checkLocationAccess();
    if (isClosed) return;
    // The user may have changed the switch while the check ran.
    if (!state.settings.useCurrentLocation || state.locating) return;

    if (access == LocationAccess.denied ||
        access == LocationAccess.deniedForever) {
      await disableCurrentLocation();
    }
  }

  /// The user turned "Use current location" OFF, or picked a city by hand. The
  /// app goes back to the selected city.
  Future<void> disableCurrentLocation() async {
    if (!state.settings.useCurrentLocation) return;
    final next = state.settings.copyWith(useCurrentLocation: false);
    emit(state.copyWith(settings: next, clearDeviceLocation: true));
    await _saveSettings(next);
  }

  /// Opens this app's page in the phone's settings (for a permission that was
  /// denied for good).
  Future<bool> openAppSettings() => _openLocationSettings();

  // ------------------------------------------------------------------- cache

  /// The weather was loaded at [time]. Calling it again with the same time
  /// does nothing (no rebuild, no write).
  Future<void> markUpdated(DateTime time) async {
    if (time == state.lastUpdated) return;
    emit(state.copyWith(lastUpdated: time));
    await _saveLastUpdated(time);
  }

  /// Removes the weather saved on the phone. Cities, notifications and
  /// settings stay.
  Future<void> clearCache() async {
    await _clearCachedData();
    if (isClosed) return;
    emit(state.copyWith(clearLastUpdated: true));
  }

  /// Reads the version from `pubspec.yaml`. Keeps [SettingsState.fallbackVersion]
  /// if it cannot be read.
  Future<void> loadAppVersion() async {
    final result = await _getAppVersion();
    if (isClosed) return;
    result.fold(
      (_) {},
      (version) => emit(state.copyWith(appVersion: version)),
    );
  }
}
