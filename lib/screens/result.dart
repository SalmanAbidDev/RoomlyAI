import 'dart:ui';

import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/shell.dart';

// ─────────────────────────────────────────── generating

class GeneratingScreen extends StatefulWidget {
  const GeneratingScreen({super.key});

  @override
  State<GeneratingScreen> createState() => _GeneratingScreenState();
}

class _GeneratingScreenState extends State<GeneratingScreen>
    with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  )..repeat();

  late final AnimationController _breathe = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat();

  AppState? _appState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _appState = AppState.read(context)
        ..startGeneration(() {
          if (mounted) {
            Navigator.of(context).pushReplacementNamed('/result');
          }
        });
    });
  }

  @override
  void dispose() {
    _appState?.stopGeneration();
    _spin.dispose();
    _breathe.dispose();
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    const cream = Color(0xFFFDF7EC);
    const glow = Color(0xFFF6A06B);

    return RoomlyScaffold(
      background: const Color(0xFF131110),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const _BlurredBed(),

          // Scanning light sweeping down the room.
          Positioned.fill(
            child: ClipRect(
              child: AnimatedBuilder(
                animation: _sweep,
                builder: (context, child) => Align(
                  alignment: Alignment(0, _sweep.value * 2.4 - 1.2),
                  child: child,
                ),
                child: const SizedBox(
                  height: 130,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x00F6A06B),
                          Color(0x47F6A06B),
                          Color(0x00F6A06B),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 34),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned.fill(
                        child: FadeTransition(
                          opacity: Tween(
                            begin: 0.55,
                            end: 0.9,
                          ).animate(_breathe),
                          child: ScaleTransition(
                            scale: Tween(
                              begin: 1.0,
                              end: 1.12,
                            ).animate(_breathe),
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                color: Color(0x33F6A06B),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: RotationTransition(
                            turns: _spin,
                            child: CustomPaint(
                              painter: _RingPainter(
                                track: cream.withValues(alpha: 0.18),
                                head: glow,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '${state.progress.round()}%',
                        style: T.body(21, cream, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  state.stage,
                  textAlign: TextAlign.center,
                  style: T.display(25, cream),
                ),
                const SizedBox(height: 8),
                Text(
                  'Stage ${state.stageIndex + 1} of 6 · usually under 30 '
                  'seconds',
                  textAlign: TextAlign.center,
                  style: T.body(13, cream.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 26),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 240),
                  child: ClipRRect(
                    borderRadius: S.rPill,
                    child: LinearProgressIndicator(
                      value: state.progress / 100,
                      minHeight: 5,
                      backgroundColor: cream.withValues(alpha: 0.16),
                      valueColor: const AlwaysStoppedAnimation(glow),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 7,
                  runSpacing: 7,
                  children: [
                    for (final tag in [
                      state.room,
                      state.style,
                      state.palette,
                    ])
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: cream.withValues(alpha: 0.12),
                          borderRadius: S.rPill,
                        ),
                        child: Text(
                          tag,
                          style: T.body(
                            11.5,
                            cream.withValues(alpha: 0.85),
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset(context, 36),
            child: Center(
              child: GhostButton(
                label: 'Cancel',
                color: cream.withValues(alpha: 0.6),
                size: 13.5,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The source photo, blurred back so the progress ring reads on top of it.
class _BlurredBed extends StatelessWidget {
  const _BlurredBed();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
        child: const RoomPhoto(
          'entry',
          brightness: 0.55,
          saturation: 0.85,
        ),
      ),
      const DecoratedBox(
        decoration: BoxDecoration(color: Color(0x40131110)),
        child: SizedBox.expand(),
      ),
    ],
  );
}

/// The spinner ring: a faint full track with one bright leading quarter.
class _RingPainter extends CustomPainter {
  const _RingPainter({required this.track, required this.head});

  final Color track;
  final Color head;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 0, 6.2832, false, base..color = track);
    canvas.drawArc(rect, -1.5708, 1.5708, false, base..color = head);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.track != track || old.head != head;
}

// ─────────────────────────────────────────── result

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return RoomlyScaffold(
      background: const Color(0xFF17150F),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const _CompareStage(),
          Transform.translate(
            offset: const Offset(0, -24),
            child: Container(
              decoration: BoxDecoration(
                color: c.bg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                22,
                24,
                22,
                bottomInset(context, 30),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Your room, redesigned.', style: T.display(27, c.ink)),
                  const SizedBox(height: 6),
                  Text(
                    '${state.room} · ${state.style} · ${state.palette} · '
                    'architecture preserved',
                    style: T.body(13.5, c.ink2),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: 'Save design',
                          onTap: () =>
                              state.flash('Design saved to My Designs'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 130,
                        child: SecondaryButton(
                          label: 'Try another',
                          height: 56,
                          onTap: () => Navigator.of(
                            context,
                          ).pushReplacementNamed('/generating'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  const SectionLabel('REFINE'),
                  const SizedBox(height: 11),
                  GridView(
                    // A fixed extent rather than an aspect ratio: the titles
                    // wrap to two lines on narrow handsets.
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 9,
                          crossAxisSpacing: 9,
                          mainAxisExtent: 90,
                        ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: const [
                      _RefineCard(
                        title: 'Improve design',
                        subtitle: 'Sharper detail, better balance',
                        route: '/editmode',
                      ),
                      _RefineCard(
                        title: 'Add something',
                        subtitle: 'Place a new piece',
                        route: '/addobj',
                      ),
                      _RefineCard(
                        title: 'Remove something',
                        subtitle: 'Paint over an object',
                        route: '/removeobj',
                      ),
                      _RefineCard(
                        title: 'Replace an item',
                        subtitle: 'Swap for another piece',
                        route: '/replaceobj',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in const [
                        ('Change furniture', '/furniture'),
                        ('Change style', '/style'),
                        ('Change colors', '/colors'),
                        ('Edit design', '/prefs'),
                      ])
                        GestureDetector(
                          onTap: () =>
                              Navigator.of(context).pushNamed(entry.$2),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: c.card2,
                              borderRadius: S.rPill,
                            ),
                            child: Text(
                              entry.$1,
                              style: T.body(
                                13,
                                c.ink,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      GhostButton(
                        label: 'Generation failed state →',
                        size: 13,
                        onTap: () =>
                            Navigator.of(context).pushNamed('/err_gen'),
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

/// The 520px hero: after-image with a draggable before/after reveal, plus the
/// glass action row and the Before / Compare / After switch.
class _CompareStage extends StatelessWidget {
  const _CompareStage();

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);
    const cream = Color(0xFFFDF7EC);

    final showBefore = state.resultView != 'after';
    final showAfter = state.resultView != 'before';
    final showSlider = state.resultView == 'compare';

    return SizedBox(
      height: 520,
      child: LayoutBuilder(
        builder: (context, box) {
          final splitX = box.maxWidth * state.compare / 100;
          return Stack(
            fit: StackFit.expand,
            children: [
              const RoomPhoto('japandi', saturation: 1),
              if (showBefore)
                ClipRect(
                  clipper: _RevealClipper(
                    state.resultView == 'before' ? box.maxWidth : splitX,
                  ),
                  child: const RoomPhoto(
                    'entry',
                    saturation: 0.75,
                    brightness: 0.9,
                  ),
                ),

              if (showSlider) ...[
                GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragUpdate: (details) {
                    final next =
                        (details.localPosition.dx / box.maxWidth * 100)
                            .clamp(0.0, 100.0);
                    state.set(() => state.compare = next);
                  },
                ),
                Positioned(
                  left: splitX - 1,
                  top: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Container(width: 2, color: cream),
                  ),
                ),
                Positioned(
                  left: splitX - 20,
                  top: 260 - 20,
                  child: IgnorePointer(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: cream,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.code_rounded,
                        size: 18,
                        color: Color(0xFF201E1D),
                      ),
                    ),
                  ),
                ),
              ],

              // Top scrim so the glass row stays legible.
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 120,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x9E17150F), Color(0x0017150F)],
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                top: topInset(context, 56),
                left: 18,
                right: 18,
                child: Row(
                  children: [
                    GlassIconButton(
                      icon: Icons.close_rounded,
                      onTap: () =>
                          Navigator.of(context).pushReplacementNamed('/home'),
                    ),
                    const Spacer(),
                    GlassIconButton(
                      icon: Icons.favorite_border_rounded,
                      color: const Color(0xFFF6A06B),
                      iconSize: 17,
                      onTap: () => state.flash('Design saved to My Designs'),
                    ),
                    const SizedBox(width: 8),
                    GlassIconButton(
                      icon: Icons.ios_share_rounded,
                      iconSize: 17,
                      onTap: () => state.flash('Share sheet opened'),
                    ),
                    const SizedBox(width: 8),
                    GlassIconButton(
                      icon: Icons.file_download_outlined,
                      iconSize: 17,
                      onTap: () => state.flash('Saved to your photos'),
                    ),
                    const SizedBox(width: 8),
                    GlassIconButton(
                      icon: Icons.more_horiz_rounded,
                      iconSize: 17,
                      onTap: () => Navigator.of(context).pushNamed('/editmode'),
                    ),
                  ],
                ),
              ),

              if (showBefore)
                Positioned(
                  left: 16,
                  bottom: 76,
                  child: _StageTag(
                    'BEFORE',
                    background: const Color(0xFF17150F).withValues(alpha: 0.5),
                    foreground: cream,
                  ),
                ),
              if (showAfter)
                Positioned(
                  right: 16,
                  bottom: 76,
                  child: _StageTag(
                    'AFTER',
                    background: const Color(0xFFF6A06B).withValues(alpha: 0.95),
                    foreground: const Color(0xFF17150F),
                  ),
                ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 16,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF17150F).withValues(alpha: 0.55),
                      borderRadius: S.rPill,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final view in const [
                          'before',
                          'compare',
                          'after',
                        ])
                          GestureDetector(
                            onTap: () =>
                                state.set(() => state.resultView = view),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: state.resultView == view
                                    ? cream
                                    : Colors.transparent,
                                borderRadius: S.rPill,
                              ),
                              child: Text(
                                '${view[0].toUpperCase()}'
                                '${view.substring(1)}',
                                style: T.body(
                                  12,
                                  state.resultView == view
                                      ? const Color(0xFF201E1D)
                                      : cream,
                                  weight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StageTag extends StatelessWidget {
  const _StageTag(
    this.label, {
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(color: background, borderRadius: S.rPill),
    child: Text(
      label,
      style: T.body(
        10,
        foreground,
        weight: FontWeight.w700,
        letterSpacing: 1.6,
      ),
    ),
  );
}

class _RevealClipper extends CustomClipper<Rect> {
  const _RevealClipper(this.width);
  final double width;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, width, size.height);

  @override
  bool shouldReclip(_RevealClipper old) => old.width != width;
}

class _RefineCard extends StatelessWidget {
  const _RefineCard({
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final String title;
  final String subtitle;
  final String route;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Pressable(
      onTap: () => Navigator.of(context).pushNamed(route),
      child: Container(
        padding: const EdgeInsets.fromLTRB(15, 14, 15, 14),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: S.r(20),
          border: Border.all(color: c.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: T.body(13.5, c.ink, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(subtitle, style: T.body(11.5, c.ink2, height: 1.3)),
          ],
        ),
      ),
    );
  }
}
