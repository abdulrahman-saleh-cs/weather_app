import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/databases/api/api.dart';
import 'package:weather_app/core/errors/errors.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/di/service_locator.dart' as locator;

/// Answers every request with [_answer], so nothing goes on the network.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this._answer);

  final ResponseBody Function(RequestOptions options) _answer;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => _answer(options);

  @override
  void close({bool force = false}) {}
}

DioConsumer _consumer(ResponseBody Function(RequestOptions) answer) =>
    DioConsumer(dio: Dio()..httpClientAdapter = _FakeAdapter(answer));

/// Makes a request that is expected to fail, and returns what it threw.
Future<ServerException> _errorOf(DioConsumer consumer) async {
  try {
    await consumer.get('https://example.test/forecast');
  } on ServerException catch (e) {
    return e;
  }
  fail('Expected a ServerException');
}

DioConsumer _failingWith(DioExceptionType type) => _consumer(
  (options) => throw DioException(
    requestOptions: options,
    type: type,
    message: "Dio's own long description",
  ),
);

DioConsumer _answering(int status, String body, String contentType) =>
    _consumer(
      (_) => ResponseBody.fromString(
        body,
        status,
        headers: {
          Headers.contentTypeHeader: [contentType],
        },
      ),
    );

void main() {
  final english = lookupAppLocalizations(const Locale('en'));
  final arabic = lookupAppLocalizations(const Locale('ar'));

  test('the shared Dio has time limits', () {
    locator.setUp();
    addTearDown(locator.getIt.reset);

    final options = locator.getIt<Dio>().options;

    expect(options.connectTimeout, const Duration(seconds: 10));
    expect(options.receiveTimeout, const Duration(seconds: 15));
  });

  test('a timeout ends in the translated timeout message', () async {
    final cases = {
      DioExceptionType.connectionTimeout: isA<ConnectionTimeoutException>(),
      DioExceptionType.receiveTimeout: isA<ReceiveTimeoutException>(),
      DioExceptionType.sendTimeout: isA<SendTimeoutException>(),
    };

    for (final MapEntry(key: type, value: matcher) in cases.entries) {
      final error = await _errorOf(_failingWith(type));
      final message = error.errorModel.errorMessage;

      expect(error, matcher);
      expect(localizedError(english, error.errorModel.type, message), english.errorTimeout);
      expect(localizedError(arabic, error.errorModel.type, message), arabic.errorTimeout);
    }
  });

  test('a lost connection ends in the translated message', () async {
    final error = await _errorOf(
      _failingWith(DioExceptionType.connectionError),
    );

    expect(error, isA<ConnectionErrorException>());
    expect(
      localizedError(
        arabic,
        error.errorModel.type,
        error.errorModel.errorMessage,
      ),
      arabic.errorNoInternet,
    );
  });

  test("a bad request keeps Open-Meteo's reason and the HTTP status", () async {
    final error = await _errorOf(
      _answering(
        400,
        jsonEncode({'error': true, 'reason': 'Latitude out of range'}),
        Headers.jsonContentType,
      ),
    );

    expect(error, isA<BadResponseException>());
    expect(error.errorModel.status, 400);
    expect(error.errorModel.errorMessage, 'Latitude out of range');
  });

  test('a page that is not JSON is never shown to the user', () async {
    final error = await _errorOf(
      _answering(502, '<html>Bad gateway</html>', 'text/html'),
    );

    expect(error, isA<UnknownException>());
    expect(error.errorModel.status, 502);
    expect(error.errorModel.errorMessage, 'Server error');
  });
}
