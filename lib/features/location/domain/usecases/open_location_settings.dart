import '../repositories/repositories.dart';

class OpenLocationSettings {
  final LocationRepository repository;

  OpenLocationSettings({required this.repository});

  Future<bool> call() => repository.openAppSettings();
}
