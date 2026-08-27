import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/tokens.dart';
import 'common.dart';

/// Screens that keep the tab bar. Mirrors `NAVSCREENS` in the prototype.
enum NavTab { home, designs, create, favorites, profile }

/// Every screen sits in one of these. Handles the page background, the toast
/// overlay and — for the five tabbed destinations — the bottom bar.
class RoomlyScaffold extends StatelessWidget {
  const RoomlyScaffold({
    super.key,
    required this.child,
    this.tab,
    this.background,
    this.extendBehindBar = false,
  });

  final Widget child;
  final NavTab? tab;

  /// Immersive screens (camera, result, generating) paint their own dark bed.
  final Color? background;
  final bool extendBehindBar;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);
    final toast = state.toast;

    return Scaffold(
      backgroundColor: background ?? c.bg,
      body: Stack(
        children: [
          Positioned.fill(child: child),
          if (toast != null)
            ToastBar(
              message: toast,
              bottom: tab == null
                  ? 40 + MediaQuery.paddingOf(context).bottom
                  : 104,
            ),
        ],
      ),
      bottomNavigationBar: tab == null ? null : RoomlyTabBar(current: tab!),
    );
  }
}

class RoomlyTabBar extends StatelessWidget {
  const RoomlyTabBar({super.key, required this.current});
  final NavTab current;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        18,
        10,
        18,
        6 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: c.bg,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _tab(context, NavTab.home, Icons.home_outlined, 'Home', '/home'),
          _tab(
            context,
            NavTab.designs,
            Icons.dashboard_outlined,
            'Designs',
            '/designs',
          ),
          _createTab(context),
          _tab(
            context,
            NavTab.favorites,
            Icons.favorite_border_rounded,
            'Favorites',
            '/favorites',
          ),
          _tab(
            context,
            NavTab.profile,
            Icons.person_outline_rounded,
            'Profile',
            '/profile',
          ),
        ],
      ),
    );
  }

  Widget _tab(
    BuildContext context,
    NavTab tab,
    IconData icon,
    String label,
    String route,
  ) {
    final c = RoomlyTheme.of(context);
    final active = tab == current;
    final color = active ? c.acc : c.ink2;
    return Expanded(
      child: InkResponse(
        onTap: active
            ? null
            : () => Navigator.of(context).pushReplacementNamed(route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 5),
              Text(
                label,
                style: T.body(10, color, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _createTab(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Expanded(
      child: Pressable(
        onTap: () => Navigator.of(context).pushNamed('/create'),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: c.acc,
                  shape: BoxShape.circle,
                  boxShadow: c.isDark ? null : S.accent(0.32),
                ),
                child: Icon(Icons.add_rounded, size: 24, color: c.onAcc),
              ),
              const SizedBox(height: 5),
              Text(
                'Create',
                style: T.body(10, c.acc, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two-column masonry, the Flutter stand-in for the prototype's CSS
/// `column-count: 2`. Children are dealt to whichever column is shorter, so
/// the staggered rhythm of the design grid survives.
class MasonryTwoColumn extends StatelessWidget {
  const MasonryTwoColumn({
    super.key,
    required this.children,
    required this.heights,
    this.gap = 12,
  });

  final List<Widget> children;

  /// Intrinsic height of each child, used only to balance the columns.
  final List<double> heights;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final left = <Widget>[];
    final right = <Widget>[];
    var leftHeight = 0.0;
    var rightHeight = 0.0;

    for (var i = 0; i < children.length; i++) {
      final h = i < heights.length ? heights[i] : 180.0;
      if (leftHeight <= rightHeight) {
        left.add(children[i]);
        leftHeight += h + gap;
      } else {
        right.add(children[i]);
        rightHeight += h + gap;
      }
    }

    Widget column(List<Widget> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          Padding(
            padding: EdgeInsets.only(bottom: gap),
            child: item,
          ),
      ],
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: column(left)),
        SizedBox(width: gap),
        Expanded(child: column(right)),
      ],
    );
  }
}
