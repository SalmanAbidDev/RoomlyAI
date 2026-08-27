import 'package:flutter/material.dart';

/// Organic design-system tokens, vendored from `roomly-ds.css`.
///
/// The prototype drives every surface off a small set of CSS custom
/// properties that swap wholesale between light and dark. `RoomlyColors`
/// mirrors that: one instance per theme, reached through [RoomlyTheme.of].
@immutable
class RoomlyColors {
  const RoomlyColors({
    required this.bg,
    required this.card,
    required this.card2,
    required this.ink,
    required this.ink2,
    required this.line,
    required this.acc,
    required this.accDeep,
    required this.accTint,
    required this.acc2,
    required this.acc2Tint,
    required this.onAcc,
    required this.isDark,
  });

  final Color bg;
  final Color card;
  final Color card2;
  final Color ink;
  final Color ink2;
  final Color line;
  final Color acc;
  final Color accDeep;
  final Color accTint;
  final Color acc2;
  final Color acc2Tint;
  final Color onAcc;
  final bool isDark;

  /// Destructive actions — sign out, delete. Constant across themes.
  Color get danger => const Color(0xFFA4442C);

  static const light = RoomlyColors(
    bg: Color(0xFFF5EAD8),
    card: Color(0xFFFDF7EC),
    card2: Color(0xFFEFE4D1),
    ink: Color(0xFF201E1D),
    ink2: Color(0xFF6F665A),
    line: Color(0x21201E1D),
    acc: Color(0xFFC67139),
    accDeep: Color(0xFF8C491A),
    accTint: Color(0xFFFFF2EB),
    acc2: Color(0xFF7A8A5E),
    acc2Tint: Color(0xFFF0FAE1),
    onAcc: Color(0xFFFDF7EC),
    isDark: false,
  );

  static const dark = RoomlyColors(
    bg: Color(0xFF1B1917),
    card: Color(0xFF282521),
    card2: Color(0xFF332F29),
    ink: Color(0xFFF6EFE2),
    ink2: Color(0xFFA89E8E),
    line: Color(0x24F6EFE2),
    acc: Color(0xFFF6A06B),
    accDeep: Color(0xFFFFC6A5),
    accTint: Color(0xFF3A2C21),
    acc2: Color(0xFFAEBF92),
    acc2Tint: Color(0xFF2C3122),
    onAcc: Color(0xFF201E1D),
    isDark: true,
  );
}

/// Photography in the prototype is served through a `--wash` filter that
/// desaturates it slightly so it sits inside the sand palette. Flutter has no
/// saturation filter on `Image`, so we approximate with a low-opacity scrim.
const washScrim = Color(0x0F201E1D);

class RoomlyTheme extends InheritedWidget {
  const RoomlyTheme({super.key, required this.colors, required super.child});

  final RoomlyColors colors;

  static RoomlyColors of(BuildContext context) {
    final t = context.dependOnInheritedWidgetOfExactType<RoomlyTheme>();
    assert(t != null, 'No RoomlyTheme in scope');
    return t!.colors;
  }

  @override
  bool updateShouldNotify(RoomlyTheme old) => old.colors != colors;
}

/// Type ramp. Display copy is Caprasimo, everything else Figtree.
class T {
  static TextStyle display(double size, Color color, {double height = 1.12}) =>
      TextStyle(
        fontFamily: 'Caprasimo',
        fontSize: size,
        height: height,
        letterSpacing: size * -0.02,
        color: color,
      );

  static TextStyle body(
    double size,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double height = 1.4,
    double? letterSpacing,
  }) => TextStyle(
    fontFamily: 'Figtree',
    fontSize: size,
    height: height,
    fontWeight: weight,
    letterSpacing: letterSpacing,
    color: color,
  );

  /// Section eyebrows — `font:700 11.5px` + `.1em` tracking in the prototype.
  static TextStyle eyebrow(Color color, {double size = 11.5}) => body(
    size,
    color,
    weight: FontWeight.w700,
    letterSpacing: size * 0.1,
    height: 1.2,
  );
}

/// Shared shape + shadow constants.
class S {
  static const rPill = BorderRadius.all(Radius.circular(999));
  static BorderRadius r(double v) => BorderRadius.circular(v);

  static List<BoxShadow> sm(bool dark) => [
    BoxShadow(
      color: Color(dark ? 0x40000000 : 0x242E2B25),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> md(bool dark) => [
    BoxShadow(
      color: Color(dark ? 0x4D000000 : 0x292E2B25),
      blurRadius: 10,
      offset: const Offset(0, 3),
    ),
  ];

  static List<BoxShadow> lg(bool dark) => [
    BoxShadow(
      color: Color(dark ? 0x66000000 : 0x382E2B25),
      blurRadius: 32,
      offset: const Offset(0, 12),
    ),
  ];

  /// The accent-tinted lift used under primary CTAs.
  static List<BoxShadow> accent(double opacity) => [
    BoxShadow(
      color: const Color(0xFF8C491A).withValues(alpha: opacity),
      blurRadius: 22,
      offset: const Offset(0, 8),
    ),
  ];
}
