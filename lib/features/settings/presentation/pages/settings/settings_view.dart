import 'package:weather_app/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/platform/platform.dart';
import 'package:weather_app/core/sky/sky.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import 'package:weather_app/features/location/location.dart';
import 'package:weather_app/features/notifications/notifications.dart';
import 'package:weather_app/features/weather/weather.dart';
import '../../manager/manager.dart';
import 'widgets/widgets.dart';

/// Units, language, location, cache, notifications and "About". This file only
/// puts the pieces together; each piece lives in `widgets/`.
class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  /// Opens the screen using the cubits of the calling screen. The weather and
  /// alerts are reloaded after the cache is cleared; the notifications cubit is
  /// for the "Open notifications" row.
  static Future<void> open(BuildContext context) {
    final weather = context.read<WeatherCubit>();
    final alerts = context.read<AlertsCubit>();
    final notifications = context.read<NotificationsCubit>();
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: weather),
            BlocProvider.value(value: alerts),
            BlocProvider.value(value: notifications),
          ],
          child: const SettingsView(),
        ),
      ),
    );
  }

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsCubit>().loadAppVersion();
  }

  Future<void> _confirmClear() async {
    final confirmed = await showClearCacheDialog(context);
    if (confirmed != true || !mounted) return;
    await context.read<SettingsCubit>().clearCache();
    if (!mounted) return;
    // Load fresh weather now. Offline, the screen simply keeps what it shows.
    context.read<AlertsCubit>().refresh();
    context.read<WeatherCubit>().refresh();
  }

  /// The switch was tapped. Turning it off is immediate; turning it on checks
  /// the permission first, and says why when it cannot be turned on.
  Future<void> _onLocationChanged(bool on) async {
    final cubit = context.read<SettingsCubit>();
    if (!on) {
      cubit.disableCurrentLocation();
      return;
    }
    final access = await cubit.enableCurrentLocation();
    if (!mounted) return;
    final l = context.l10n;
    switch (access) {
      case LocationAccess.granted:
        break; // the home screen is already loading the new weather
      case LocationAccess.deniedForever:
        final open = await showSettingsConfirmDialog(
          context,
          title: l.locationOffTitle,
          message: l.locationOffBody,
          cancelLabel: l.notNow,
          confirmLabel: l.openSettings,
        );
        if (open == true) await cubit.openAppSettings();
      case LocationAccess.denied:
        _say(l.locationDenied);
      case LocationAccess.serviceDisabled:
        _say(l.locationServicesOff);
      case LocationAccess.failed:
        _say(l.locationFailed);
    }
  }

  /// A short message: a small alert on iPhones, a snack bar on Android.
  void _say(String message) => showAdaptiveMessage(
    context,
    message,
    title: context.l10n.locationMessageTitle,
    snackBarColor: SettingsStyle.dialogFill,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const SkyBackground(scrim: SkyScrim.strong),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: SettingsStyle.maxContentWidth,
                ),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 10, 20, 16),
                      child: SettingsTopBar(),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                        children: [
                          const UnitsSection(),
                          const SizedBox(height: 20),
                          const EffectsSection(),
                          const SizedBox(height: 20),
                          const TourSection(),
                          const SizedBox(height: 20),
                          LocationSection(
                            onLocationChanged: _onLocationChanged,
                            onClearTap: _confirmClear,
                          ),
                          const SizedBox(height: 20),
                          NotificationsSection(
                            onOpenNotifications: () =>
                                NotificationsView.open(context),
                          ),
                          const SizedBox(height: 20),
                          const AboutSection(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
