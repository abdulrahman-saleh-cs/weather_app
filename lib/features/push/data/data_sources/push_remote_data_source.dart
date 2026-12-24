import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:weather_app/features/push/domain/domain.dart';

import 'local_alert_notifications.dart';

/// The only file that uses the Firebase packages.
abstract class PushRemoteDataSource {
  Future<bool> start();
  Future<PushPermission> permission();
  Future<PushPermission> requestPermission();
  Future<void> register(PushRegistration registration);
  Future<void> disable();
  Stream<String> get tokenRefreshes;
  Stream<PushMessage> get foregroundMessages;
  Stream<void> get opened;
  Future<bool> launchedFromNotification();
}

class PushRemoteDataSourceImpl implements PushRemoteDataSource {
  /// One record per phone, named by the phone's anonymous sign-in id. The
  /// Firestore rules only let a phone touch its own record.
  static const _collection = 'devices';

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  Future<bool> start() async {
    // Push is Android only for now (iPhone needs a paid Apple account).
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    await Firebase.initializeApp();
    await LocalAlertNotifications.init();
    FirebaseMessaging.onBackgroundMessage(showBackgroundAlert);
    return true;
  }

  /// Not a `switch` over every value on purpose: newer versions of the package
  /// add values (for example "denied permanently"), and any "no" means denied.
  PushPermission _map(AuthorizationStatus status) {
    if (status == AuthorizationStatus.authorized ||
        status == AuthorizationStatus.provisional) {
      return PushPermission.granted;
    }
    if (status == AuthorizationStatus.notDetermined) {
      return PushPermission.notAsked;
    }
    return PushPermission.denied;
  }

  @override
  Future<PushPermission> permission() async =>
      _map((await _messaging.getNotificationSettings()).authorizationStatus);

  @override
  Future<PushPermission> requestPermission() async =>
      _map((await _messaging.requestPermission()).authorizationStatus);

  @override
  Future<void> register(PushRegistration registration) async {
    final token = await _messaging.getToken();
    if (token == null) throw StateError('No push token yet');
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
    if (user == null) throw StateError('Could not sign in');

    // merge: the server keeps its own notes in this record (what it already
    // sent), and they must not be wiped.
    await FirebaseFirestore.instance.collection(_collection).doc(user.uid).set({
      'token': token,
      'language': registration.language,
      'temperatureUnit': registration.temperatureUnit,
      'windUnit': registration.windUnit,
      'enabled': true,
      'platform': 'android',
      'cities': [
        for (final c in registration.cities)
          {
            'name': c.name,
            'label': c.label,
            'lat': c.latitude,
            'lon': c.longitude,
          },
      ],
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> disable() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      // `update` (not `set`): when there is no record yet, nothing to turn off.
      await FirebaseFirestore.instance
          .collection(_collection)
          .doc(user.uid)
          .update({
            'enabled': false,
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } on FirebaseException {
      // No record: nothing to do.
    }
  }

  @override
  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;

  @override
  Stream<PushMessage> get foregroundMessages =>
      FirebaseMessaging.onMessage
          .where((message) {
            // Data-only alerts become real notifications, also while the app
            // is open. The others keep the in-app banner.
            if (message.notification != null) return true;
            LocalAlertNotifications.show(message.data);
            return false;
          })
          .map(_toMessage);

  @override
  Stream<void> get opened {
    final controller = StreamController<void>();
    final subscriptions = [
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        PushTap.data = message.data;
        controller.add(null);
      }),
      LocalAlertNotifications.taps.listen(controller.add),
    ];
    controller.onCancel = () async {
      for (final s in subscriptions) {
        await s.cancel();
      }
    };
    return controller.stream;
  }

  @override
  Future<bool> launchedFromNotification() async {
    final message = await _messaging.getInitialMessage();
    if (message != null) {
      PushTap.data = message.data;
      return true;
    }
    return LocalAlertNotifications.launchedApp();
  }

  PushMessage _toMessage(RemoteMessage message) => PushMessage(
    id: message.messageId ?? '${DateTime.now().microsecondsSinceEpoch}',
    title: message.notification?.title ?? '',
    body: message.notification?.body ?? '',
  );
}
