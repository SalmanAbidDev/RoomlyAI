@Tags(['golden'])
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:roomly_ai/main.dart';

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

Future<void> _loadFonts() async {
  const families = {
    'Caprasimo': ['assets/fonts/Caprasimo-Regular.ttf'],
    'Figtree': [
      'assets/fonts/Figtree-Regular.ttf',
      'assets/fonts/Figtree-SemiBold.ttf',
      'assets/fonts/Figtree-Bold.ttf',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }

  // flutter_test does not wire up the icon font, so icons would capture as
  // tofu even though they render fine on device.
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

void main() {
  setUpAll(_loadFonts);

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!;
    view.devicePixelRatio = 2.0;
    view.physicalSize = const ui.Size(780, 1688);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  for (final (route, dark) in _captures) {
    final name = route == '/' ? 'splash' : route.substring(1);
    final suffix = dark ? '_dark' : '';

    testWidgets('golden $name$suffix', (tester) async {
      await tester.pumpWidget(
        RoomlyApp(initialRoute: route, startDark: dark),
      );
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
        matchesGoldenFile('goldens/$name$suffix.png'),
      );
    });
  }
}
