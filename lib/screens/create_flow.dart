import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/shell.dart';

/// Shared chrome for the numbered steps: header, title, blurb, scrolling body
/// and a sticky footer CTA.
class _StepScaffold extends StatelessWidget {
  const _StepScaffold({
    required this.progress,
    required this.stepLabel,
    required this.title,
    required this.blurb,
    required this.body,
    required this.footer,
    this.bodyPadding = const EdgeInsets.fromLTRB(22, 20, 22, 0),
  });

  final double progress;
  final String stepLabel;
  final String title;
  final String blurb;
  final Widget body;
  final Widget footer;
  final EdgeInsets bodyPadding;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return RoomlyScaffold(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(22, topInset(context, 58), 22, 0),
            child: StepHeader(progress: progress, label: stepLabel),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: T.display(28, c.ink)),
                      const SizedBox(height: 7),
                      Text(blurb, style: T.body(14, c.ink2)),
                    ],
                  ),
                ),
                Padding(padding: bodyPadding, child: body),
                const SizedBox(height: 20),
              ],
            ),
          ),
          StickyFooter(child: footer),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── step 2 · room type

class RoomTypeScreen extends StatelessWidget {
  const RoomTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);

    return _StepScaffold(
      progress: 0.28,
      stepLabel: 'ROOM · STEP 2 OF 7',
      title: 'What are we designing?',
      blurb: 'Pick the room type so AI understands the space.',
      body: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 168 / 118,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (final room in rooms)
            _PhotoTile(
              label: room.name,
              image: room.img,
              selected: state.room == room.name,
              onTap: () => state.set(() => state.room = room.name),
            ),
        ],
      ),
      footer: PrimaryButton(
        label: 'Continue with ${state.room}',
        onTap: () => Navigator.of(context).pushNamed('/furniture'),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.label,
    required this.image,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String image;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Pressable(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: S.r(22),
          border: Border.all(
            color: selected ? c.acc : c.line,
            width: selected ? 3 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RoomPhoto(image),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00201E1D), Color(0xB8201E1D)],
                  stops: [0.4, 1],
                ),
              ),
              child: SizedBox.expand(),
            ),
            Positioned(
              left: 13,
              bottom: 11,
              child: Text(
                label,
                style: T.body(
                  14,
                  const Color(0xFFFDF7EC),
                  weight: FontWeight.w700,
                ),
              ),
            ),
            if (selected)
              const Positioned(top: 9, right: 9, child: CheckBadge()),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────── step 3 · furniture

class FurnitureScreen extends StatelessWidget {
  const FurnitureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppState.of(context);

    return _StepScaffold(
      progress: 0.42,
      stepLabel: 'FURNITURE · STEP 3 OF 7',
      title: 'What would you like in your room?',
      blurb:
          "Select everything you'd like AI to add. Tap a selected item to "
          'customize it.',
      bodyPadding: EdgeInsets.zero,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          _CategoryStrip(
            categories: [for (final cat in furnitureCategories) cat.name],
            selected: state.furnitureCategory,
            onSelect: (name) => state.set(() => state.furnitureCategory = name),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
            child: GridView.count(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 108 / 122,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final item in state.furnitureItems)
                  _FurnitureTile(name: item),
              ],
            ),
          ),
        ],
      ),
      footer: _SelectionBar(
        title: '${state.furniture.length} items selected',
        subtitle: state.furnitureSummary,
        onContinue: () => Navigator.of(context).pushNamed('/decor'),
      ),
    );
  }
}

