import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/core/sky/sky.dart';
import 'package:weather_app/features/alerts/alerts.dart';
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
                          LocationSection(onClearTap: _confirmClear),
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
