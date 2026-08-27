import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/shell.dart';

// ─────────────────────────────────────────── profile

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    return RoomlyScaffold(
      tab: NavTab.profile,
      child: ListView(
        padding: EdgeInsets.fromLTRB(22, topInset(context, 62), 22, 26),
        children: [
          Row(
            children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.acc2,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  'M',
                  style: T.body(24, c.onAcc, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Maya Lindqvist', style: T.display(22, c.ink)),
                    const SizedBox(height: 2),
                    Text('maya@studiolind.se', style: T.body(13, c.ink2)),
                  ],
                ),
              ),
              RoundIconButton(
                icon: Icons.settings_outlined,
                foreground: c.ink2,
                onTap: () => Navigator.of(context).pushNamed('/settings'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Current plan',
                  value: state.plan,
                  background: c.ink,
                  foreground: c.bg,
                  onTap: () =>
                      Navigator.of(context).pushNamed('/subscription'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'AI credits',
                  value: '${state.credits}',
                  background: c.accTint,
                  foreground: c.accDeep,
                  onTap: () => Navigator.of(context).pushNamed('/credits'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const SectionLabel('ACCOUNT'),
          const SizedBox(height: 10),
          SurfaceCard(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SettingRow(label: 'Personal information', onTap: () {}),
                SettingRow(
                  label: 'Subscription',
                  onTap: () =>
                      Navigator.of(context).pushNamed('/subscription'),
                ),
                SettingRow(
                  label: 'AI credits',
                  divider: false,
                  onTap: () => Navigator.of(context).pushNamed('/credits'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('PREFERENCES'),
          const SizedBox(height: 10),
          SurfaceCard(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SettingRow(
                  label: 'Appearance',
                  value: state.themeLabel,
                  onTap: () => Navigator.of(context).pushNamed('/settings'),
                ),
                SettingRow(
                  label: 'Notifications',
                  onTap: () => Navigator.of(context).pushNamed('/settings'),
                ),
                SettingRow(
                  label: 'Default style',
                  value: state.style,
                  onTap: () => Navigator.of(context).pushNamed('/style'),
                ),
                SettingRow(
                  label: 'Default palette',
                  value: state.palette,
                  divider: false,
                  onTap: () => Navigator.of(context).pushNamed('/colors'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('SUPPORT'),
          const SizedBox(height: 10),
          SurfaceCard(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SettingRow(
                  label: 'Help center',
                  onTap: () => Navigator.of(context).pushNamed('/help'),
                ),
                SettingRow(
                  label: 'FAQ',
                  onTap: () => Navigator.of(context).pushNamed('/help'),
                ),
                SettingRow(
                  label: 'Rate the app',
                  divider: false,
                  onTap: () => state.flash('Share sheet opened'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Privacy Policy', style: T.body(12, c.ink2)),
              const SizedBox(width: 18),
              Text('Terms of Service', style: T.body(12, c.ink2)),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final String value;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(color: background, borderRadius: S.r(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: T.body(11.5, foreground.withValues(alpha: 0.75)),
          ),
          const SizedBox(height: 4),
          Text(value, style: T.display(21, foreground)),
        ],
      ),
    ),
  );
}

// ─────────────────────────────────────────── subscription

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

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
          bottomInset(context, 30),
        ),
        children: [
          const Align(alignment: Alignment.centerLeft, child: BackChevron()),
          const SizedBox(height: 22),
          Text('Design without limits.', style: T.display(30, c.ink)),
          const SizedBox(height: 8),
          Text(
            'Higher quality generation, AI editing and no watermark.',
            style: T.body(14, c.ink2, height: 1.55),
          ),
          const SizedBox(height: 24),
          SurfaceCard(
            radius: 26,
            outlined: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PlanHeader(name: 'Free', price: '€0'),
                const SizedBox(height: 8),
                Text(
                  '3 designs / month\nStandard quality\nSave designs',
                  style: T.body(13, c.ink2, height: 1.7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: c.ink,
                  borderRadius: S.r(26),
                  boxShadow: S.lg(c.isDark),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Pro', style: T.display(21, c.bg)),
                        Text.rich(
                          TextSpan(
                            text: '€9',
                            children: [
                              TextSpan(
                                text: '/mo',
                                style: T.body(
                                  15,
                                  c.bg.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                          style: T.body(15, c.bg, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '50 designs / month\nHigh-quality generation\n'
                      'AI editing tools\nUnlimited saved designs\nNo watermark',
                      style: T.body(
                        13,
                        c.bg.withValues(alpha: 0.8),
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Choose Pro',
                      height: 52,
                      lifted: false,
                      foreground: const Color(0xFFFDF7EC),
                      onTap: () => state.flash('Pro plan selected'),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -11,
                left: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: c.acc,
                    borderRadius: S.rPill,
                  ),
                  child: Text(
                    'RECOMMENDED',
                    style: T.body(
                      10.5,
                      const Color(0xFFFDF7EC),
                      weight: FontWeight.w700,
                      letterSpacing: 1.05,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            radius: 26,
            outlined: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PlanHeader(name: 'Premium', price: '€19', suffix: '/mo'),
                const SizedBox(height: 8),
                Text(
                  '150 designs / month\nHighest quality\nAdvanced editing\n'
                  'Priority generation\nNo watermark',
                  style: T.body(13, c.ink2, height: 1.7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            "Cancel anytime. Unused monthly designs don't roll over.",
            textAlign: TextAlign.center,
            style: T.body(11.5, c.ink2, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _PlanHeader extends StatelessWidget {
  const _PlanHeader({required this.name, required this.price, this.suffix});
  final String name;
  final String price;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(name, style: T.display(19, c.ink)),
        Text.rich(
          TextSpan(
            text: price,
            children: [
              if (suffix != null)
                TextSpan(text: suffix, style: T.body(14, c.ink2)),
            ],
          ),
          style: T.body(14, c.ink, weight: FontWeight.w700),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────── credits

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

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
          bottomInset(context, 30),
        ),
        children: [
          const Align(alignment: Alignment.centerLeft, child: BackChevron()),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: c.accTint,
              borderRadius: S.r(30),
            ),
            child: Column(
              children: [
                SectionLabel(
                  'AI CREDITS',
                  color: c.accDeep,
                  size: 11.5,
                ),
                const SizedBox(height: 6),
                Text('${state.credits}', style: T.display(56, c.accDeep)),
                Text(
                  'Each generation or AI edit uses 1 credit.',
                  textAlign: TextAlign.center,
                  style: T.body(13, c.accDeep.withValues(alpha: 0.8)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const SectionLabel('BUY CREDITS'),
          const SizedBox(height: 12),
          for (final pack in const [
            ('10 credits', 'Good for a room or two', '€4', false),
            ('30 credits', 'Best value · save 20%', '€9', true),
            ('100 credits', 'For whole-home projects', '€24', false),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Pressable(
                onTap: () => state.flash('${pack.$1} added'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: S.r(22),
                    border: Border.all(
                      color: pack.$4 ? c.acc : c.line,
                      width: pack.$4 ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pack.$1,
                              style: T.body(
                                15,
                                c.ink,
                                weight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              pack.$2,
                              style: T.body(
                                12,
                                pack.$4 ? c.accDeep : c.ink2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        pack.$3,
                        style: T.body(14, c.ink, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Upgrade plan instead',
            filled: true,
            onTap: () => Navigator.of(context).pushNamed('/subscription'),
          ),
          const SizedBox(height: 14),
          Center(
            child: GhostButton(
              label: 'View out-of-credits state →',
              size: 12.5,
              onTap: () => Navigator.of(context).pushNamed('/err_credits'),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── settings

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = RoomlyTheme.of(context);
    final state = AppState.of(context);

    Widget appearanceOption(String label, bool active, VoidCallback onTap) {
      return Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? c.ink : Colors.transparent,
              borderRadius: S.rPill,
            ),
            child: Text(
              label,
              style: T.body(
                13.5,
                active ? c.bg : c.ink2,
                weight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return RoomlyScaffold(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          22,
          topInset(context, 58),
          22,
          bottomInset(context, 30),
        ),
        children: [
          Row(
            children: [
              const BackChevron(),
              const SizedBox(width: 14),
              Text('Settings', style: T.display(22, c.ink)),
            ],
          ),
          const SizedBox(height: 24),
          const SectionLabel('APPEARANCE'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(color: c.card, borderRadius: S.rPill),
            child: Row(
              children: [
                appearanceOption(
                  'Light',
                  !state.dark,
                  () => state.setTheme(isDark: false),
                ),
                appearanceOption(
                  'Dark',
                  state.dark,
                  () => state.setTheme(isDark: true),
                ),
                appearanceOption(
                  'System',
                  false,
                  () => state.setTheme(isDark: false),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('NOTIFICATIONS'),
          const SizedBox(height: 10),
          SurfaceCard(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                _ToggleRow(label: 'Design complete', value: true),
                _ToggleRow(label: 'New inspiration', value: true),
                _ToggleRow(
                  label: 'Promotions',
                  value: false,
                  divider: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('DEFAULTS'),
          const SizedBox(height: 10),
          SurfaceCard(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SettingRow(
                  label: 'Default room type',
                  value: state.room,
                  onTap: () => Navigator.of(context).pushNamed('/room'),
                ),
                SettingRow(
                  label: 'Default style',
                  value: state.style,
                  onTap: () => Navigator.of(context).pushNamed('/style'),
                ),
                SettingRow(
                  label: 'Default palette',
                  value: state.palette,
                  divider: false,
                  onTap: () => Navigator.of(context).pushNamed('/colors'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionLabel('ACCOUNT'),
          const SizedBox(height: 10),
          SurfaceCard(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SettingRow(
                  label: 'Profile',
                  chevron: false,
                  onTap: () =>
                      Navigator.of(context).pushReplacementNamed('/profile'),
                ),
                SettingRow(
                  label: 'Subscription',
                  chevron: false,
                  onTap: () =>
                      Navigator.of(context).pushNamed('/subscription'),
                ),
                SettingRow(
                  label: 'Credits',
                  chevron: false,
                  onTap: () => Navigator.of(context).pushNamed('/credits'),
                ),
                SettingRow(
                  label: 'Sign out',
                  labelColor: c.danger,
                  chevron: false,
                  divider: false,
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/auth', (route) => false),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final item in const ['Privacy', 'Terms', 'v1.0.0'])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  child: Text(item, style: T.body(12, c.ink2)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    this.divider = true,
  });

  final String label;
  final bool value;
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
        children: [
          Expanded(
            child: Text(
              label,
              style: T.body(14, c.ink, weight: FontWeight.w600),
            ),
          ),
          StaticSwitch(value: value),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────── help & FAQ

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faq = <(String, String)>[
    (
      'Will AI change my walls or windows?',
      'No. Architecture, windows, doors, flooring and camera angle are '
          'preserved by default. You can relax that in Advanced.',
    ),
    (
      'What makes a good room photo?',
      'Daylight, the whole room in frame, camera held level, no motion blur.',
    ),
    (
      'How do credits work?',
      'One credit per generation or AI edit. Variations of the same design '
          'also cost one.',
    ),
    (
      'Can I keep my own furniture?',
      'Yes — turn on “Keep some existing furniture” in Preferences and AI '
          'designs around it.',
    ),
  ];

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
          bottomInset(context, 30),
        ),
        children: [
          Row(
            children: [
              const BackChevron(),
              const SizedBox(width: 14),
              Text('Help & FAQ', style: T.display(22, c.ink)),
            ],
          ),
          const SizedBox(height: 22),
          for (final entry in _faq)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SurfaceCard(
                radius: 22,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.$1,
                      style: T.body(14, c.ink, weight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      entry.$2,
                      style: T.body(13, c.ink2, height: 1.55),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'Contact support',
            onTap: () => state.flash('Share sheet opened'),
          ),
        ],
      ),
    );
  }
}
