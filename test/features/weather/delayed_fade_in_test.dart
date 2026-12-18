import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/presentation/pages/weather/widgets/skeleton_shimmer.dart';

void main() {
  testWidgets('DelayedFadeIn is invisible at first, then fades in', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: DelayedFadeIn(child: Text('loading'))),
    );
    double opacity() => tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    expect(opacity(), 0);

    // A load that finishes before the delay never shows it.
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacity(), 0);

    await tester.pump(const Duration(milliseconds: 200)); // past the delay
    expect(opacity(), 1);

    await tester.pump(const Duration(milliseconds: 400)); // let the fade finish
  });

  testWidgets('SkeletonBox draws with and without the shimmer around it', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            SkeletonBox(width: 40, height: 10),
            SkeletonShimmer(child: SkeletonBox(width: 40, height: 10)),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SkeletonBox), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox()); // stops the animation
  });
}
