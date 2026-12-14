import 'package:equatable/equatable.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';

class NotificationsState extends Equatable {
  const NotificationsState({this.items = const [], this.loaded = false});

  /// Newest first.
  final List<NotificationEntity> items;

  /// The saved notifications have been read from the phone.
  final bool loaded;

  /// Not seen yet: the number on the bell.
  int get unseenCount => items.where((n) => !n.seen).length;

  /// Not tapped yet: highlighted in the list.
  int get unreadCount => items.where((n) => !n.read).length;

  NotificationsState copyWith({List<NotificationEntity>? items, bool? loaded}) =>
      NotificationsState(
        items: items ?? this.items,
        loaded: loaded ?? this.loaded,
      );

  @override
  List<Object?> get props => [items, loaded];
}
