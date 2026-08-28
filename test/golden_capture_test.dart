@Tags(['golden'])
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:roomly_ai/main.dart';

import 'support/app_fonts.dart';

/// Renders screens at handset size with the real Organic fonts and the real
/// photography, so the PNGs under `test/goldens/` show what ships.
///
/// Regenerate with: `flutter test --update-goldens test/golden_capture_test.dart`
const _captures = <(String route, bool dark)>[
  ('/', false),
  ('/onboard', false),
  ('/auth', false),
  ('/home', false),
  ('/home_load', false),
  ('/create', false),
  ('/camera', false),
  ('/preview', false),
  ('/room', false),
  ('/furniture', false),
  ('/decor', false),
  ('/style', false),
  ('/colors', false),
  ('/prefs', false),
  ('/advanced', false),
  ('/placement', false),
  ('/review', false),
  ('/generating', false),
  ('/result', false),
  ('/editmode', false),
  ('/addobj', false),
  ('/removeobj', false),
  ('/replaceobj', false),
  ('/designs', false),
  ('/details', false),
  ('/favorites', false),
  ('/inspiration', false),
  ('/profile', false),
  ('/subscription', false),
  ('/credits', false),
  ('/settings', false),
  ('/help', false),
  ('/empty_designs', false),
  ('/empty_favs', false),
  ('/err_gen', false),
  ('/err_photo', false),
  ('/err_net', false),
  ('/err_credits', false),
  ('/perm_camera', false),
  // Dark-mode spot checks from the flow board.
  ('/home', true),
  ('/result', true),
  ('/settings', true),
];

/// The three screens that own their own bottom inset — no tab bar, no sticky
/// footer. Captured again with a three-button navigation bar, because that is
/// where content used to slide underneath the system chrome.
const _navBarCaptures = <String>['/', '/onboard', '/auth'];

const _threeButtonNav = FakeViewPadding(top: 48, bottom: 96); // physical px

void main() {
  setUpAll(loadAppFonts);

  void useHandset({FakeViewPadding? padding}) {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!;
    view.devicePixelRatio = 2.0;
    view.physicalSize = const ui.Size(780, 1688);
    if (padding != null) {
      view.padding = padding;
      view.viewPadding = padding;
    }
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
      view.resetPadding();
      view.resetViewPadding();
    });
  }

  Future<void> capture(
    WidgetTester tester,
    String route,
    bool dark,
    String file,
  ) async {
    await tester.pumpWidget(RoomlyApp(initialRoute: route, startDark: dark));
    await tester.pump(const Duration(milliseconds: 400));

    // Decode the real photography before capturing.
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        final image = element.widget as Image;
        await precacheImage(image.image, element);
      }
    });
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$file.png'),
    );
  }

  for (final (route, dark) in _captures) {
    final name = route == '/' ? 'splash' : route.substring(1);
    final suffix = dark ? '_dark' : '';

    testWidgets('golden $name$suffix', (tester) async {
      useHandset();
      await capture(tester, route, dark, '$name$suffix');
    });
  }

  for (final route in _navBarCaptures) {
    final name = route == '/' ? 'splash' : route.substring(1);

    testWidgets('golden $name · three-button nav', (tester) async {
      useHandset(padding: _threeButtonNav);
      await capture(tester, route, false, '${name}_navbar');
    });
  }
}
