import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the fonts the app actually ships with.
///
/// flutter_test otherwise substitutes a placeholder font whose metrics differ
/// from Figtree, which silently changes where text wraps — so any test that
/// reasons about layout has to call this or it is measuring the wrong thing.
/// The Material icon font is not wired up in tests either, and icons would
/// otherwise size as tofu.
Future<void> loadAppFonts() async {
  const families = {
    'Caprasimo': ['assets/fonts/Caprasimo-Regular.ttf'],
    'Figtree': [
      'assets/fonts/Figtree-Regular.ttf',
      'assets/fonts/Figtree-SemiBold.ttf',
      'assets/fonts/Figtree-Bold.ttf',
    ],
    'MaterialIcons': ['fonts/MaterialIcons-Regular.otf'],
  };

  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }
}
