import 'package:dartz/dartz.dart' show Either;
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/core.dart';
import 'package:weather_app/features/weather/data/data.dart';
import 'package:weather_app/features/weather/domain/domain.dart';

import '../../../fixtures/weather_fixture.dart';

class _Network implements NetworkInfo {
  _Network(this.online);

  final bool online;

  @override
  Future<bool> get isConnected async => online;
}

class _Remote implements WeatherRemoteDataSource {
  _Remote({this.error});

  final Object? error;

  @override
  Future<Map<String, dynamic>> getWeatherJson({
    required double lat,
    required double lon,
  }) async {
    if (error != null) throw error!;
    return weatherJson();
  }

  @override
  Future<WeatherModel> getWeather({
    required double lat,
    required double lon,
    required String cityName,
  }) => throw UnimplementedError();
}

class _Local implements WeatherLocalDataSource {
  _Local({this.snapshot, this.broken = false});

  final WeatherSnapshot? snapshot;
  final bool broken;
  int saves = 0;

  @override
  Future<void> save({
    required double lat,
    required double lon,
    required Map<String, dynamic> json,
  }) async {
    if (broken) throw StateError('disk');
    saves++;
  }

  @override
  Future<WeatherSnapshot?> read({
    required double lat,
    required double lon,
  }) async {
    if (broken) throw StateError('disk');
    return snapshot;
  }

  @override
  Future<void> clear() async {}
}

final _savedAt = DateTime(2026, 12, 1, 6);

WeatherSnapshot _snapshot() =>
    WeatherSnapshot(json: weatherJson(), savedAt: _savedAt);

ServerException _serverError() => BadResponseException(
  ErrorModel(status: 400, errorMessage: 'Latitude out of range'),
);

Future<Either<Failure, WeatherEntity>> _load({
  required _Local local,
  bool online = true,
  Object? error,
}) => WeatherRepositoryImpl(
  remoteDataSource: _Remote(error: error),
  localDataSource: local,
  networkInfo: _Network(online),
).getWeather(lat: 32.9, lon: 13.2, cityName: 'Tripoli');

void main() {
  test('fresh weather is returned and saved', () async {
    final local = _Local(snapshot: _snapshot());

    final result = await _load(local: local);

    expect(result.fold((_) => null, (w) => w)!.savedAt, isNull);
    expect(local.saves, 1);
  });

  test('a failed save does not hide fresh weather', () async {
    final result = await _load(local: _Local(broken: true));

    expect(result.isRight(), isTrue);
  });

  test('every kind of failure falls back to the saved copy', () async {
    final results = [
      await _load(local: _Local(snapshot: _snapshot()), online: false),
      await _load(
        local: _Local(snapshot: _snapshot()),
        error: _serverError(),
      ),
      await _load(
        local: _Local(snapshot: _snapshot()),
        error: const FormatException('unexpected'),
      ),
    ];

    for (final result in results) {
      expect(result.fold((_) => null, (w) => w)!.savedAt, _savedAt);
    }
  });

  test('without a saved copy, the real failure is returned', () async {
    Future<void> expectFailure(
      Future<Either<Failure, WeatherEntity>> load,
      Failure failure,
    ) async {
      final result = await load;
      expect(result.fold((f) => f, (_) => null), failure);
    }

    await expectFailure(
      _load(local: _Local(), online: false),
      const Failure(errMessage: 'No internet connection', code: '0'),
    );
    await expectFailure(
      _load(local: _Local(), error: _serverError()),
      const Failure(errMessage: 'Latitude out of range', code: '400'),
    );
    // A saved copy that cannot be read counts as none.
    await expectFailure(
      _load(local: _Local(broken: true), error: _serverError()),
      const Failure(errMessage: 'Latitude out of range', code: '400'),
    );
  });
}
