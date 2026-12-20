import '../entities/entities.dart';
import '../repositories/repositories.dart';

class RequestCurrentLocation {
  final LocationRepository repository;

  RequestCurrentLocation({required this.repository});

  Future<LocationResult> call() => repository.requestCurrentLocation();
}
