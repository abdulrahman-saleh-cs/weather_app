import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/errors/errors.dart';

void main() {
  ErrorModel parse(Object? data) => ErrorModel.fromResponse(
    data,
    status: 400,
    fallbackMessage: 'Server error',
  );

  test("reads Open-Meteo's reason and takes the given status", () {
    final model = parse({'error': true, 'reason': 'Latitude out of range'});

    expect(model.errorMessage, 'Latitude out of range');
    expect(model.status, 400);
  });

  test('uses the fallback when there is no usable reason', () {
    final bodies = <Object?>[
      null,
      '',
      '<html>Bad gateway</html>',
      <dynamic>[],
      <String, dynamic>{},
      {'error': true},
      {'error': true, 'reason': null},
      {'error': true, 'reason': '  '},
      {'error': true, 'reason': 42},
    ];

    for (final body in bodies) {
      expect(parse(body).errorMessage, 'Server error', reason: '$body');
    }
  });
}
