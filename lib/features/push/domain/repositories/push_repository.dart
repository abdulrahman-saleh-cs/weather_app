import '../entities/push_entities.dart';

abstract class PushRepository {
  /// Starts push support. `false` when this phone cannot get pushes (not
  /// Android, or Firebase did not start). Never throws.
  Future<bool> start();

  /// The permission as it is now, without asking.
  Future<PushPermission> permission();

  /// Shows the system question (once; after a "no" nothing is shown).
  Future<PushPermission> requestPermission();

  /// Saves this phone's token, language and cities for the server. `false` when
  /// it could not be saved. Never throws.
  Future<bool> register(PushRegistration registration);

  /// Tells the server to stop sending to this phone. Never throws.
  Future<void> disable();

  Stream<String> get tokenRefreshes;

  /// Pushes that arrive while the app is open.
  Stream<PushMessage> get foregroundMessages;

  /// The user tapped a push while the app was in the background.
  Stream<void> get opened;

  /// The app was started by tapping a push.
  Future<bool> launchedFromNotification();
}
