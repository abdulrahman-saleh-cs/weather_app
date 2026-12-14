import 'package:dartz/dartz.dart';
import 'package:weather_app/core/errors/errors.dart';
import '../entities/entities.dart';
import '../repositories/repositories.dart';

class GetNotifications {
  final NotificationRepository repository;

  GetNotifications({required this.repository});

  Future<Either<Failure, List<NotificationEntity>>> call() =>
      repository.getNotifications();
}
