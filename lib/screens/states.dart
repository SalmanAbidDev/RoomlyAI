import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/shell.dart';
import 'capture.dart';

/// Centred message layout shared by the four error screens.
class _MessageScreen extends StatelessWidget {
  const _MessageScreen({
    required this.art,
    required this.title,
    required this.body,
    required this.actions,
    this.footer,
    this.centreText = true,
  });

  final Widget art;
  final String title;
  final String body;
  final List<Widget> actions;
  final Widget? footer;
  final bool centreText;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final align = centreText ? TextAlign.center : TextAlign.start;

    return RoomlyScaffold(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          26,
          topInset(context, 60),
          26,
          bottomInset(context, 40),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            art,
            const SizedBox(height: 24),
            Text(title, textAlign: align, style: T.display(25, c.ink)),
            const SizedBox(height: 10),
            Text(
              body,
              textAlign: align,
              style: T.body(14, c.ink2, height: 1.6),
            ),
            const SizedBox(height: 22),
            ...actions,
            if (footer != null) ...[const SizedBox(height: 18), footer!],
          ],
        ),
      ),
    );
  }
}

/// The 96px tinted disc that heads each error screen.
class _ErrorGlyph extends StatelessWidget {
  const _ErrorGlyph({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Icon(icon, size: 40, color: foreground),
    ),
  );
}

// ─────────────────────────────────────────── empty · designs

class EmptyDesignsScreen extends StatelessWidget {
  const EmptyDesignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return RoomlyScaffold(
      tab: NavTab.designs,
      child: Padding(
        padding: EdgeInsets.fromLTRB(26, topInset(context, 62), 26, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('My Designs', style: T.display(29, c.ink)),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 230,
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: S.r(26),
                      boxShadow: S.md(c.isDark),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const RoomPhoto(
                          'living-coastal',
                          saturation: 0.35,
                          brightness: 1.05,
                        ),
                        Center(
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: c.acc,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.add_rounded,
                              size: 22,
                              color: Color(0xFFFDF7EC),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('No designs yet', style: T.display(22, c.ink)),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 270),
                    child: Text(
                      'Photograph a room and Roomly will show you what it '
                      'could become.',
                      textAlign: TextAlign.center,
                      style: T.body(14, c.ink2, height: 1.55),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 200,
                    child: PrimaryButton(
                      label: 'Start designing',
                      height: 54,
                      onTap: () => Navigator.of(context).pushNamed('/create'),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────── empty · favorites

class EmptyFavoritesScreen extends StatelessWidget {
  const EmptyFavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    Widget card(String image, double angle, {bool raised = false}) =>
        Transform.rotate(
          angle: angle,
          child: Container(
            width: 84,
            height: 112,
            decoration: BoxDecoration(
              borderRadius: S.r(20),
              boxShadow: raised ? S.md(c.isDark) : null,
            ),
            clipBehavior: Clip.antiAlias,
            child: RoomPhoto(
              image,
              saturation: raised ? 0.5 : 0.3,
              brightness: raised ? 0.95 : 0.9,
            ),
          ),
        );

    return RoomlyScaffold(
      tab: NavTab.favorites,
      child: Padding(
        padding: EdgeInsets.fromLTRB(26, topInset(context, 62), 26, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Favorites', style: T.display(29, c.ink)),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      card('japandi', -0.105),
                      const SizedBox(width: 10),
                      card('bedroom', 0, raised: true),
                      const SizedBox(width: 10),
                      card('rustic-den', 0.105),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Your inspiration board is waiting.',
                    textAlign: TextAlign.center,
                    style: T.display(22, c.ink),
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 270),
                    child: Text(
                      'Tap the heart on any design to keep it here.',
                      textAlign: TextAlign.center,
                      style: T.body(14, c.ink2, height: 1.55),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: 200,
                    child: PrimaryButton(
                      label: 'Explore designs',
                      height: 54,
                      onTap: () => Navigator.of(
                        context,
                      ).pushReplacementNamed('/inspiration'),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────── error · generation

class GenerationFailedScreen extends StatelessWidget {
  const GenerationFailedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return _MessageScreen(
      art: _ErrorGlyph(
        icon: Icons.error_outline_rounded,
        background: c.card2,
        foreground: c.danger,
      ),
      title: 'Something went wrong while creating your design.',
      body: "Your credit hasn't been used. You can try again with the same "
          'settings.',
      actions: [
        PrimaryButton(
          label: 'Try again',
          onTap: () =>
              Navigator.of(context).pushReplacementNamed('/generating'),
        ),
        const SizedBox(height: 8),
        SecondaryButton(
          label: 'Edit design',
          height: 52,
          onTap: () => Navigator.of(context).pushReplacementNamed('/review'),
        ),
      ],
      footer: Center(
        child: GhostButton(
          label: 'Offline state →',
          size: 12.5,
          onTap: () => Navigator.of(context).pushNamed('/err_net'),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────── error · photo

class UnusablePhotoScreen extends StatelessWidget {
  const UnusablePhotoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return _MessageScreen(
      centreText: false,
      art: Container(
        height: 200,
        decoration: BoxDecoration(borderRadius: S.r(26)),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: const RoomPhoto(
                'lounge-dark',
                brightness: 0.7,
                saturation: 0.8,
              ),
            ),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF131110).withValues(alpha: 0.6),
                  borderRadius: S.rPill,
                ),
                child: Text(
                  'Too dark · too close',
                  style: T.body(
                    12,
                    const Color(0xFFFDF7EC),
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      title: 'This photo is difficult for AI to understand.',
      body: 'Try taking a wider photo so AI can read the whole room.',
      actions: [
        const TipsPanel(
          tips: [
            'Use better lighting',
            'Capture more of the room',
            'Avoid blurry images',
          ],
        ),
        const SizedBox(height: 22),
        PrimaryButton(
          label: 'Retake photo',
          onTap: () => Navigator.of(context).pushReplacementNamed('/camera'),
        ),
        const SizedBox(height: 4),
        Center(
          child: GhostButton(
            label: 'Use it anyway',
            color: c.ink2,
            onTap: () => Navigator.of(context).pushReplacementNamed('/room'),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────── error · offline

class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return _MessageScreen(
      art: _ErrorGlyph(
        icon: Icons.wifi_off_rounded,
        background: c.card2,
        foreground: c.ink2,
      ),
      title: "You're offline.",
      body: 'Generation needs a connection. Your saved designs are still '
          'available.',
      actions: [
        PrimaryButton(
          label: 'Try again',
          onTap: () => Navigator.of(context).pushReplacementNamed('/home'),
        ),
        const SizedBox(height: 4),
        Center(
          child: GhostButton(
            label: 'Browse saved designs',
            onTap: () =>
                Navigator.of(context).pushReplacementNamed('/designs'),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────── error · credits

class OutOfCreditsScreen extends StatelessWidget {
  const OutOfCreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return _MessageScreen(
      art: _ErrorGlyph(
        icon: Icons.star_border_rounded,
        background: c.accTint,
        foreground: c.accDeep,
      ),
      title: "You're out of AI credits.",
      body: 'Top up or upgrade to keep designing. Saved designs stay yours '
          'either way.',
      actions: [
        PrimaryButton(
          label: 'Get more credits',
          onTap: () => Navigator.of(context).pushReplacementNamed('/credits'),
        ),
        const SizedBox(height: 8),
        SecondaryButton(
          label: 'See plans',
          height: 52,
          onTap: () =>
              Navigator.of(context).pushReplacementNamed('/subscription'),
        ),
      ],
    );
  }
}
