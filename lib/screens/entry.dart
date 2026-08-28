import 'dart:async';

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/shell.dart';

/// The Roomly glyph — an accent disc with a light vessel shape inside.
class RoomlyMark extends StatelessWidget {
  const RoomlyMark({super.key, this.size = 34, this.color, this.markColor});

  final double size;
  final Color? color;
  final Color? markColor;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color ?? c.acc,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: size * 0.385,
        height: size * 0.47,
        decoration: BoxDecoration(
          color: markColor ?? const Color(0xFFFDF7EC),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(size * 0.21),
            bottom: Radius.circular(size * 0.06),
          ),
        ),
      ),
    );
  }
}

/// "Roomly AI" wordmark, with the AI in accent.
class RoomlyWordmark extends StatelessWidget {
  const RoomlyWordmark({
    super.key,
    this.size = 21,
    this.color,
    this.accentColor,
  });

  final double size;
  final Color? color;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Text.rich(
      TextSpan(
        text: 'Roomly',
        children: [
          TextSpan(
            text: ' AI',
            style: TextStyle(color: accentColor ?? c.acc),
          ),
        ],
      ),
      style: T.display(size, color ?? c.ink),
    );
  }
}

// ───────────────────────────────────────────────────────── splash

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  Timer? _advance;
  late final AnimationController _breathe = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    _advance = Timer(
      const Duration(milliseconds: 2400),
      () => _go(),
    );
  }

  void _go() {
    _advance?.cancel();
    if (mounted) Navigator.of(context).pushReplacementNamed('/onboard');
  }

  @override
  void dispose() {
    _advance?.cancel();
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RoomlyScaffold(
      background: const Color(0xFF201E1D),
      child: GestureDetector(
        onTap: _go,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const RoomPhoto('japandi', saturation: 0.7, brightness: 0.72),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x59201E1D), Color(0xD1201E1D)],
                ),
              ),
              child: SizedBox.expand(),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 96,
                    height: 96,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        FadeTransition(
                          opacity: Tween(
                            begin: 0.55,
                            end: 0.9,
                          ).animate(_breathe),
                          child: ScaleTransition(
                            scale: Tween(
                              begin: 1.0,
                              end: 1.12,
                            ).animate(_breathe),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Color(0x47C67139),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 62,
                          height: 62,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFC67139),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF8C491A,
                                ).withValues(alpha: 0.5),
                                blurRadius: 26,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Container(
                            width: 24,
                            height: 29,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFDF7EC),
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(13),
                                bottom: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const RoomlyWordmark(
                    size: 38,
                    color: Color(0xFFFDF7EC),
                    accentColor: Color(0xFFF6A06B),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Transform your space with AI.',
                    style: T.body(
                      14,
                      const Color(0xFFFDF7EC).withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: bottomInset(context, 46),
              child: Text(
                'TAP TO CONTINUE',
                textAlign: TextAlign.center,
                style: T.body(
                  11,
                  const Color(0xFFFDF7EC).withValues(alpha: 0.45),
                  weight: FontWeight.w600,
                  letterSpacing: 1.54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────── onboarding

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _page = 0;

  void _next() {
    if (_page < onboarding.length - 1) {
      setState(() => _page++);
    } else {
      Navigator.of(context).pushReplacementNamed('/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final page = onboarding[_page];

    // Size the hero against the space the content actually gets, so a
    // three-button navigation bar eats into the photo rather than the copy.
    final heroHeight =
        (MediaQuery.sizeOf(context).height -
            MediaQuery.paddingOf(context).bottom) *
        0.55;

    return RoomlyScaffold(
      child: Column(
        children: [
          SizedBox(
            height: heroHeight,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(36),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: c.card2),
                  switch (_page) {
                    0 => const RoomPhoto('living-modern'),
                    1 => const _CustomiseHero(),
                    _ => const _TransformHero(),
                  },
                  Positioned(
                    top: topInset(context, 58),
                    right: 20,
                    child: Pressable(
                      onTap: () => Navigator.of(
                        context,
                      ).pushReplacementNamed('/auth'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF201E1D).withValues(alpha: 0.4),
                          borderRadius: S.rPill,
                        ),
                        child: Text(
                          'Skip',
                          style: T.body(
                            13,
                            const Color(0xFFFDF7EC),
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                26,
                34,
                26,
                bottomInset(context, 30),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Scrolls rather than overflowing when the hero eats most
                  // of a short viewport.
                  Expanded(
                    child: SingleChildScrollView(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: Column(
                          key: ValueKey(_page),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(page.title, style: T.display(31, c.ink)),
                            const SizedBox(height: 12),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 300),
                              child: Text(
                                page.body,
                                style: T.body(15, c.ink2, height: 1.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (var i = 0; i < onboarding.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 6),
                          width: i == _page ? 22 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: i == _page ? c.acc : c.line,
                            borderRadius: S.rPill,
                          ),
                        ),
                      const Spacer(),
                      Pressable(
                        onTap: _next,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 26,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: c.acc,
                            borderRadius: S.rPill,
                            boxShadow: c.isDark ? null : S.accent(0.24),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                page.cta,
                                style: T.body(
                                  15,
                                  c.onAcc,
                                  weight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 9),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 17,
                                color: c.onAcc,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Page 2 — the bedroom shot overlaid with the "recipe" chips.
class _CustomiseHero extends StatelessWidget {
  const _CustomiseHero();

  @override
  Widget build(BuildContext context) {
    Widget chip(String label, {Color? bg, Color? fg}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
      decoration: BoxDecoration(
        color: bg ?? const Color(0xFFFDF7EC).withValues(alpha: 0.92),
        borderRadius: S.rPill,
      ),
      child: Text(
        label,
        style: T.body(
          13,
          fg ?? const Color(0xFF201E1D),
          weight: FontWeight.w600,
        ),
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        const RoomPhoto('bedroom'),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x1A201E1D), Color(0x8C201E1D)],
            ),
          ),
          child: SizedBox.expand(),
        ),
        Positioned(
          left: 22,
          right: 22,
          bottom: 26,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              chip(
                'Scandinavian',
                bg: const Color(0xFFC67139),
                fg: const Color(0xFFFDF7EC),
              ),
              chip('Platform bed'),
              chip('Warm neutral'),
              chip('Indoor plants'),
              chip(
                'Cozy lighting',
                bg: const Color(0xFF7A8A5E),
                fg: const Color(0xFFFDF7EC),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Page 3 — a hard split between the before photo and the japandi result.
class _TransformHero extends StatelessWidget {
  const _TransformHero();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final splitX = box.maxWidth * 0.46;
        return Stack(
          fit: StackFit.expand,
          children: [
            const RoomPhoto('japandi'),
            ClipRect(
              clipper: _LeftClipper(splitX),
              child: const RoomPhoto(
                'entry',
                saturation: 0.45,
                brightness: 0.85,
              ),
            ),
            Positioned(
              left: splitX - 1,
              top: 0,
              bottom: 0,
              child: Container(width: 2, color: const Color(0xFFFDF7EC)),
            ),
            Positioned(
              left: splitX - 19,
              top: box.maxHeight / 2 - 19,
              child: Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Color(0xFFFDF7EC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.code_rounded,
                  size: 17,
                  color: Color(0xFF201E1D),
                ),
              ),
            ),
            Positioned(
              left: 18,
              bottom: 22,
              child: Text(
                'BEFORE',
                style: T.body(
                  10,
                  const Color(0xFFFDF7EC),
                  weight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
            ),
            Positioned(
              right: 18,
              bottom: 22,
              child: Text(
                'AFTER',
                style: T.body(
                  10,
                  const Color(0xFFFDF7EC),
                  weight: FontWeight.w700,
                  letterSpacing: 1.6,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _LeftClipper extends CustomClipper<Rect> {
  const _LeftClipper(this.width);
  final double width;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(_LeftClipper old) => old.width != width;
}

// ───────────────────────────────────────────────────────── auth

class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    Widget provider(String label, IconData icon, {bool dark = false}) {
      return Pressable(
        onTap: () => Navigator.of(context).pushReplacementNamed('/home'),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: dark ? c.ink : c.card,
            borderRadius: S.rPill,
            border: dark ? null : Border.all(color: c.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: dark ? c.bg : c.acc),
              const SizedBox(width: 10),
              Text(
                label,
                style: T.body(
                  15,
                  dark ? c.bg : c.ink,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RoomlyScaffold(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.sizeOf(context).height,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 290,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(40),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const RoomPhoto('living-coastal'),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [c.bg.withValues(alpha: 0), c.bg],
                            stops: const [0.4, 1],
                          ),
                        ),
                        child: const SizedBox.expand(),
                      ),
                      Positioned(
                        left: 26,
                        bottom: 22,
                        child: Row(
                          children: const [
                            RoomlyMark(),
                            SizedBox(width: 10),
                            RoomlyWordmark(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  26,
                  30,
                  26,
                  bottomInset(context, 34),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Welcome in.', style: T.display(30, c.ink)),
                    const SizedBox(height: 10),
                    Text(
                      'Sign in to save your designs and keep your credits '
                      'across devices.',
                      style: T.body(15, c.ink2, height: 1.6),
                    ),
                    const SizedBox(height: 26),
                    provider('Continue with Apple', Icons.ios_share_rounded,
                        dark: true),
                    const SizedBox(height: 10),
                    provider('Continue with Google', Icons.add_circle_outline),
                    const SizedBox(height: 10),
                    provider('Continue with email', Icons.mail_outline_rounded),
                    const SizedBox(height: 34),
                    Center(
                      child: GhostButton(
                        label: 'Continue as guest',
                        color: c.accDeep,
                        onTap: () {
                          state.continueAsGuest();
                          Navigator.of(context).pushReplacementNamed('/home');
                        },
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Guests get 1 free design. By continuing you accept our '
                      'Terms and Privacy Policy.',
                      textAlign: TextAlign.center,
                      style: T.body(11.5, c.ink2, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────── home

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return RoomlyScaffold(
      tab: NavTab.home,
      child: ListView(
        padding: EdgeInsets.only(
          top: topInset(context, 62),
          bottom: 26,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              children: [
                Expanded(
                  child: Text('Good morning 👋', style: T.body(13, c.ink2)),
                ),
                Pressable(
                  onTap: () => Navigator.of(context).pushNamed('/credits'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: c.accTint,
                      borderRadius: S.rPill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.star_border_rounded,
                          size: 15,
                          color: c.accDeep,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${state.credits}',
                          style: T.body(
                            12.5,
                            c.accDeep,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () =>
                      Navigator.of(context).pushReplacementNamed('/profile'),
                  child: Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.acc2,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      'M',
                      style: T.body(14, c.onAcc, weight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 290),
              child: Text(
                'Ready to transform your space?',
                style: T.display(25, c.ink),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
            child: Pressable(
              onTap: () => Navigator.of(context).pushNamed('/create'),
              child: Container(
                height: 252,
                decoration: BoxDecoration(
                  borderRadius: S.r(30),
                  boxShadow: S.lg(c.isDark),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const RoomPhoto('living-modern'),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x0D201E1D), Color(0xD1201E1D)],
                          stops: [0.3, 1],
                        ),
                      ),
                      child: SizedBox.expand(),
                    ),
                    Positioned(
                      left: 22,
                      right: 22,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Redesign your room',
                            style: T.display(
                              26,
                              const Color(0xFFFDF7EC),
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'One photo. Your furniture. Your style.',
                            style: T.body(
                              13,
                              const Color(0xFFFDF7EC).withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 13,
                            ),
                            decoration: BoxDecoration(
                              color: c.acc,
                              borderRadius: S.rPill,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Start Designing',
                                  style: T.body(
                                    14,
                                    const Color(0xFFFDF7EC),
                                    weight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 16,
                                  color: Color(0xFFFDF7EC),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _SectionHeading(
            title: 'Quick start',
            trailing: Text('Pick a room', style: T.body(12, c.ink2)),
            topPadding: 30,
          ),
          SizedBox(
            height: 172,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(22, 2, 22, 4),
              children: [
                for (final entry in const [
                  ('Bedroom', 'bedroom'),
                  ('Living Room', 'living-coastal'),
                  ('Office', 'luxe-console'),
                  ('Kitchen', 'kitchen-open'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Pressable(
                      onTap: () => Navigator.of(context).pushNamed('/create'),
                      child: SizedBox(
                        width: 112,
                        child: Column(
                          children: [
                            Container(
                              height: 132,
                              decoration: BoxDecoration(
                                borderRadius: S.r(24),
                                boxShadow: S.sm(c.isDark),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: RoomPhoto(entry.$2),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.$1,
                              style: T.body(
                                13,
                                c.ink,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _SectionHeading(
            title: 'Recent designs',
            trailing: GestureDetector(
              onTap: () => Navigator.of(context).pushReplacementNamed('/designs'),
              child: Text(
                'See all',
                style: T.body(12.5, c.accDeep, weight: FontWeight.w600),
              ),
            ),
            topPadding: 28,
          ),
          SizedBox(
            height: 208,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(22, 2, 22, 6),
              children: [
                for (final design in designs.take(4))
                  Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: _RecentDesignCard(design: design),
                  ),
              ],
            ),
          ),
          _SectionHeading(
            title: 'Inspiration',
            trailing: GestureDetector(
              onTap: () =>
                  Navigator.of(context).pushReplacementNamed('/inspiration'),
              child: Text(
                'Explore',
                style: T.body(12.5, c.accDeep, weight: FontWeight.w600),
              ),
            ),
            topPadding: 28,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: MasonryTwoColumn(
              heights: const [190, 140, 140, 190],
              children: [
                for (final entry in const [
                  ('japandi', 190.0),
                  ('rustic-den', 140.0),
                  ('media-room', 140.0),
                  ('living-teal', 190.0),
                ])
                  GestureDetector(
                    onTap: () => Navigator.of(
                      context,
                    ).pushReplacementNamed('/inspiration'),
                    child: ClipRRect(
                      borderRadius: S.r(22),
                      child: SizedBox(
                        height: entry.$2,
                        child: RoomPhoto(entry.$1),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.trailing,
    this.topPadding = 28,
  });

  final String title;
  final Widget? trailing;
  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(22, topPadding, 22, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(child: Text(title, style: T.display(19, c.ink))),
          ?trailing,
        ],
      ),
    );
  }
}

class _RecentDesignCard extends StatelessWidget {
  const _RecentDesignCard({required this.design});
  final Design design;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return Pressable(
      onTap: () {
        state.set(() => state.openDesignId = design.id);
        Navigator.of(context).pushNamed('/details');
      },
      child: Container(
        width: 196,
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: S.r(26),
          boxShadow: S.sm(c.isDark),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 132,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RoomPhoto(design.img),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: FavouriteButton(designId: design.id),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    design.room,
                    style: T.body(14, c.ink, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          design.style,
                          overflow: TextOverflow.ellipsis,
                          style: T.body(12, c.ink2),
                        ),
                      ),
                      Text(design.date, style: T.body(11.5, c.ink2)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────── home · loading

class HomeLoadingScreen extends StatelessWidget {
  const HomeLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RoomlyScaffold(
      tab: NavTab.home,
      child: ListView(
        padding: EdgeInsets.fromLTRB(22, topInset(context, 62), 22, 26),
        children: [
          const ShimmerBox(width: 150, height: 13),
          const SizedBox(height: 10),
          const ShimmerBox(width: 250, height: 24),
          const SizedBox(height: 22),
          const ShimmerBox(width: double.infinity, height: 252, radius: 30),
          const SizedBox(height: 30),
          const ShimmerBox(width: 130, height: 19),
          const SizedBox(height: 14),
          // The carousels these stand in for run off-screen, so the
          // placeholders scroll rather than overflow on narrow handsets.
          const _SkeletonRow(
            children: [
              ShimmerBox(width: 112, height: 132, radius: 24),
              SizedBox(width: 12),
              ShimmerBox(width: 112, height: 132, radius: 24),
              SizedBox(width: 12),
              ShimmerBox(width: 112, height: 132, radius: 24),
            ],
          ),
          const SizedBox(height: 30),
          const ShimmerBox(width: 130, height: 19),
          const SizedBox(height: 14),
          const _SkeletonRow(
            children: [
              ShimmerBox(width: 196, height: 190, radius: 26),
              SizedBox(width: 14),
              ShimmerBox(width: 196, height: 190, radius: 26),
            ],
          ),
        ],
      ),
    );
  }
}

/// A skeleton carousel: lays out off-screen without overflowing.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: const NeverScrollableScrollPhysics(),
    child: Row(children: children),
  );
}
