import 'package:weather_app/core/databases/cache/cache_helper.dart';

import 'package:weather_app/features/tour/domain/repositories/tour_repository.dart';

class TourRepositoryImpl implements TourRepository {
  TourRepositoryImpl(this._cache);

  final CacheHelper _cache;
  static const _key = 'home_tour_seen';

  @override
  bool get seen => _cache.getData(key: _key) == true;

  @override
  Future<void> markSeen() async {
    await _cache.saveData(key: _key, value: true);
  }
}
