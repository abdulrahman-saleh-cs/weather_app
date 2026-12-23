import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/l10n/l10n.dart';
import 'package:weather_app/features/cities/presentation/manager/place_labels_state.dart';

void main() {
  test('removes the vowel marks from a name', () {
    expect(withoutTashkeel('طَرَابُلُس'), 'طرابلس');
    expect(withoutTashkeel('مُحَمَّدِيَّةٌ'), 'محمدية');
  });

  test('keeps the letters, with their hamza and madda', () {
    // The last one writes the hamza as its own mark after the alef.
    for (final name in ['أبها', 'إربد', 'آسفي', 'مؤتة', 'ا\u0654بها', 'Rome']) {
      expect(withoutTashkeel(name), name);
    }
  });

  test('a shown name has no marks, while the saved one stays the key', () {
    const saved = 'بَنْغَازِي';

    expect(const PlaceLabelsState().nameOf(saved), 'بنغازي');
    expect(
      const PlaceLabelsState(
        byName: {saved: PlaceLabel(name: 'طَرَابُلُس', subtitle: '')},
      ).nameOf(saved),
      'طرابلس',
    );
  });
}
