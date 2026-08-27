import 'dart:async';

import 'package:flutter/widgets.dart';

import '../data/catalog.dart';

/// Every piece of mutable state the prototype carried in its component
/// `state = {…}` block, plus the toast timer. UI-only: nothing here talks to a
/// backend, and generation is a simulated ticker.
class AppState extends ChangeNotifier {
  // — appearance —
  bool dark = false;

  // — the create flow —
  String room = 'Bedroom';
  final Set<String> furniture = {
    'Bed',
    'Computer Desk',
    'Gaming Chair',
    'Wardrobe',
  };
  final Set<String> decor = {'Indoor Plants', 'LED Lighting', 'Wall Art'};
  String style = 'Modern Minimalist';
  String palette = 'Warm Neutral';
  String lighting = 'Warm';
  String mood = 'Cozy';
  int density = 1;
  int realism = 1;
  bool keepExisting = false;
  final Set<String> preserve = {
    'Walls',
    'Windows',
    'Doors',
    'Flooring',
    'Room proportions',
  };
  int creativity = 45;
  String placement = 'Let AI decide';

  // — browsing —
  String furnitureCategory = 'Sleeping';
  String decorCategory = 'Lighting';
  String designTab = 'All';
  String? openDesignId;

  // — furniture detail sheet —
  String sheetStyle = 'Platform';
  String sheetMaterial = 'Wood';
  String sheetColor = 'Beige';
  String replaceWith = 'Modern Sofa';

  // — result compare —
  double compare = 52;
  String resultView = 'compare';

  // — account —
  final Set<String> favourites = {'d1', 'd3'};
  int credits = 24;
  String plan = 'Pro';
  bool guest = false;

  // — generation —
  double progress = 0;
  Timer? _generation;

  // — toast —
  String? toast;
  Timer? _toastTimer;

  String get densityLabel => densityLabels[density];
  String get realismLabel => realismLabels[realism];
  String get themeLabel => dark ? 'Dark' : 'Light';

  List<String> get furnitureItems => furnitureCategories
      .firstWhere(
        (c) => c.name == furnitureCategory,
        orElse: () => furnitureCategories.first,
      )
      .items;

  List<String> get decorItems => decorCategories
      .firstWhere(
        (c) => c.name == decorCategory,
        orElse: () => decorCategories.first,
      )
      .items;

  String get furnitureSummary =>
      furniture.isEmpty ? 'None yet' : furniture.join(' · ');

  String get decorSummary => decor.isEmpty ? 'None yet' : decor.join(' · ');

  bool isFavourite(String id) => favourites.contains(id);

  List<Design> get favouriteDesigns =>
      designs.where((d) => favourites.contains(d.id)).toList();

  /// The design opened from a card, defaulting to the first so `/details`
  /// always has something to render.
  Design get openDesign => designs.firstWhere(
    (d) => d.id == openDesignId,
    orElse: () => designs.first,
  );

  List<Design> get filteredDesigns => switch (designTab) {
    'Favorites' => designs.where((d) => favourites.contains(d.id)).toList(),
    'Bedrooms' => designs.where((d) => d.room == 'Bedroom').toList(),
    'Living Rooms' => designs.where((d) => d.room == 'Living Room').toList(),
    'Offices' => designs.where((d) => d.room == 'Home Office').toList(),
    _ => designs,
  };

  int get stageIndex => (progress / 100 * generationStages.length)
      .floor()
      .clamp(0, generationStages.length - 1);

  String get stage => generationStages[stageIndex];

  void toggleTheme() {
    dark = !dark;
    notifyListeners();
  }

  void setTheme({required bool isDark}) {
    dark = isDark;
    notifyListeners();
  }

  /// Generic single-value setter used by every chip row in the flow.
  void set(void Function() mutate) {
    mutate();
    notifyListeners();
  }

  void toggleIn(Set<String> target, String value) {
    if (!target.remove(value)) target.add(value);
    notifyListeners();
  }

  void toggleFavourite(String id) {
    final wasFavourite = favourites.contains(id);
    toggleIn(favourites, id);
    flash(wasFavourite ? 'Removed from favorites' : 'Added to favorites');
  }

  void continueAsGuest() {
    guest = true;
    credits = 1;
    notifyListeners();
  }

  void flash(String message) {
    _toastTimer?.cancel();
    toast = message;
    notifyListeners();
    _toastTimer = Timer(const Duration(milliseconds: 2200), () {
      toast = null;
      notifyListeners();
    });
  }

  /// Drives the six-stage progress ring. [onDone] fires once the bar fills,
  /// after the short beat the prototype held before swapping screens.
  void startGeneration(VoidCallback onDone) {
    stopGeneration();
    progress = 0;
    notifyListeners();
    _generation = Timer.periodic(const Duration(milliseconds: 55), (timer) {
      progress += 1.4;
      if (progress >= 100) {
        progress = 100;
        timer.cancel();
        _generation = null;
        notifyListeners();
        Timer(const Duration(milliseconds: 380), onDone);
        return;
      }
      notifyListeners();
    });
  }

  void stopGeneration() {
    _generation?.cancel();
    _generation = null;
  }

  @override
  void dispose() {
    _generation?.cancel();
    _toastTimer?.cancel();
    super.dispose();
  }

  static AppState of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope in scope');
    return scope!.notifier!;
  }

  /// Reads state without subscribing — for callbacks that only mutate.
  static AppState read(BuildContext context) {
    final scope = context
        .getInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope in scope');
    return scope!.notifier!;
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });
}
