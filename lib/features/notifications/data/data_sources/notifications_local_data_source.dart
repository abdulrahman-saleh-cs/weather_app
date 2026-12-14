import 'dart:convert';
import 'package:weather_app/core/databases/cache/cache_helper.dart';
import '../models/models.dart';

abstract class NotificationsLocalDataSource {
  List<NotificationModel> getNotifications();
  Future<void> saveNotifications(List<NotificationModel> items);
}

class NotificationsLocalDataSourceImpl implements NotificationsLocalDataSource {
  final CacheHelper cache;

  NotificationsLocalDataSourceImpl({required this.cache});

  static const _key = 'notifications';

  @override
  List<NotificationModel> getNotifications() {
    final raw = cache.getString(key: _key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    final items = <NotificationModel>[];
    for (final e in list) {
      try {
        items.add(NotificationModel.fromJson(e as Map<String, dynamic>));
      } catch (_) {
        // One damaged entry must not throw away the whole history.
      }
    }
    return items;
  }

  @override
  Future<void> saveNotifications(List<NotificationModel> items) async {
    await cache.saveData(
      key: _key,
      value: jsonEncode([for (final n in items) n.toJson()]),
    );
  }
}
