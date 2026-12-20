import '../entities/entities.dart';
import '../repositories/repositories.dart';

class CheckLocationAccess {
  final LocationRepository repository;

  CheckLocationAccess({required this.repository});

  Future<LocationAccess> call() => repository.checkAccess();
}
