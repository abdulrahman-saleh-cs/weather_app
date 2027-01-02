import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import 'package:weather_app/features/notifications/domain/domain.dart';
import '../data_sources/data_sources.dart';
import '../models/models.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationsLocalDataSource localDataSource;

  NotificationRepositoryImpl({required this.localDataSource});

  static const _cacheFailure = Failure(type: FailureType.unexpected,
    errMessage: 'Could not access saved notifications',
    code: 'cache',
  );

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications() async {
    try {
      return Right(localDataSource.getNotifications());
    } catch (_) {
      return const Left(_cacheFailure);
    }
  }

  @override
  Future<Either<Failure, Unit>> saveNotifications(
    List<NotificationEntity> items,
  ) async {
    try {
      await localDataSource.saveNotifications([
        for (final n in items) NotificationModel.fromEntity(n),
      ]);
      return const Right(unit);
    } catch (_) {
      return const Left(_cacheFailure);
    }
  }
}
