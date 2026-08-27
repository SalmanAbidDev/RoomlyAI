import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:roomly_ai/main.dart';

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

void main() {
  final errors = <String>[];

  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });

    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) => errors.add(details.exceptionAsString());
    addTearDown(() => FlutterError.onError = previousOnError);
  });

  for (final dark in [false, true]) {
    final label = dark ? 'dark' : 'light';

    testWidgets('every screen lays out cleanly ($label)', (tester) async {
      for (final route in _routes) {
        errors.clear();

        await tester.pumpWidget(
          RoomlyApp(initialRoute: route, startDark: dark),
        );
        // Enough for entry animations to run; the repeating ones never settle.
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          errors,
          isEmpty,
          reason: 'Route $route ($label) reported: ${errors.join(' | ')}',
        );
      }
    });
  }
}
