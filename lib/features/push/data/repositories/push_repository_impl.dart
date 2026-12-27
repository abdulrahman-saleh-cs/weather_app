import 'package:flutter/foundation.dart';
import 'package:weather_app/features/push/domain/domain.dart';

import '../data_sources/push_remote_data_source.dart';

class PushRepositoryImpl implements PushRepository {
  final PushRemoteDataSource remote;

  PushRepositoryImpl({required this.remote});

  void _log(String message) {
    if (kDebugMode) debugPrint('[push] $message');
  }

  @override
  Future<bool> start() async {
    try {
      final started = await remote.start();
      _log('started: $started');
      return started;
    } catch (e) {
      _log('start failed: $e');
      return false; // Firebase did not start: the app works without push.
    }
  }

  @override
  Future<PushPermission> permission() async {
    try {
      final result = await remote.permission();
      _log('permission: $result');
      return result;
    } catch (e) {
      _log('permission failed: $e');
      return PushPermission.notAsked;
    }
  }

  @override
  Future<PushPermission> requestPermission() async {
    try {
      final result = await remote.requestPermission();
      _log('permission after asking: $result');
      return result;
    } catch (e) {
      _log('asking permission failed: $e');
      return PushPermission.denied;
    }
  }

  @override
  Future<bool> register(PushRegistration registration) async {
    try {
      _log('registering...');
      await remote.register(registration);
      _log('registered');
      return true;
    } catch (e) {
      _log('register failed: $e');
      return false;
    }
  }

  @override
  Future<void> disable() async {
    try {
      await remote.disable();
      _log('disabled');
    } catch (e) {
      // Not saved: it is tried again at the next change.
      _log('disable failed: $e');
    }
  }

  @override
  Stream<String> get tokenRefreshes => remote.tokenRefreshes;

  @override
  Stream<PushMessage> get foregroundMessages => remote.foregroundMessages;

  @override
  Stream<void> get opened => remote.opened;

  @override
  Future<bool> launchedFromNotification() async {
    try {
      return await remote.launchedFromNotification();
    } catch (e) {
      _log('launch check failed: $e');
      return false;
    }
  }
}