import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/alerts/alerts.dart';
import 'package:weather_app/features/settings/settings.dart';
import '../../../manager/manager.dart';

/// Keeps the screen fresh without pull-to-refresh: when the app comes back to
/// the foreground, and every few minutes while it stays open, it reloads the
/// weather and alerts if they are older than [maxAge].
class AutoRefresh extends StatefulWidget {
  const AutoRefresh({
    super.key,
    required this.child,
    this.maxAge = const Duration(minutes: 15),
    this.checkEvery = const Duration(minutes: 5),
  });

  final Widget child;
  final Duration maxAge;
  final Duration checkEvery;

  @override
  State<AutoRefresh> createState() => _AutoRefreshState();
}

class _AutoRefreshState extends State<AutoRefresh> with WidgetsBindingObserver {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(widget.checkEvery, (_) => _refreshIfStale());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // The location permission may have been changed in the phone's settings.
    context.read<SettingsCubit>().recheckLocationPermission();
    _refreshIfStale();
  }

  void _refreshIfStale() {
    if (!mounted) return;
    context.read<WeatherCubit>().refreshIfStale(widget.maxAge);
    context.read<AlertsCubit>().refreshIfStale(widget.maxAge);
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
