import '../entities/entities.dart';
import '../repositories/repositories.dart';

class GetCurrentLocation {
  final LocationRepository repository;

  GetCurrentLocation({required this.repository});

  Future<LocationResult> call() => repository.getCurrentLocation();
}
