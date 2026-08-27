import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/account.dart';
import 'screens/create_flow.dart';
import 'screens/capture.dart';
import 'screens/editing.dart';
import 'screens/entry.dart';
import 'screens/library.dart';
import 'screens/result.dart';
import 'screens/states.dart';
import 'state/app_state.dart';
import 'theme/tokens.dart';

void main() => runApp(const RoomlyApp());

class RoomlyApp extends StatefulWidget {
  const RoomlyApp({super.key, this.initialRoute = '/', this.startDark = false});

  /// Overridable so tests (and future deep links) can open a screen directly.
  final String initialRoute;
  final bool startDark;

  @override
  State<RoomlyApp> createState() => _RoomlyAppState();
}

class _RoomlyAppState extends State<RoomlyApp> {
  late final AppState _state = AppState()..dark = widget.startDark;

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _state,
      child: AnimatedBuilder(
        animation: _state,
        builder: (context, _) {
          final colors = _state.dark ? RoomlyColors.dark : RoomlyColors.light;
          SystemChrome.setSystemUIOverlayStyle(
            _state.dark
                ? SystemUiOverlayStyle.light.copyWith(
                    statusBarColor: Colors.transparent,
                  )
                : SystemUiOverlayStyle.dark.copyWith(
                    statusBarColor: Colors.transparent,
                  ),
          );
          return RoomlyTheme(
            colors: colors,
            child: MaterialApp(
              title: 'Roomly AI',
              debugShowCheckedModeBanner: false,
              theme: _materialTheme(colors),
              initialRoute: widget.initialRoute,
              routes: _routes,
            ),
          );
        },
      ),
    );
  }

  /// Material is only used for ink, page transitions and text defaults — the
  /// Organic tokens do the actual visual work.
  ThemeData _materialTheme(RoomlyColors c) {
    final base = ThemeData(
      brightness: c.isDark ? Brightness.dark : Brightness.light,
      useMaterial3: true,
    );
    return base.copyWith(
      scaffoldBackgroundColor: c.bg,
      splashColor: c.acc.withValues(alpha: 0.08),
      highlightColor: c.acc.withValues(alpha: 0.05),
      colorScheme: base.colorScheme.copyWith(
        primary: c.acc,
        secondary: c.acc2,
        surface: c.card,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: 'Figtree',
        bodyColor: c.ink,
        displayColor: c.ink,
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: c.acc,
        inactiveTrackColor: c.card2,
        thumbColor: c.acc,
        overlayColor: c.acc.withValues(alpha: 0.12),
        trackHeight: 6,
      ),
    );
  }

  static final Map<String, WidgetBuilder> _routes = {
    // 1 · Entry & onboarding
    '/': (_) => const SplashScreen(),
    '/onboard': (_) => const OnboardingScreen(),
    '/auth': (_) => const AuthScreen(),
    '/home': (_) => const HomeScreen(),
    '/home_load': (_) => const HomeLoadingScreen(),

    // 2 · Create flow
    '/create': (_) => const RoomPhotoScreen(),
    '/perm_camera': (_) => const CameraPermissionScreen(),
    '/camera': (_) => const CameraScreen(),
    '/preview': (_) => const PhotoPreviewScreen(),
    '/room': (_) => const RoomTypeScreen(),
    '/furniture': (_) => const FurnitureScreen(),
    '/decor': (_) => const DecorScreen(),
    '/style': (_) => const StyleScreen(),
    '/colors': (_) => const ColorsScreen(),
    '/prefs': (_) => const PreferencesScreen(),
    '/advanced': (_) => const AdvancedScreen(),
    '/placement': (_) => const PlacementScreen(),
    '/review': (_) => const ReviewScreen(),

    // 3 · Generation & AI editing
    '/generating': (_) => const GeneratingScreen(),
    '/result': (_) => const ResultScreen(),
    '/editmode': (_) => const EditModeScreen(),
    '/addobj': (_) => const AddObjectScreen(),
    '/removeobj': (_) => const RemoveObjectScreen(),
    '/replaceobj': (_) => const ReplaceObjectScreen(),

    // 4 · Library & discovery
    '/designs': (_) => const MyDesignsScreen(),
    '/details': (_) => const DesignDetailsScreen(),
    '/favorites': (_) => const FavoritesScreen(),
    '/inspiration': (_) => const InspirationScreen(),

    // 5 · Account
    '/profile': (_) => const ProfileScreen(),
    '/subscription': (_) => const SubscriptionScreen(),
    '/credits': (_) => const CreditsScreen(),
    '/settings': (_) => const SettingsScreen(),
    '/help': (_) => const HelpScreen(),

    // 6 · Empty & error states
    '/empty_designs': (_) => const EmptyDesignsScreen(),
    '/empty_favs': (_) => const EmptyFavoritesScreen(),
    '/err_gen': (_) => const GenerationFailedScreen(),
    '/err_photo': (_) => const UnusablePhotoScreen(),
    '/err_net': (_) => const OfflineScreen(),
    '/err_credits': (_) => const OutOfCreditsScreen(),
  };
}
