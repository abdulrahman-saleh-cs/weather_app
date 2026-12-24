import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final GetNotifications _getNotifications;
  final SaveNotifications _saveNotifications;
  final SyncNotifications _syncNotifications;

  NotificationsCubit({
    required GetNotifications getNotifications,
    required SaveNotifications saveNotifications,
    required SyncNotifications syncNotifications,
  }) : _getNotifications = getNotifications,
       _saveNotifications = saveNotifications,
       _syncNotifications = syncNotifications,
       super(const NotificationsState());

  Future<void>? _loading;

  /// Shown under "New" during this visit to the list. On the next visit they
  /// are under "Earlier", read or not.
  final Set<String> freshIds = {};

  /// The list is being opened.
  Future<void> openList() {
    freshIds.clear();
    return markAllSeen();
  }

  /// Reads the saved notifications once. Safe to call as often as needed.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final result = await _getNotifications();
    if (isClosed) return;
    emit(
      NotificationsState(items: result.getOrElse(() => const []), loaded: true),
    );
  }

  /// The forecast of one city was (re)calculated: add what is new, update what
  /// is still going on, and mark what is over.
  Future<void> sync({
    required String cityName,
    required int utcOffsetSeconds,
    required List<AlertEntity> alerts,
  }) async {
    await load();
    await _apply(
      _syncNotifications(
        current: state.items,
        cityName: cityName,
        utcOffsetSeconds: utcOffsetSeconds,
        alerts: alerts,
        nowUtc: DateTime.now().toUtc(),
      ),
    );
  }

  /// The user opened the list: the bell number goes away.
  Future<void> markAllSeen() async {
    await load();
    if (state.unseenCount == 0) return;
    freshIds.addAll([
      for (final n in state.items)
        if (!n.seen) n.id,
    ]);
    await _apply([
      for (final n in state.items) n.seen ? n : n.copyWith(seen: true),
    ]);
  }

  /// The user tapped one notification.
  Future<void> markRead(String id) async {
    await load();
    await _apply([
      for (final n in state.items)
        n.id == id && !n.read ? n.copyWith(read: true, seen: true) : n,
    ]);
  }

  Future<void> markAllRead() async {
    await load();
    await _apply([
      for (final n in state.items)
        n.read && n.seen ? n : n.copyWith(read: true, seen: true),
    ]);
  }

  /// Shows the new list straight away, then saves it. If saving fails the list
  /// still works until the app is closed.
  Future<void> _apply(List<NotificationEntity> items) async {
    if (isClosed) return;
    final next = state.copyWith(items: items);
    if (next == state) return; // nothing changed: no rebuild, no write
    emit(next);
    await _saveNotifications(items);
  }
}
