import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/tokens.dart';

/// The prototype draws its own 52px status bar inside a 390×844 shell, so its
/// `top` offsets are measured from above that strip. On a real device the OS
/// owns it, so discount it and re-base on the live inset.
double topInset(BuildContext context, double designTop) {
  final safe = MediaQuery.paddingOf(context).top;
  return safe + (designTop - 47).clamp(0, double.infinity);
}

/// The prototype draws no bottom system bar at all, so its `bottom` offsets are
/// true distances from the screen edge. Keep them and add whatever the OS
/// reserves — a gesture pill, or the much taller three-button navigation bar.
/// This matches [StickyFooter], which insets the same way.
double bottomInset(BuildContext context, double designBottom) {
  return MediaQuery.paddingOf(context).bottom + designBottom;
}

/// Interior photography. The prototype runs every photo through a `--wash`
/// filter plus optional per-screen tweaks; [scrim] and [saturation] stand in
/// for those.
class RoomPhoto extends StatelessWidget {
  const RoomPhoto(
    this.name, {
    super.key,
    this.fit = BoxFit.cover,
    this.scrim,
    this.saturation = 0.9,
    this.brightness = 1.0,
    this.alignment = Alignment.center,
  });

  final String name;
  final BoxFit fit;
  final Color? scrim;
  final double saturation;
  final double brightness;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      'assets/photos/$name.jpg',
      fit: fit,
      alignment: alignment,
      width: double.infinity,
      height: double.infinity,
    );

    if (saturation != 1.0 || brightness != 1.0) {
      image = ColorFiltered(
        colorFilter: ColorFilter.matrix(
          _saturationBrightness(saturation, brightness),
        ),
        child: image,
      );
    }

    if (scrim != null) {
      image = Stack(
        fit: StackFit.expand,
        children: [image, ColoredBox(color: scrim!)],
      );
    }
    return image;
  }

  static List<double> _saturationBrightness(double s, double b) {
    const lr = 0.2126, lg = 0.7152, lb = 0.0722;
    final sr = (1 - s) * lr, sg = (1 - s) * lg, sb = (1 - s) * lb;
    return <double>[
      (sr + s) * b, sg * b, sb * b, 0, 0, //
      sr * b, (sg + s) * b, sb * b, 0, 0,
      sr * b, sg * b, (sb + s) * b, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }
}

/// A 38px round button — the back chevron and every floating glass control.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 38,
    this.iconSize = 18,
    this.background,
    this.foreground,
    this.border,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final Color? background;
  final Color? foreground;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Semantics(
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: size * 0.7,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background ?? c.card,
            shape: BoxShape.circle,
            border: Border.all(color: border ?? c.line),
          ),
          child: Icon(
            icon,
            size: iconSize,
            color: foreground ?? c.ink,
          ),
        ),
      ),
    );
  }
}

/// Back chevron used at the top of every pushed screen.
class BackChevron extends StatelessWidget {
  const BackChevron({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RoundIconButton(
    icon: Icons.chevron_left_rounded,
    iconSize: 24,
    onTap: onTap ?? () => Navigator.of(context).maybePop(),
  );
}

/// Glass control over photography — dark translucent pill with a light icon.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 38,
    this.iconSize = 18,
    this.color = const Color(0xFFFDF7EC),
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final Color color;

  @override
  Widget build(BuildContext context) => RoundIconButton(
    icon: icon,
    onTap: onTap,
    size: size,
    iconSize: iconSize,
    background: const Color(0xFF131110).withValues(alpha: 0.5),
    foreground: color,
    border: Colors.transparent,
  );
}

/// The 56px filled CTA that closes almost every screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 56,
    this.lifted = true,
    this.background,
    this.foreground,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;
  final bool lifted;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return _Pressable(
      onTap: onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background ?? c.acc,
          borderRadius: S.rPill,
          boxShadow: lifted && !c.isDark ? S.accent(0.24) : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 19, color: foreground ?? c.onAcc),
              const SizedBox(width: 9),
            ],
            Text(
              label,
              style: T.body(
                15,
                foreground ?? c.onAcc,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined counterpart — "Try another", "Edit design", "See plans".
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.height = 54,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onTap;
  final double height;

  /// `filled` swaps to the ink-on-bg treatment used for "Done" / "Edit design".
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return _Pressable(
      onTap: onTap,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? c.ink : c.card,
          borderRadius: S.rPill,
          border: filled ? null : Border.all(color: c.line),
        ),
        child: Text(
          label,
          style: T.body(
            14,
            filled ? c.bg : c.ink,
            weight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// Text-only tertiary action, e.g. "Choose from photos instead".
class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    required this.onTap,
    this.color,
    this.size = 14,
  });

  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: S.rPill,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: T.body(size, color ?? c.ink2, weight: FontWeight.w600),
        ),
      ),
    );
  }
}

/// Selectable pill. Used for categories, lighting, mood, decor and filters.
class ChipPill extends StatelessWidget {
  const ChipPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.style = ChipStyle.tinted,
    this.leading,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
    this.fontSize = 13,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final ChipStyle style;
  final Widget? leading;
  final EdgeInsets padding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    final (Color bg, Color fg, Color ring) = switch (style) {
      // Category tabs invert to solid ink when active.
      ChipStyle.ink => selected
          ? (c.ink, c.bg, Colors.transparent)
          : (c.card, c.ink2, c.line),
      // Preference chips fill with the accent.
      ChipStyle.accent => selected
          ? (c.acc, c.onAcc, Colors.transparent)
          : (c.card, c.ink2, c.line),
      // Multi-select chips get an accent tint plus a 2px ring.
      ChipStyle.tinted => selected
          ? (c.accTint, c.ink, c.acc)
          : (c.card, c.ink, c.line),
    };

