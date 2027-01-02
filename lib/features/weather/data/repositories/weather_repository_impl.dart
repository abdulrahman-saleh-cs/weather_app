import 'package:dartz/dartz.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/weather/domain/domain.dart';
import '../data_sources/data_sources.dart';
import '../models/models.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource remoteDataSource;
  final WeatherLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  WeatherRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, WeatherEntity>> getWeather({
    required double lat,
    required double lon,
    required String cityName,
  }) async {
    if (!await networkInfo.isConnected) {
      return await _saved(lat, lon, cityName) ??
          const Left<Failure, WeatherEntity>(
            Failure(type: FailureType.noInternet,errMessage: 'No internet connection', code: '0'),
          );
    }
    try {
      final json = await remoteDataSource.getWeatherJson(lat: lat, lon: lon);
      final weather = WeatherModel.fromJson(json, cityName);
      await _remember(lat, lon, json);
      return Right(weather);
    } on ServerException catch (e) {
      return await _saved(lat, lon, cityName) ??
          Left<Failure, WeatherEntity>(
            Failure(type: e.errorModel.type,
              errMessage: e.errorModel.errorMessage,
              code: e.errorModel.status.toString(),
            ),
          );
    } catch (e) {
      return await _saved(lat, lon, cityName) ??
          const Left<Failure, WeatherEntity>(
            Failure(type: FailureType.unexpected,errMessage: 'An unexpected error occurred', code: '500'),
          );
    }
  }

  /// Saving is a bonus: if it fails, the fresh weather is still shown.
  Future<void> _remember(
    double lat,
    double lon,
    Map<String, dynamic> json,
  ) async {
    try {
      await localDataSource.save(lat: lat, lon: lon, json: json);
    } catch (_) {}
  }

  /// The saved copy of this place, only when it is from today. Null when there
  /// is none, so the caller shows the real error.
  Future<Either<Failure, WeatherEntity>?> _saved(
    double lat,
    double lon,
    String cityName,
  ) async {
    try {
      final snapshot = await localDataSource.read(lat: lat, lon: lon);
      if (snapshot == null) return null;
      return Right(
        WeatherModel.fromJson(
          snapshot.json,
          cityName,
          savedAt: snapshot.savedAt,
        ),
      );
    } catch (_) {
      return null;
    }
  }
}
