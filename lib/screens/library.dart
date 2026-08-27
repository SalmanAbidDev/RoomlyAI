import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/shell.dart';

// ─────────────────────────────────────────── my designs

class MyDesignsScreen extends StatelessWidget {
  const MyDesignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);
    final visible = state.filteredDesigns;

    return RoomlyScaffold(
      tab: NavTab.designs,
      child: ListView(
        padding: EdgeInsets.only(top: topInset(context, 62), bottom: 26),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('My Designs', style: T.display(29, c.ink)),
                RoundIconButton(
                  icon: Icons.sort_rounded,
                  size: 36,
                  iconSize: 17,
                  foreground: c.ink2,
                  onTap: () =>
                      Navigator.of(context).pushNamed('/empty_designs'),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 6),
              children: [
                for (final tab in designTabs)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChipPill(
                      label: tab,
                      selected: state.designTab == tab,
                      style: ChipStyle.ink,
                      onTap: () => state.set(() => state.designTab = tab),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 0),
            child: visible.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60),
                    child: Center(
                      child: Text(
                        'Nothing in this tab yet.',
                        style: T.body(14, c.ink2),
                      ),
                    ),
                  )
                : MasonryTwoColumn(
                    heights: [
                      for (final design in visible) design.height + 58,
                    ],
                    children: [
                      for (final design in visible)
                        _DesignGridCard(design: design),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _DesignGridCard extends StatelessWidget {
  const _DesignGridCard({required this.design});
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
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: S.r(24),
          boxShadow: S.sm(c.isDark),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: design.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RoomPhoto(design.img),
                  Positioned(
                    top: 9,
                    right: 9,
                    child: FavouriteButton(designId: design.id, size: 30),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(13, 11, 13, 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    design.room,
                    style: T.body(13.5, c.ink, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${design.style} · ${design.date}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.body(11.5, c.ink2),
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

// ─────────────────────────────────────────── design details

class DesignDetailsScreen extends StatelessWidget {
  const DesignDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);
    final design = state.openDesign;

    return RoomlyScaffold(
      child: ListView(
        padding: EdgeInsets.only(bottom: bottomInset(context, 30)),
        children: [
          SizedBox(
            height: 420,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RoomPhoto(design.img, saturation: 1),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x73201E1D),
                        Color(0x00201E1D),
                        Color(0x33201E1D),
                      ],
                      stops: [0, 0.4, 1],
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
                Positioned(
                  top: topInset(context, 58),
                  left: 18,
                  child: GlassIconButton(
                    icon: Icons.chevron_left_rounded,
                    iconSize: 24,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                ),
                Positioned(
                  top: topInset(context, 58),
                  right: 18,
                  child: Row(
                    children: [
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
                    ],
                  ),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -30),
            child: Container(
              decoration: BoxDecoration(
                color: c.bg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(design.room, style: T.display(25, c.ink)),
                            const SizedBox(height: 4),
                            Text(
                              '${design.style} · created ${design.date}',
                              style: T.body(13, c.ink2),
                            ),
                          ],
                        ),
                      ),
                      FavouriteButton(
                        designId: design.id,
                        size: 40,
                        onLight: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _BeforeAfterThumb(
                          label: 'BEFORE',
                          image: design.before,
                          labelColor: c.ink2,
                          desaturate: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _BeforeAfterThumb(
                          label: 'AFTER',
                          image: design.img,
                          labelColor: c.acc,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SurfaceCard(
                    child: Column(
                      children: [
                        _MetaRow('Room', design.room),
                        _MetaRow('Style', design.style),
                        _MetaRow('Palette', state.palette),
                        _MetaRow(
                          'Furniture',
                          state.furnitureSummary,
                          divider: false,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SizedBox(
                        width: 150,
                        child: SecondaryButton(
                          label: 'Edit design',
                          filled: true,
                          height: 50,
                          onTap: () =>
                              Navigator.of(context).pushNamed('/editmode'),
                        ),
                      ),
                      SizedBox(
                        width: 150,
                        child: SecondaryButton(
                          label: 'Create similar',
                          height: 50,
                          onTap: () =>
                              Navigator.of(context).pushNamed('/create'),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: SecondaryButton(
                          label: 'Duplicate',
                          height: 50,
                          onTap: () => state.flash('Design duplicated'),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: SecondaryButton(
                          label: 'Download',
                          height: 50,
                          onTap: () => state.flash('Saved to your photos'),
                        ),
                      ),
                      GhostButton(
                        label: 'Delete',
                        color: c.danger,
                        onTap: () =>
                            Navigator.of(context).pushReplacementNamed(
                              '/designs',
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

class _BeforeAfterThumb extends StatelessWidget {
  const _BeforeAfterThumb({
    required this.label,
    required this.image,
    required this.labelColor,
    this.desaturate = false,
  });

  final String label;
  final String image;
  final Color labelColor;
  final bool desaturate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: T.body(
            10,
            labelColor,
            weight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: S.r(18),
          child: SizedBox(
            height: 104,
            child: RoomPhoto(image, saturation: desaturate ? 0.5 : 1),
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow(this.label, this.value, {this.divider = true});
  final String label;
  final String value;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: c.line)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.body(13, c.ink2)),
          const Spacer(),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 190),
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: T.body(13, c.ink, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── favorites

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);
    final favourites = state.favouriteDesigns;

    return RoomlyScaffold(
      tab: NavTab.favorites,
      child: ListView(
        padding: EdgeInsets.fromLTRB(22, topInset(context, 62), 22, 26),
        children: [
          Text('Favorites', style: T.display(29, c.ink)),
          const SizedBox(height: 5),
          Text('Your inspiration board.', style: T.body(13, c.ink2)),
          const SizedBox(height: 18),
          if (favourites.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 60),
              child: Center(
                child: Text(
                  'Tap the heart on any design to keep it here.',
                  textAlign: TextAlign.center,
                  style: T.body(14, c.ink2),
                ),
              ),
            )
          else
            MasonryTwoColumn(
              heights: [for (final _ in favourites) 210],
              children: [
                for (final design in favourites)
                  _FavouriteCard(design: design),
              ],
            ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: GhostButton(
              label: 'View empty state →',
              size: 12.5,
              onTap: () => Navigator.of(context).pushNamed('/empty_favs'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavouriteCard extends StatelessWidget {
  const _FavouriteCard({required this.design});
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
        decoration: BoxDecoration(
          borderRadius: S.r(24),
          boxShadow: S.sm(c.isDark),
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 210,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RoomPhoto(design.img),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 90,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00201E1D), Color(0xC7201E1D)],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      design.room,
                      style: T.body(
                        13,
                        const Color(0xFFFDF7EC),
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      design.style,
                      style: T.body(
                        11,
                        const Color(0xFFFDF7EC).withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 9,
                right: 9,
                child: FavouriteButton(designId: design.id, size: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────── inspiration

class InspirationScreen extends StatefulWidget {
  const InspirationScreen({super.key});

  @override
  State<InspirationScreen> createState() => _InspirationScreenState();
}

class _InspirationScreenState extends State<InspirationScreen> {
  String _filter = inspirationFilters.first;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return RoomlyScaffold(
      tab: NavTab.home,
      child: ListView(
        padding: EdgeInsets.only(top: topInset(context, 62), bottom: 26),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Inspiration', style: T.display(29, c.ink)),
                const SizedBox(height: 5),
                Text(
                  'Rooms made with Roomly AI. Borrow any recipe.',
                  style: T.body(13, c.ink2),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 6),
              children: [
                for (final filter in inspirationFilters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChipPill(
                      label: filter,
                      selected: _filter == filter,
                      style: ChipStyle.ink,
                      onTap: () => setState(() => _filter = filter),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
            child: Column(
              children: [
                for (final design in designs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: S.r(28),
                        boxShadow: S.sm(c.isDark),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          SizedBox(
                            height: 210,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                RoomPhoto(design.img),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: FavouriteButton(
                                    designId: design.id,
                                    size: 34,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        design.style,
                                        style: T.body(
                                          15,
                                          c.ink,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        design.room,
                                        style: T.body(12.5, c.ink2),
                                      ),
                                    ],
                                  ),
                                ),
                                Pressable(
                                  onTap: () {
                                    state.set(
                                      () => state.style = design.style,
                                    );
                                    Navigator.of(context).pushNamed('/create');
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 11,
                                    ),
                                    decoration: BoxDecoration(
                                      color: c.acc,
                                      borderRadius: S.rPill,
                                    ),
                                    child: Text(
                                      'Try this style',
                                      style: T.body(
                                        13,
                                        c.onAcc,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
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
        ],
      ),
    );
  }
}
