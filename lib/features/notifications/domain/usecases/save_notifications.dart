import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../entities/entities.dart';
import '../repositories/repositories.dart';

class SaveNotifications {
  final NotificationRepository repository;

  SaveNotifications({required this.repository});

  Future<Either<Failure, Unit>> call(List<NotificationEntity> items) =>
      repository.saveNotifications(items);
}
