import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/shell.dart';

/// Shared chrome for the three direct-manipulation editors: full-bleed result
/// photo, a titled glass header and a bottom control deck.
class _EditorStage extends StatelessWidget {
  const _EditorStage({
    required this.title,
    required this.overlay,
    required this.deck,
    this.brightness = 0.8,
  });

  final String title;
  final Widget overlay;
  final Widget deck;
  final double brightness;

  @override
  Widget build(BuildContext context) {
    return RoomlyScaffold(
      background: const Color(0xFF131110),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RoomPhoto('japandi', brightness: brightness, saturation: 1),
          overlay,
          Positioned(
            top: topInset(context, 56),
            left: 18,
            right: 18,
            child: Row(
              children: [
                GlassIconButton(
                  icon: Icons.chevron_left_rounded,
                  iconSize: 24,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF131110).withValues(alpha: 0.5),
                      borderRadius: S.rPill,
                    ),
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: T.body(
                        13,
                        const Color(0xFFFDF7EC),
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                22,
                44,
                22,
                bottomInset(context, 22),
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00131110), Color(0xF0131110)],
                ),
              ),
              child: deck,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── AI edit menu

class EditModeScreen extends StatelessWidget {
  const EditModeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return RoomlyScaffold(
      background: const Color(0xFF17150F),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 300,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const RoomPhoto('japandi', saturation: 1),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x8C17150F),
                        Color(0x0017150F),
                        Color(0x8017150F),
                      ],
                      stops: [0, 0.5, 1],
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
                Positioned(
                  top: topInset(context, 56),
                  left: 18,
                  child: GlassIconButton(
                    icon: Icons.chevron_left_rounded,
                    iconSize: 24,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Positioned(
                  top: topInset(context, 64),
                  left: 0,
                  right: 0,
                  child: Text(
                    'AI Edit',
                    textAlign: TextAlign.center,
                    style: T.body(
                      13,
                      const Color(0xFFFDF7EC),
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -26),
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
                  Text('What should change?', style: T.display(24, c.ink)),
                  const SizedBox(height: 6),
                  Text(
                    'Each edit costs 1 credit and keeps everything else '
                    'untouched.',
                    style: T.body(13.5, c.ink2),
                  ),
                  const SizedBox(height: 20),
                  for (final action in editActions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Pressable(
                        onTap: () =>
                            Navigator.of(context).pushNamed(action.route),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 15,
                          ),
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: S.r(20),
                            border: Border.all(color: c.line),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: c.accTint,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  action.key[0],
                                  style: T.body(
                                    13,
                                    c.accDeep,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      action.key,
                                      style: T.body(
                                        14,
                                        c.ink,
                                        weight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      action.desc,
                                      style: T.body(12, c.ink2),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 18,
                                color: c.ink2,
                              ),
                            ],
                          ),
                        ),
                      ),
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

// ─────────────────────────────────────────── add object

class AddObjectScreen extends StatefulWidget {
  const AddObjectScreen({super.key});

  @override
  State<AddObjectScreen> createState() => _AddObjectScreenState();
}

class _AddObjectScreenState extends State<AddObjectScreen> {
  double _size = 52;
  double _rotation = 18;
  Offset _position = const Offset(110, 300);

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    const cream = Color(0xFFFDF7EC);
    const glow = Color(0xFFF6A06B);

    return _EditorStage(
      title: 'Add → Furniture → Desk',
      overlay: Stack(
        children: [
          Positioned(
            left: _position.dx,
            top: _position.dy,
            child: GestureDetector(
              onPanUpdate: (d) => setState(() => _position += d.delta),
              child: Container(
                width: 150,
                height: 96,
                decoration: BoxDecoration(
                  color: glow.withValues(alpha: 0.16),
                  borderRadius: S.r(10),
                  border: Border.all(color: glow, width: 2),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: -32,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: glow,
                            borderRadius: S.rPill,
                          ),
                          child: Text(
                            'Place desk here',
                            style: T.body(
                              11.5,
                              const Color(0xFF17150F),
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -9,
                      bottom: -9,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: cream,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      deck: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Where should it go?',
            style: T.body(
              12,
              cream.withValues(alpha: 0.72),
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cream.withValues(alpha: 0.1),
              borderRadius: S.r(22),
              border: Border.all(color: cream.withValues(alpha: 0.18)),
            ),
            child: Column(
              children: [
                _GlassSlider(
                  label: 'Size',
                  value: _sizeLabel,
                  sliderValue: _size,
                  onChanged: (v) => setState(() => _size = v),
                ),
                const SizedBox(height: 6),
                _GlassSlider(
                  label: 'Rotation',
                  value: '${_rotation.round()}°',
                  sliderValue: _rotation,
                  onChanged: (v) => setState(() => _rotation = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Generate change · 1 credit',
            height: 54,
            lifted: false,
            background: c.acc,
            foreground: cream,
            onTap: () => Navigator.of(context).pushNamed('/generating'),
          ),
        ],
      ),
    );
  }

  String get _sizeLabel => switch (_size) {
    < 34 => 'Small',
    < 67 => 'Medium',
    _ => 'Large',
  };
}

class _GlassSlider extends StatelessWidget {
  const _GlassSlider({
    required this.label,
    required this.value,
    required this.sliderValue,
    required this.onChanged,
  });

  final String label;
  final String value;
  final double sliderValue;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    const cream = Color(0xFFFDF7EC);
    const glow = Color(0xFFF6A06B);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: T.body(12.5, cream, weight: FontWeight.w600)),
            Text(value, style: T.body(12.5, glow, weight: FontWeight.w600)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: glow,
            inactiveTrackColor: cream.withValues(alpha: 0.2),
            thumbColor: cream,
          ),
          child: Slider(value: sliderValue, max: 100, onChanged: onChanged),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────── remove object

class RemoveObjectScreen extends StatefulWidget {
  const RemoveObjectScreen({super.key});

  @override
  State<RemoveObjectScreen> createState() => _RemoveObjectScreenState();
}

class _RemoveObjectScreenState extends State<RemoveObjectScreen> {
  int _tool = 0;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    const cream = Color(0xFFFDF7EC);

    return _EditorStage(
      title: 'Paint over what to remove',
      brightness: 0.82,
      overlay: Stack(
        children: [
          // The painted mask over the object being removed.
          Positioned(
            left: 52,
            top: 400,
            child: Container(
              width: 130,
              height: 150,
              decoration: BoxDecoration(
                color: const Color(0xFFF6A06B).withValues(alpha: 0.55),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(60),
                  topRight: Radius.circular(40),
                  bottomRight: Radius.circular(50),
                  bottomLeft: Radius.circular(30),
                ),
                border: Border.all(
                  color: cream.withValues(alpha: 0.7),
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
      deck: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (index, icon) in const [
                Icons.brush_outlined,
                Icons.auto_fix_normal_outlined,
                Icons.undo_rounded,
                Icons.redo_rounded,
              ].indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => setState(() => _tool = index),
                    child: Container(
                      width: 46,
                      height: 46,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _tool == index
                            ? cream
                            : cream.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 20,
                        color: _tool == index
                            ? const Color(0xFF201E1D)
                            : cream,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '1 area selected · “Remove this chair”',
            textAlign: TextAlign.center,
            style: T.body(
              12.5,
              cream.withValues(alpha: 0.8),
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Remove with AI',
            height: 54,
            lifted: false,
            background: c.acc,
            foreground: cream,
            onTap: () => Navigator.of(context).pushNamed('/generating'),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── replace object

class ReplaceObjectScreen extends StatelessWidget {
  const ReplaceObjectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);
    const cream = Color(0xFFFDF7EC);

    return _EditorStage(
      title: 'Selected: old sofa',
      overlay: Positioned(
        left: 40,
        right: 150,
        top: 360,
        child: Container(
          height: 130,
          decoration: BoxDecoration(
            color: const Color(0xFFF6A06B).withValues(alpha: 0.14),
            borderRadius: S.r(14),
            border: Border.all(color: const Color(0xFFF6A06B), width: 2),
          ),
        ),
      ),
      deck: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Replace with',
            style: T.body(
              12,
              cream.withValues(alpha: 0.7),
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in replaceOptions)
                GestureDetector(
                  onTap: () => state.set(() => state.replaceWith = option),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: state.replaceWith == option
                          ? const Color(0xFFC67139)
                          : cream.withValues(alpha: 0.14),
                      borderRadius: S.rPill,
                    ),
                    child: Text(
                      option,
                      style: T.body(13, cream, weight: FontWeight.w600),
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: cream.withValues(alpha: 0.14),
                  borderRadius: S.rPill,
                ),
                child: Text(
                  'Custom description…',
                  style: T.body(13, cream, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Generate replacement',
            height: 54,
            lifted: false,
            background: c.acc,
            foreground: cream,
            onTap: () => Navigator.of(context).pushNamed('/generating'),
          ),
        ],
      ),
    );
  }
}
