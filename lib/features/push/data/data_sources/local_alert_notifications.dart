import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Color;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:weather_app/features/push/domain/domain.dart';

/// Draws the push alerts ourselves, so each alert is its own notification.
///
/// The server sends a data-only message per alert:
/// `title, body, type, severity, city, start` (all text).
class LocalAlertNotifications {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static final _taps = StreamController<void>.broadcast();
  static Future<void>? _ready;

  static Stream<void> get taps => _taps.stream;

  static Future<void> init() => _ready ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_stat_weather'),
    ),
    onDidReceiveNotificationResponse: (response) {
      _remember(response.payload);
      _taps.add(null);
    },
  );

  static void _remember(String? payload) {
    if (payload == null || payload.isEmpty) return;
    PushTap.data = jsonDecode(payload) as Map<String, dynamic>;
  }

  /// Whether a tap on one of our notifications started the app.
  static Future<bool> launchedApp() async {
    await init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return false;
    _remember(details!.notificationResponse?.payload);
    return true;
  }

  static Future<void> show(Map<String, dynamic> data) async {
    final title = data['title'] as String?;
    if (title == null) return;
    await init();

    final body = data['body'] as String? ?? '';
    final severity = data['severity'] as String? ?? 'notice';
    final severe = severity == 'severe';
    // The same alert sent twice replaces itself; different alerts never do.
    final key = '${data['type']}|${data['city']}|${data['start']}';

    await _plugin.show(
      id: key.hashCode & 0x7fffffff,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          severe ? 'severe_alerts' : 'daily_forecast',
          severe ? 'Severe weather alerts' : 'Weather forecast',
          importance: severe ? Importance.max : Importance.defaultImportance,
          priority: severe ? Priority.max : Priority.defaultPriority,
          icon: 'ic_stat_weather',
          color: Color(switch (severity) {
            'severe' => 0xFFE5484D,
            'caution' => 0xFFF5A524,
            _ => 0xFF4C8DFF,
          }),
          styleInformation: BigTextStyleInformation(body),
          // A group of its own, so Android does not bundle the alerts.
          groupKey: 'alert.$key',
        ),
      ),
      payload: jsonEncode(data),
    );
  }
}

/// Runs when a data message arrives while the app is closed or in the
/// background.
@pragma('vm:entry-point')
Future<void> showBackgroundAlert(RemoteMessage message) async {
  // A message with its own notification is already shown by Android.
  if (message.notification != null) return;
  await LocalAlertNotifications.show(message.data);
}
