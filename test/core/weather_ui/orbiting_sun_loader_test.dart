import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/weather_ui/orbiting_sun_loader.dart';

Widget _loader({required bool disableAnimations}) => MediaQuery(
  data: MediaQueryData(disableAnimations: disableAnimations),
  child: const Center(child: OrbitingSunLoader()),
);

void main() {
  testWidgets('stands still when animations are disabled', (tester) async {
    await tester.pumpWidget(_loader(disableAnimations: true));

    expect(find.byType(OrbitingSunLoader), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
    // Would time out if the sun kept asking for new frames.
    await tester.pumpAndSettle();
  });

  testWidgets('follows the setting when it changes', (tester) async {
    await tester.pumpWidget(_loader(disableAnimations: false));
    expect(tester.hasRunningAnimations, isTrue);

    await tester.pumpWidget(_loader(disableAnimations: true));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);

    await tester.pumpWidget(_loader(disableAnimations: false));
    expect(tester.hasRunningAnimations, isTrue);
  });
}
