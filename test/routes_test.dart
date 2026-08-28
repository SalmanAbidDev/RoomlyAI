import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:roomly_ai/main.dart';

import 'support/app_fonts.dart';

/// Every screen in the flow board, in board order.
const _routes = <String>[
  '/', '/onboard', '/auth', '/home', '/home_load',
  '/create', '/perm_camera', '/camera', '/preview', '/room',
  '/furniture', '/decor', '/style', '/colors', '/prefs',
  '/advanced', '/placement', '/review', '/generating', '/result',
  '/editmode', '/addobj', '/removeobj', '/replaceobj',
  '/designs', '/details', '/favorites', '/inspiration',
  '/profile', '/subscription', '/credits', '/settings', '/help',
  '/empty_designs', '/empty_favs',
  '/err_gen', '/err_photo', '/err_net', '/err_credits',
];

/// Handsets we lay out against. The three-button bar is the tall one — 48dp of
/// system chrome that content must not slide under.
const _gestureNav = FakeViewPadding(top: 47, bottom: 34);
const _threeButtonNav = FakeViewPadding(top: 24, bottom: 48);

const _screenHeight = 844.0;

void _useHandset(FakeViewPadding padding) {
  final view = TestWidgetsFlutterBinding.instance.platformDispatcher
      .implicitView!;
  view.devicePixelRatio = 1.0;
  view.physicalSize = const Size(390, _screenHeight);
  view.padding = padding;
  view.viewPadding = padding;
  addTearDown(() {
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
    view.resetPadding();
    view.resetViewPadding();
  });
}

void main() {
  // Real font metrics, or the sweep measures text that never ships.
  setUpAll(loadAppFonts);

  final errors = <String>[];

  void captureErrors() {
    errors.clear();
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) => errors.add(details.exceptionAsString());
    addTearDown(() => FlutterError.onError = previousOnError);
  }

  group('lays out cleanly', () {
    for (final (label, padding) in const [
      ('gesture nav', _gestureNav),
      ('three-button nav', _threeButtonNav),
    ]) {
      for (final dark in [false, true]) {
        final theme = dark ? 'dark' : 'light';

        testWidgets('every screen · $label · $theme', (tester) async {
          _useHandset(padding);
          captureErrors();

          for (final route in _routes) {
            errors.clear();

            await tester.pumpWidget(
              RoomlyApp(
                key: ValueKey(route),
                initialRoute: route,
                startDark: dark,
              ),
            );
            // Enough for entry animations; the repeating ones never settle.
            await tester.pump(const Duration(milliseconds: 300));

            expect(
              errors,
              isEmpty,
              reason: 'Route $route ($label, $theme) reported: '
                  '${errors.join(' | ')}',
            );
          }
        });
      }
    }
  });

  // Content sliding under the system navigation bar throws nothing — it just
  // renders wrong — so the sweep above cannot see it. These assert the
  // bottom-most control on each screen actually clears the bar. One entry per
  // mechanism that owns a bottom inset: bottomInset(), StickyFooter and the
  // tab bar.
  group('clears the three-button navigation bar', () {
    const cases = <(String route, String label)>[
      ('/', 'TAP TO CONTINUE'), // Positioned + bottomInset
      ('/onboard', 'Next'), // Column padding + bottomInset
      ('/auth', 'Continue as guest'), // scroll view + bottomInset
      ('/review', 'Generate Design'), // StickyFooter
      ('/home', 'Home'), // RoomlyTabBar
    ];

    for (final (route, label) in cases) {
      testWidgets('$route · "$label"', (tester) async {
        _useHandset(_threeButtonNav);

        await tester.pumpWidget(RoomlyApp(initialRoute: route));
        await tester.pump(const Duration(milliseconds: 300));

        final finder = find.text(label);
        expect(finder, findsOneWidget, reason: 'no "$label" on $route');

        final safeBottom = _screenHeight - _threeButtonNav.bottom;
        expect(
          tester.getRect(finder).bottom,
          lessThanOrEqualTo(safeBottom),
          reason: '"$label" on $route runs under the navigation bar',
        );
      });
    }
  });
}