class _FurnitureTile extends StatelessWidget {
  const _FurnitureTile({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);
    final selected = state.furniture.contains(name);

    return Pressable(
      onTap: () => state.toggleIn(state.furniture, name),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
        decoration: BoxDecoration(
          color: selected ? c.accTint : c.card,
          borderRadius: S.r(20),
          border: Border.all(
            color: selected ? c.acc : c.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _ProductPlaceholder(),
                const SizedBox(height: 8),
                Expanded(
                  child: Text(
                    name,
                    style: T.body(
                      12,
                      c.ink,
                      weight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
            if (selected)
              Positioned(
                top: -4,
                right: -4,
                child: GestureDetector(
                  onTap: () => showFurnitureDetailSheet(context, name),
                  child: const CheckBadge(size: 22),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Furniture thumbnails are deliberately marked placeholders — production
/// needs cut-out product imagery, so these stay hatched rather than pretending.
class _ProductPlaceholder extends StatelessWidget {
  const _ProductPlaceholder();

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return ClipRRect(
      borderRadius: S.r(13),
      child: CustomPaint(
        painter: _HatchPainter(color: c.card2),
        child: SizedBox(
          height: 54,
          width: double.infinity,
          child: Center(
            child: Text(
              'PRODUCT',
              style: T.body(
                8,
                c.ink2,
                weight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HatchPainter extends CustomPainter {
  const _HatchPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke;
    // 45° stripes on a 10px period, matching the prototype's gradient.
    for (var x = -size.height; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_HatchPainter old) => old.color != color;
}

// ─────────────────────────────────────────── step 4 · decorations

class DecorScreen extends StatelessWidget {
  const DecorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return _StepScaffold(
      progress: 0.56,
      stepLabel: 'DECOR · STEP 4 OF 7',
      title: 'Add the finishing touches',
      blurb: 'Optional, but this is where a room starts to feel lived in.',
      bodyPadding: EdgeInsets.zero,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          _CategoryStrip(
            categories: [for (final cat in decorCategories) cat.name],
            selected: state.decorCategory,
            onSelect: (name) => state.set(() => state.decorCategory = name),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
            child: Wrap(
              spacing: 9,
              runSpacing: 9,
              children: [
                for (final item in state.decorItems)
                  ChipPill(
                    label: item,
                    selected: state.decor.contains(item),
                    onTap: () => state.toggleIn(state.decor, item),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 13,
                    ),
                    fontSize: 13.5,
                    leading: state.decor.contains(item)
                        ? Icon(Icons.check_rounded, size: 14, color: c.acc)
                        : null,
                  ),
              ],
            ),
          ),
        ],
      ),
      footer: _SelectionBar(
        title: '${state.decor.length} decorations',
        subtitle: state.decorSummary,
        onContinue: () => Navigator.of(context).pushNamed('/style'),
      ),
    );
  }
}

/// Horizontally scrolling ink-filled category tabs.
class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  final List<String> categories;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        children: [
          for (final name in categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChipPill(
                label: name,
                selected: name == selected,
                style: ChipStyle.ink,
                onTap: () => onSelect(name),
              ),
            ),
        ],
      ),
    );
  }
}

/// The floating summary pill above the Continue button on steps 3 and 4.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.title,
    required this.subtitle,
    required this.onContinue,
  });

  final String title;
  final String subtitle;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: S.rPill,
        boxShadow: S.md(c.isDark),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: T.body(13.5, c.ink, weight: FontWeight.w700),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.body(11, c.ink2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Pressable(
            onTap: onContinue,
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 22),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.acc, borderRadius: S.rPill),
              child: Text(
                'Continue',
                style: T.body(14, c.onAcc, weight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── step 5 · style

class StyleScreen extends StatelessWidget {
  const StyleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return _StepScaffold(
      progress: 0.70,
      stepLabel: 'STYLE · STEP 5 OF 7',
      title: 'Choose your style',
      blurb: 'One primary style. You can restyle later without starting over.',
      body: Column(
        children: [
          for (final style in styles)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Pressable(
                onTap: () => state.set(() => state.style = style.name),
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: S.r(26),
                    border: Border.all(
                      color: state.style == style.name ? c.acc : c.line,
                      width: state.style == style.name ? 3 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RoomPhoto(style.img),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [Color(0xCC201E1D), Color(0x1F201E1D)],
                          ),
                        ),
                        child: SizedBox.expand(),
                      ),
                      Positioned(
                        left: 18,
                        right: 70,
                        bottom: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              style.name,
                              style: T.display(
                                20,
                                const Color(0xFFFDF7EC),
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              style.desc,
                              style: T.body(
                                12.5,
                                const Color(
                                  0xFFFDF7EC,
                                ).withValues(alpha: 0.78),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (state.style == style.name)
                        Positioned(
                          top: 14,
                          right: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: c.acc,
                              borderRadius: S.rPill,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_rounded,
                                  size: 13,
                                  color: Color(0xFFFDF7EC),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Selected',
                                  style: T.body(
                                    11,
                                    const Color(0xFFFDF7EC),
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ],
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
      footer: PrimaryButton(
        label: 'Continue',
        onTap: () => Navigator.of(context).pushNamed('/colors'),
      ),
    );
  }
}

// ─────────────────────────────────────────── step 6 · colors

class ColorsScreen extends StatelessWidget {
  const ColorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return _StepScaffold(
      progress: 0.84,
      stepLabel: 'COLORS · STEP 6 OF 7',
      title: 'Set the mood',
      blurb: 'The palette drives walls, upholstery and wood tones.',
      body: Column(
        children: [
          for (final palette in palettes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Pressable(
                onTap: () => state.set(() => state.palette = palette.name),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: S.r(24),
                    border: Border.all(
                      color: state.palette == palette.name ? c.acc : c.line,
                      width: state.palette == palette.name ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: S.r(12),
                        child: Row(
                          children: [
                            for (final swatch in palette.swatches)
                              Container(
                                width: 34,
                                height: 44,
                                color: swatch,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              palette.name,
                              style: T.body(
                                14.5,
                                c.ink,
                                weight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(palette.sub, style: T.body(12, c.ink2)),
                          ],
                        ),
                      ),
                      if (state.palette == palette.name)
                        const CheckBadge(size: 24),
                    ],
                  ),
                ),
              ),
            ),
          SurfaceCard(
            padding: const EdgeInsets.all(16),
            outlined: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Custom colors',
                      style: T.body(14.5, c.ink, weight: FontWeight.w700),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: c.accTint,
                        borderRadius: S.rPill,
                      ),
                      child: Text(
                        'Pro',
                        style: T.body(
                          11,
                          c.accDeep,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final swatch in const [
                      ('Wall', Color(0xFFF5EAD8)),
                      ('Furniture', Color(0xFFA19786)),
                      ('Accent', Color(0xFF7A8A5E)),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 18),
                        child: Column(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: swatch.$2,
                                shape: BoxShape.circle,
                                border: Border.all(color: c.line),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(swatch.$1, style: T.body(10.5, c.ink2)),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      footer: PrimaryButton(
        label: 'Continue',
        onTap: () => Navigator.of(context).pushNamed('/prefs'),
      ),
    );
  }
}

// ─────────────────────────────────────────── step 7 · preferences

class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return _StepScaffold(
      progress: 0.96,
      stepLabel: 'PREFERENCES · STEP 7 OF 7',
      title: 'Fine-tune the feel',
      blurb: 'All optional. Defaults work well.',
      bodyPadding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('LIGHTING', size: 12),
          const SizedBox(height: 11),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in lightingOptions)
                ChipPill(
                  label: option,
                  selected: state.lighting == option,
                  style: ChipStyle.accent,
                  fontSize: 13.5,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  onTap: () => state.set(() => state.lighting = option),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const SectionLabel('ATMOSPHERE', size: 12),
          const SizedBox(height: 11),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in moodOptions)
                ChipPill(
                  label: option,
                  selected: state.mood == option,
                  style: ChipStyle.accent,
                  fontSize: 13.5,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  onTap: () => state.set(() => state.mood = option),
                ),
            ],
          ),
          const SizedBox(height: 22),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SliderRow(
                  label: 'Furniture density',
                  value: state.densityLabel,
                  slider: Slider(
                    value: state.density.toDouble(),
                    min: 0,
                    max: 2,
                    divisions: 2,
                    onChanged: (v) =>
                        state.set(() => state.density = v.round()),
                  ),
                  ticks: const ['Minimal', 'Balanced', 'Full'],
                ),
                Divider(color: c.line, height: 32),
                _SliderRow(
                  label: 'Realism',
                  value: state.realismLabel,
                  slider: Slider(
                    value: state.realism.toDouble(),
                    min: 0,
                    max: 2,
                    divisions: 2,
                    onChanged: (v) =>
                        state.set(() => state.realism = v.round()),
                  ),
                ),
                Divider(color: c.line, height: 32),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Keep some existing furniture',
                            style: T.body(
                              13.5,
                              c.ink,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'AI works around pieces you already own.',
                            style: T.body(12, c.ink2, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    RoomlySwitch(
                      value: state.keepExisting,
                      onTap: () => state.set(
                        () => state.keepExisting = !state.keepExisting,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Pressable(
            onTap: () => Navigator.of(context).pushNamed('/advanced'),
            child: SurfaceCard(
              radius: 20,
              outlined: true,
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Advanced options',
                          style: T.body(
                            13.5,
                            c.ink,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Preserve architecture, AI creativity, placement',
                          style: T.body(12, c.ink2),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 18, color: c.ink2),
                ],
              ),
            ),
          ),
        ],
      ),
      footer: PrimaryButton(
        label: 'Review design',
        onTap: () => Navigator.of(context).pushNamed('/review'),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.slider,
    this.ticks,
  });

  final String label;
  final String value;
  final Widget slider;
  final List<String>? ticks;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: T.body(13.5, c.ink, weight: FontWeight.w700)),
            Text(
              value,
              style: T.body(12.5, c.accDeep, weight: FontWeight.w600),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackShape: const RoundedRectSliderTrackShape(),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
          ),
          child: slider,
        ),
        if (ticks != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final tick in ticks!)
                Text(tick, style: T.body(10.5, c.ink2)),
            ],
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────── advanced

class AdvancedScreen extends StatelessWidget {
  const AdvancedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return RoomlyScaffold(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          22,
          topInset(context, 58),
          22,
          bottomInset(context, 26),
        ),
        children: [
          Row(
            children: [
              const BackChevron(),
              const SizedBox(width: 14),
              Text(
                'Advanced',
                style: T.body(15, c.ink, weight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text('Keep what matters', style: T.display(26, c.ink)),
          const SizedBox(height: 7),
          Text(
            'Anything checked here stays exactly as photographed.',
            style: T.body(14, c.ink2, height: 1.55),
          ),
          const SizedBox(height: 20),
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Column(
              children: [
                for (final option in preserveOptions)
                  InkWell(
                    onTap: () => state.toggleIn(state.preserve, option),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: state.preserve.contains(option)
                                  ? c.acc
                                  : Colors.transparent,
                              borderRadius: S.r(8),
                              border: state.preserve.contains(option)
                                  ? null
                                  : Border.all(color: c.line, width: 2),
                            ),
                            child: state.preserve.contains(option)
                                ? const Icon(
                                    Icons.check_rounded,
                                    size: 14,
                                    color: Color(0xFFFDF7EC),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 13),
                          Text(
                            option,
                            style: T.body(
                              14,
                              c.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SurfaceCard(
            child: _SliderRow(
              label: 'AI creativity',
              value: '${state.creativity}%',
              slider: Slider(
                value: state.creativity.toDouble(),
                max: 100,
                onChanged: (v) => state.set(
                  () => state.creativity = v.round(),
                ),
              ),
              ticks: const ['Faithful', 'Adventurous'],
            ),
          ),
          const SizedBox(height: 20),
          const SectionLabel('FURNITURE PLACEMENT', size: 12),
          const SizedBox(height: 11),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final option in placementOptions)
                ChipPill(
                  label: option,
                  selected: state.placement == option,
                  style: ChipStyle.accent,
                  fontSize: 13.5,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  onTap: () => state.set(() => state.placement = option),
                ),
            ],
          ),
          const SizedBox(height: 26),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Custom placement',
                  onTap: () => Navigator.of(context).pushNamed('/placement'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SecondaryButton(
                  label: 'Done',
                  filled: true,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── custom placement

class PlacementScreen extends StatefulWidget {
  const PlacementScreen({super.key});

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  Offset _position = const Offset(88, 330);
  String _tool = '+ Add item';

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return RoomlyScaffold(
      background: const Color(0xFF131110),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RoomPhoto('entry', brightness: 0.85, saturation: 1),

          // Draggable furniture footprint.
          Positioned(
            left: _position.dx,
            top: _position.dy,
            child: GestureDetector(
              onPanUpdate: (details) =>
                  setState(() => _position += details.delta),
              child: Container(
                width: 180,
                height: 118,
                decoration: BoxDecoration(
                  color: const Color(0xFFF6A06B).withValues(alpha: 0.18),
                  borderRadius: S.r(12),
                  border: Border.all(color: const Color(0xFFF6A06B), width: 2),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC67139).withValues(alpha: 0.9),
                          borderRadius: S.rPill,
                        ),
                        child: Text(
                          'Computer Desk',
                          style: T.body(
                            12,
                            const Color(0xFFFDF7EC),
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const Positioned(left: -9, top: -9, child: _Handle()),
                    const Positioned(right: -9, bottom: -9, child: _Handle()),
                  ],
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
                  icon: Icons.chevron_left_rounded,
                  iconSize: 24,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131110).withValues(alpha: 0.5),
                    borderRadius: S.rPill,
                  ),
                  child: Text(
                    'Custom placement',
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

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                22,
                40,
                22,
                bottomInset(context, 22),
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00131110), Color(0xE6131110)],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final tool in const [
                          '+ Add item',
                          'Move',
                          'Resize',
                          'Rotate',
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: GestureDetector(
                              onTap: () => setState(() => _tool = tool),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: _tool == tool
                                      ? const Color(0xFFFDF7EC)
                                      : const Color(
                                          0xFFFDF7EC,
                                        ).withValues(alpha: 0.16),
                                  borderRadius: S.rPill,
                                ),
                                child: Text(
                                  tool,
                                  style: T.body(
                                    13,
                                    _tool == tool
                                        ? const Color(0xFF201E1D)
                                        : const Color(0xFFFDF7EC),
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: 'Apply placement',
                    height: 54,
                    lifted: false,
                    background: c.acc,
                    foreground: const Color(0xFFFDF7EC),
                    onTap: () => Navigator.of(context).pushNamed('/review'),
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

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Container(
    width: 20,
    height: 20,
    decoration: BoxDecoration(
      color: const Color(0xFFFDF7EC),
      shape: BoxShape.circle,
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
  );
}

// ─────────────────────────────────────────── review

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return RoomlyScaffold(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                SizedBox(
                  height: 300,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const RoomPhoto('entry'),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0x6B201E1D),
                              c.bg.withValues(alpha: 0),
                              c.bg,
                            ],
                            stops: const [0, 0.45, 1],
                          ),
                        ),
                        child: const SizedBox.expand(),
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
                    ],
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your design is ready',
                          style: T.display(29, c.ink),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Check the recipe, then let AI get to work.',
                          style: T.body(14, c.ink2),
                        ),
                        const SizedBox(height: 20),
                        SurfaceCard(
                          radius: 26,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Column(
                            children: [
                              _ReviewRow(
                                label: 'Room',
                                value: state.room,
                                onEdit: () => Navigator.of(
                                  context,
                                ).pushNamed('/room'),
                              ),
                              _ReviewRow(
                                label: 'Style',
                                value: state.style,
                                onEdit: () => Navigator.of(
                                  context,
                                ).pushNamed('/style'),
                              ),
                              _ReviewRow(
                                label:
                                    'Furniture · ${state.furniture.length}',
                                chips: state.furniture.toList(),
                                onEdit: () => Navigator.of(
                                  context,
                                ).pushNamed('/furniture'),
                              ),
                              _ReviewRow(
                                label: 'Decorations · ${state.decor.length}',
                                chips: state.decor.toList(),
                                onEdit: () => Navigator.of(
                                  context,
                                ).pushNamed('/decor'),
                              ),
                              _ReviewRow(
                                label: 'Colors',
                                value: state.palette,
                                onEdit: () => Navigator.of(
                                  context,
                                ).pushNamed('/colors'),
                              ),
                              _ReviewRow(
                                label: 'Lighting & mood',
                                value: '${state.lighting} · ${state.mood}',
                                divider: false,
                                onEdit: () => Navigator.of(
                                  context,
                                ).pushNamed('/prefs'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          StickyFooter(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: 'Cost: ',
                        children: [
                          TextSpan(
                            text: '1 AI credit',
                            style: T.body(
                              12,
                              c.ink,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      style: T.body(12, c.ink2),
                    ),
                    Text(
                      '${state.credits} credits remaining',
                      style: T.body(12, c.ink2),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                PrimaryButton(
                  label: 'Generate Design',
                  icon: Icons.star_border_rounded,
                  height: 58,
                  onTap: () =>
                      Navigator.of(context).pushNamed('/generating'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.label,
    this.value,
    this.chips,
    required this.onEdit,
    this.divider = true,
  });

  final String label;
  final String? value;
  final List<String>? chips;
  final VoidCallback onEdit;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: c.line)) : null,
      ),
      child: Row(
        crossAxisAlignment: chips == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: T.body(11.5, c.ink2)),
                if (value != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    value!,
                    style: T.body(14.5, c.ink, weight: FontWeight.w700),
                  ),
                ],
                if (chips != null) ...[
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final chip in chips!)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: c.card2,
                            borderRadius: S.rPill,
                          ),
                          child: Text(
                            chip,
                            style: T.body(
                              12,
                              c.ink,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onEdit,
            child: Text(
              'Edit',
              style: T.body(12.5, c.accDeep, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── furniture detail sheet

/// Optional per-item detail, opened from the check badge on a selected
/// furniture tile.
Future<void> showFurnitureDetailSheet(BuildContext context, String item) {
  final c = RoomlyTheme.of(context);
  final state = AppState.read(context);

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) => RoomlyTheme(
      colors: c,
      child: AppStateScope(
        notifier: state,
        child: AnimatedBuilder(
          animation: state,
          builder: (context, _) => Container(
            decoration: BoxDecoration(
              color: c.bg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(32),
              ),
            ),
            padding: EdgeInsets.fromLTRB(
              22,
              14,
              22,
              28 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: c.card2,
                      borderRadius: S.rPill,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(item, style: T.display(22, c.ink)),
                    const SizedBox(width: 10),
                    Text('optional detail', style: T.body(12, c.ink2)),
                  ],
                ),
                const SizedBox(height: 18),
                const SectionLabel('STYLE'),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in sheetStyleOptions)
                      ChipPill(
                        label: option,
                        selected: state.sheetStyle == option,
                        style: ChipStyle.accent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        onTap: () =>
                            state.set(() => state.sheetStyle = option),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                const SectionLabel('MATERIAL'),
                const SizedBox(height: 9),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option in sheetMaterialOptions)
                      ChipPill(
                        label: option,
                        selected: state.sheetMaterial == option,
                        style: ChipStyle.accent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        onTap: () =>
                            state.set(() => state.sheetMaterial = option),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                const SectionLabel('COLOR'),
                const SizedBox(height: 11),
                Row(
                  children: [
                    for (final swatch in sheetColorOptions)
                      Padding(
                        padding: const EdgeInsets.only(right: 14),
                        child: GestureDetector(
                          onTap: () =>
                              state.set(() => state.sheetColor = swatch.key),
                          child: Column(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: swatch.value,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: state.sheetColor == swatch.key
                                        ? c.acc
                                        : c.line,
                                    width: state.sheetColor == swatch.key
                                        ? 2
                                        : 1,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                swatch.key,
                                style: T.body(10.5, c.ink2),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                SecondaryButton(
                  label: 'Save details',
                  filled: true,
                  onTap: () => Navigator.of(sheetContext).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
