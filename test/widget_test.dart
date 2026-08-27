import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:roomly_ai/main.dart';

void main() {
  // The design targets a 390×844 handset; the default 800×600 test surface
  // would report layouts no real device sees.
  setUp(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher
        .implicitView!;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('splash advances into onboarding', (tester) async {
    await tester.pumpWidget(const RoomlyApp());

    expect(find.text('Transform your space with AI.'), findsOneWidget);

    // Tapping the splash skips ahead of the 2.4s auto-advance.
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();

    expect(find.text('Imagine your perfect room.'), findsOneWidget);
  });

  testWidgets('onboarding runs to the sign-in screen', (tester) async {
    await tester.pumpWidget(const RoomlyApp());
    await tester.tap(find.byType(GestureDetector).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Design it your way.'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Watch AI transform your space.'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome in.'), findsOneWidget);
  });
}
