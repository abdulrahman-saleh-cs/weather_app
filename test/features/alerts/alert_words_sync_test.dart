import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/alerts/domain/entities/entities.dart';
import 'package:weather_app/features/alerts/presentation/mappers/alert_texts.dart'
    as app;
import 'package:weather_app/l10n/app_localizations.dart';

import '../../../tool/alert_words.dart' as push;

void main() {
  test('push text matches app text', () {
    for (final lang in ['en', 'ar']) {
      final appL = lookupAppLocalizations(Locale(lang));
      final pushL = push.ArbStrings.load(lang);
      for (final type in AlertType.values) {
        for (final severity in AlertSeverity.values) {
          for (final extra in [-5.0, 5.0]) {
            final a = AlertEntity(
              type: type,
              severity: severity,
              start: DateTime.utc(2026, 1, 1, 10),
              end: DateTime.utc(2026, 1, 1, 12),
              peak: 20,
              extra: extra,
              values: const [],
              stripStart: DateTime.utc(2026, 1, 1, 10),
            );
            final x = app.alertTextFor(appL, a);
            final y = push.alertTextFor(pushL, a);
            expect(
              [y.title, y.detail, y.tip],
              [x.title, x.detail, x.tip],
              reason: '$lang $type $severity $extra',
            );
          }
        }
      }
    }
  });
}
