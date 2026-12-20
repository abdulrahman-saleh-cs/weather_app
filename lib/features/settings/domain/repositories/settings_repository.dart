import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../entities/entities.dart';

abstract class SettingsRepository {
  /// Reads straight from the phone, so the app can start with the right
  /// language and units on its very first frame.
  Either<Failure, AppSettings> getSettings();
  Future<Either<Failure, Unit>> saveSettings(AppSettings settings);

  /// When the weather was last loaded. `null` when it never was.
  Either<Failure, DateTime?> getLastUpdated();
  Future<Either<Failure, Unit>> saveLastUpdated(DateTime time);

  /// Removes the weather saved on the phone. Cities, notifications and
  /// settings stay.
  Future<Either<Failure, Unit>> clearCachedData();

  /// The version written in `pubspec.yaml`.
  Future<Either<Failure, String>> getAppVersion();
}
