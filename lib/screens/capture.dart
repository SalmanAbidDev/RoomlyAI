import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/shell.dart';

// ─────────────────────────────────────────── step 1 · room photo

class RoomPhotoScreen extends StatelessWidget {
  const RoomPhotoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return RoomlyScaffold(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: MediaQuery.sizeOf(context).height,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              topInset(context, 58),
              22,
              bottomInset(context, 26),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StepHeader(
                  progress: 0.14,
                  label: 'PHOTO · STEP 1 OF 7',
                ),
                const SizedBox(height: 24),
                Text(
                  "Let's start with your room",
                  style: T.display(28, c.ink),
                ),
                const SizedBox(height: 8),
                Text(
                  'Take a photo or upload an existing one.',
                  style: T.body(14.5, c.ink2, height: 1.55),
                ),
                const SizedBox(height: 22),
                Pressable(
                  onTap: () => Navigator.of(context).pushNamed('/camera'),
                  child: Container(
                    height: 216,
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: S.r(28),
                      border: Border.all(color: c.line, width: 2),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: c.accTint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.photo_camera_outlined,
                            size: 26,
                            color: c.accDeep,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Take photo',
                          style: T.body(15, c.ink, weight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Point at the widest wall of the room',
                          style: T.body(12.5, c.ink2),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Pressable(
                        onTap: () =>
                            Navigator.of(context).pushNamed('/preview'),
                        child: Container(
                          height: 54,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: S.rPill,
                            border: Border.all(color: c.line),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 17,
                                color: c.acc,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Gallery',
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
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SecondaryButton(
                        label: 'Use example room',
                        onTap: () =>
                            Navigator.of(context).pushNamed('/preview'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                  decoration: BoxDecoration(
                    color: c.acc2Tint,
                    borderRadius: S.r(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionLabel(
                        'PHOTO TIPS',
                        color: c.isDark ? c.acc2 : const Color(0xFF56633F),
                        size: 12,
                      ),
                      const SizedBox(height: 12),
                      for (final tip in const [
                        'Keep the room well lit',
                        'Capture the entire room, corner to corner',
                        'Avoid blurry photos',
                        'Hold the camera straight and level',
                      ])
                        _Bullet(tip),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Center(
                  child: GhostButton(
                    label: 'View camera permission state →',
                    size: 12.5,
                    onTap: () =>
                        Navigator.of(context).pushNamed('/perm_camera'),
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

/// Sage bullet used in the photo-tips and unusable-photo panels.
class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final ink = c.isDark ? c.ink : const Color(0xFF3D472B);
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: c.isDark ? c.acc2 : const Color(0xFF7A8A5E),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(child: Text(text, style: T.body(13, ink, height: 1.4))),
        ],
      ),
    );
  }
}

/// Shared by the photo-tips card and the `/err_photo` screen.
class TipsPanel extends StatelessWidget {
  const TipsPanel({super.key, required this.tips, this.title});

  final List<String> tips;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 7),
      decoration: BoxDecoration(color: c.acc2Tint, borderRadius: S.r(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            SectionLabel(
              title!,
              color: c.isDark ? c.acc2 : const Color(0xFF56633F),
              size: 12,
            ),
            const SizedBox(height: 12),
          ],
          for (final tip in tips) _Bullet(tip),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── camera permission

class CameraPermissionScreen extends StatelessWidget {
  const CameraPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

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
            Center(
              child: Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: c.accTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.photo_camera_outlined,
                  size: 44,
                  color: c.accDeep,
                ),
              ),
            ),
            const SizedBox(height: 26),
            Text(
              'Roomly needs your camera',
              textAlign: TextAlign.center,
              style: T.display(26, c.ink),
            ),
            const SizedBox(height: 10),
            Text(
              'So you can photograph the room you want redesigned. We never '
              'upload anything until you tap Generate.',
              textAlign: TextAlign.center,
              style: T.body(14.5, c.ink2, height: 1.6),
            ),
            const SizedBox(height: 26),
            PrimaryButton(
              label: 'Allow camera access',
              onTap: () =>
                  Navigator.of(context).pushReplacementNamed('/camera'),
            ),
            const SizedBox(height: 6),
            Center(
              child: GhostButton(
                label: 'Choose from photos instead',
                onTap: () =>
                    Navigator.of(context).pushReplacementNamed('/preview'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────── camera viewfinder

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RoomlyScaffold(
      background: const Color(0xFF131110),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RoomPhoto('entry', brightness: 0.82, saturation: 1),

          // Framing guide.
          Positioned(
            left: 26,
            right: 26,
            top: 150,
            bottom: 250,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: S.r(20),
                    border: Border.all(
                      color: const Color(0xFFFDF7EC).withValues(alpha: 0.55),
                      width: 1.5,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -30,
                  child: Text(
                    'Fit the whole room inside the frame',
                    textAlign: TextAlign.center,
                    style: T.body(
                      11.5,
                      const Color(0xFFFDF7EC).withValues(alpha: 0.8),
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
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
                const Spacer(),
                const GlassIconButton(
                  icon: Icons.bolt_rounded,
                  color: Color(0xFFF6A06B),
                  onTap: null,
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
                26,
                40,
                26,
                bottomInset(context, 34),
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x00131110), Color(0xD1131110)],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _mode('Wide', false),
                      _mode('Room', true),
                      _mode('Detail', false),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () =>
                            Navigator.of(context).pushNamed('/preview'),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: S.r(14),
                            border: Border.all(
                              color: const Color(
                                0xFFFDF7EC,
                              ).withValues(alpha: 0.7),
                              width: 2,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: const RoomPhoto('bedroom'),
                        ),
                      ),
                      Pressable(
                        onTap: () =>
                            Navigator.of(context).pushNamed('/preview'),
                        child: Container(
                          width: 76,
                          height: 76,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFFFDF7EC,
                            ).withValues(alpha: 0.25),
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            width: 62,
                            height: 62,
                            decoration: const BoxDecoration(
                              color: Color(0xFFFDF7EC),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFFFDF7EC,
                          ).withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.flip_camera_ios_outlined,
                          size: 22,
                          color: Color(0xFFFDF7EC),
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

  Widget _mode(String label, bool active) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 5),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: active ? const Color(0xFFFDF7EC) : Colors.transparent,
      borderRadius: S.rPill,
    ),
    child: Text(
      label,
      style: T.body(
        12,
        active
            ? const Color(0xFF201E1D)
            : const Color(0xFFFDF7EC).withValues(alpha: 0.5),
        weight: active ? FontWeight.w700 : FontWeight.w600,
      ),
    ),
  );
}

// ─────────────────────────────────────────── photo preview

class PhotoPreviewScreen extends StatelessWidget {
  const PhotoPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);

    return RoomlyScaffold(
      background: const Color(0xFF131110),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RoomPhoto('entry', saturation: 1),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x80131110),
                  Color(0x00131110),
                  Color(0x00131110),
                  Color(0xE0131110),
                ],
                stops: [0, 0.28, 0.55, 1],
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
            top: topInset(context, 58),
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF7A8A5E).withValues(alpha: 0.9),
                  borderRadius: S.rPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: Color(0xFFFDF7EC),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      'Room detected · great photo',
                      style: T.body(
                        12,
                        const Color(0xFFFDF7EC),
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            left: 22,
            right: 22,
            bottom: bottomInset(context, 34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF7EC).withValues(alpha: 0.1),
                    borderRadius: S.r(22),
                    border: Border.all(
                      color: const Color(0xFFFDF7EC).withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Walls, windows and flooring detected',
                        style: T.body(
                          13,
                          const Color(0xFFFDF7EC),
                          weight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'AI will keep the architecture and camera angle '
                        'exactly as they are.',
                        style: T.body(
                          12,
                          const Color(0xFFFDF7EC).withValues(alpha: 0.68),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _glassAction(
                      context,
                      'Retake',
                      () => Navigator.of(context).pushNamed('/camera'),
                    ),
                    const SizedBox(width: 10),
                    _glassAction(
                      context,
                      'Crop',
                      () => Navigator.of(context).pushNamed('/err_photo'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Continue',
                        height: 54,
                        lifted: false,
                        background: c.acc,
                        foreground: const Color(0xFFFDF7EC),
                        onTap: () => Navigator.of(context).pushNamed('/room'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassAction(BuildContext context, String label, VoidCallback onTap) {
    return Pressable(
      onTap: onTap,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFFDF7EC).withValues(alpha: 0.14),
          borderRadius: S.rPill,
        ),
        child: Text(
          label,
          style: T.body(
            14,
            const Color(0xFFFDF7EC),
            weight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
