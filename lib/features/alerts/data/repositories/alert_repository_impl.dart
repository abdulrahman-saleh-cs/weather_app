import 'package:dartz/dartz.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/alerts/domain/domain.dart';
import '../data_sources/data_sources.dart';

class AlertRepositoryImpl implements AlertRepository {
  final AlertsRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  AlertRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, AlertSources>> getSources({
    required double lat,
    required double lon,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        return Right(await remoteDataSource.getSources(lat: lat, lon: lon));
      } on ServerException catch (e) {
        return Left(
          Failure(type: e.errorModel.type,
            errMessage: e.errorModel.errorMessage,
            code: e.errorModel.status.toString(),
          ),
        );
      } catch (_) {
        return const Left(
          Failure(type: FailureType.unexpected,errMessage: 'An unexpected error occurred', code: '500'),
        );
      }
    } else {
      return const Left(
        Failure(type: FailureType.noInternet,errMessage: 'No internet connection', code: '0'),
      );
    }
  }
}
