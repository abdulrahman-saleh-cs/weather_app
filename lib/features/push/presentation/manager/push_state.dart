import 'package:equatable/equatable.dart';
import 'package:weather_app/features/push/domain/domain.dart';

class PushState extends Equatable {
  const PushState({
    this.permission = PushPermission.unknown,
    this.incoming,
    this.openRequested = false,
  });

  final PushPermission permission;

  /// The last push that arrived while the app was open.
  final PushMessage? incoming;

  /// The user tapped a push (or its banner): the Notifications screen should
  /// open. The screen that opens it calls `consumeOpenRequest`.
  final bool openRequested;

  PushState copyWith({
    PushPermission? permission,
    PushMessage? incoming,
    bool? openRequested,
  }) => PushState(
    permission: permission ?? this.permission,
    incoming: incoming ?? this.incoming,
    openRequested: openRequested ?? this.openRequested,
  );

  @override
  List<Object?> get props => [permission, incoming, openRequested];
}