    return _Pressable(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: S.rPill,
          border: Border.all(
            color: ring,
            width: style == ChipStyle.tinted && selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 8)],
            Text(
              label,
              style: T.body(fontSize, fg, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

enum ChipStyle { ink, accent, tinted }

/// Uppercase section eyebrow — "APPEARANCE", "BUY CREDITS", "REFINE".
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color, this.size = 11.5});
  final String text;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Text(text, style: T.eyebrow(color ?? c.ink2, size: size));
  }
}

/// Back chevron + progress bar + "ROOM · STEP 2 OF 7" caption.
class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.progress, required this.label});

  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Row(
      children: [
        const BackChevron(),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: S.rPill,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: c.card2,
                  valueColor: AlwaysStoppedAnimation(c.acc),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: T.body(
                  10.5,
                  c.ink2,
                  weight: FontWeight.w600,
                  letterSpacing: 0.63,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Rounded surface used for settings groups and info cards.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 24,
    this.outlined = false,
    this.color,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final bool outlined;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: S.r(radius),
        border: outlined ? Border.all(color: c.line) : null,
      ),
      child: child,
    );
  }
}

/// A settings row: label, optional trailing value, chevron.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.label,
    this.value,
    this.onTap,
    this.divider = true,
    this.chevron = true,
    this.labelColor,
  });

  final String label;
  final String? value;
  final VoidCallback? onTap;
  final bool divider;
  final bool chevron;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          border: divider
              ? Border(bottom: BorderSide(color: c.line))
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: T.body(
                  14,
                  labelColor ?? c.ink,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            if (value != null)
              Text(value!, style: T.body(13, c.ink2))
            else if (chevron)
              Icon(Icons.chevron_right_rounded, size: 18, color: c.ink2),
          ],
        ),
      ),
    );
  }
}

/// The accent pill toggle used for "Keep some existing furniture".
class RoomlySwitch extends StatelessWidget {
  const RoomlySwitch({super.key, required this.value, required this.onTap});
  final bool value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 28,
        decoration: BoxDecoration(
          color: value ? c.acc : c.card2,
          borderRadius: S.rPill,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.all(2),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: c.bg,
              shape: BoxShape.circle,
              boxShadow: S.sm(c.isDark),
            ),
          ),
        ),
      ),
    );
  }
}

/// Read-only switch for the notification rows on Settings.
class StaticSwitch extends StatelessWidget {
  const StaticSwitch({super.key, required this.value});
  final bool value;

  @override
  Widget build(BuildContext context) =>
      RoomlySwitch(value: value, onTap: null);
}

/// Accent-filled circular check badge shown on selected room / style tiles.
class CheckBadge extends StatelessWidget {
  const CheckBadge({super.key, this.size = 26});
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.acc, shape: BoxShape.circle),
      child: Icon(
        Icons.check_rounded,
        size: size * 0.56,
        color: const Color(0xFFFDF7EC),
      ),
    );
  }
}

/// Heart button on every design card.
class FavouriteButton extends StatelessWidget {
  const FavouriteButton({
    super.key,
    required this.designId,
    this.size = 32,
    this.onLight = true,
  });

  final String designId;
  final double size;

  /// Cards over photography use a light disc; the details header uses the card.
  final bool onLight;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);
    final active = state.isFavourite(designId);
    return GestureDetector(
      onTap: () => state.toggleFavourite(designId),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: onLight
              ? const Color(0xFFFDF7EC).withValues(alpha: 0.9)
              : c.card,
          shape: BoxShape.circle,
          border: onLight ? null : Border.all(color: c.line),
        ),
        child: Icon(
          active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: size * 0.5,
          color: c.acc,
        ),
      ),
    );
  }
}

/// Sticky footer: a gradient fade into the page background behind a CTA.
class StickyFooter extends StatelessWidget {
  const StickyFooter({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(22, 16, 22, 22),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Container(
      padding: padding.copyWith(
        bottom: padding.bottom + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.bg.withValues(alpha: 0), c.bg],
          stops: const [0, 0.3],
        ),
      ),
      child: child,
    );
  }
}

/// Shimmering placeholder block for the loading skeleton.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.radius = 999,
  });

  final double width;
  final double height;
  final double radius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value * 2 - 1;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: S.r(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(t - 1, 0),
              end: Alignment(t + 1, 0),
              colors: [c.card2, c.card, c.card2],
              stops: const [0.25, 0.5, 0.75],
            ),
          ),
        );
      },
    );
  }
}

/// Toast pill anchored above the tab bar.
class ToastBar extends StatelessWidget {
  const ToastBar({super.key, required this.message, required this.bottom});
  final String message;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Positioned(
      left: 18,
      right: 18,
      bottom: bottom,
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          key: ValueKey(message),
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 14),
              child: child,
            ),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: c.ink,
              borderRadius: S.rPill,
              boxShadow: S.lg(c.isDark),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_rounded, size: 17, color: c.acc),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    message,
                    style: T.body(13.5, c.bg, weight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Scale-on-press wrapper matching the prototype's `style-active` transforms.
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}

/// Public alias so screens can reuse the press feedback on bespoke surfaces.
class Pressable extends StatelessWidget {
  const Pressable({super.key, required this.child, required this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      _Pressable(onTap: onTap, child: child);
}
