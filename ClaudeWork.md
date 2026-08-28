# ClaudeWork.md — Roomly AI project context

> **Read me first.** This file is the handoff brief for any Claude session picking up
> this project on a new machine. It records what was built, why it looks the way it
> does, where the source of truth lives, and the traps that are easy to fall into.
> Everything below was true as of the last session; if code and this file disagree,
> the code wins — please update this file when you change something structural.

---

## 1. What this project is

**Roomly AI** — a Flutter mobile app for AI interior redesign. You photograph a room,
pick furniture / decor / style / palette / preferences, and the app generates a
redesigned version of that room while preserving the architecture.

**Current state: the complete UI, and only the UI.** All 39 screens are built,
navigable, and themed for light and dark. There is deliberately **no AI, no backend,
no persistence, no camera access, no auth**. That was the explicit scope of the request
("implement the whole UI for now no need to add any ai or logic just whole working UI").

What this means concretely:

| Looks like it does something | Actually does |
| --- | --- |
| Generating screen | A 55 ms timer ticking `progress` to 100, then routing to `/result` |
| Camera / viewfinder | A static composition over `assets/photos/entry.jpg` |
| Save / Share / Download | Raises the in-app toast, nothing else |
| Buy credits, Choose Pro | Raises the toast; `credits` never changes |
| Sign in with Apple/Google/email | Straight `pushReplacementNamed('/home')` |
| Favourites, selections, sliders | Real, but in-memory only — lost on restart |

---

## 2. Where the design comes from

The UI is a port of a **Claude Design** project, read through the `DesignSync` tool.

- **Project ID:** `4ca87bd9-e0b6-4f3b-bf88-d6e22719cb49` (name: "Roomly AI")
- **URL:** `https://claude.ai/design/p/4ca87bd9-e0b6-4f3b-bf88-d6e22719cb49`

Files inside that project, and how much each one matters:

| File | What it is | Use it for |
| --- | --- | --- |
| `Roomly.dc.html` | The interactive prototype — real markup + a JS state model. **This is the actual spec.** ~170 KB | Everything. Exact copy, colours, spacing, per-screen structure |
| `Roomly Flow Board.dc.html` | Static tile board of all screens grouped into 6 flows. Only `<img>` thumbnails | The screen inventory and flow grouping |
| `Roomly Design System.dc.html` | Tokens, type scale, components, motion/a11y notes | Design-system questions |
| `roomly-ds.css` | The "Organic" token file | Already vendored into `lib/theme/tokens.dart` |
| `assets/*.jpg` | 12 interior photos (**truncated on fetch — see §6**) | Nothing; use `uploads/` instead |
| `uploads/photos-*.jpg` | The same 12 photos, original size | This is where `assets/photos/` came from |

### Gotchas when re-reading the design

1. **`Roomly.dc.html` is too big to read inline.** `DesignSync get_file` will persist it
   to a tool-result file and show you a 2 KB preview. Decode it with Node/Python from
   that path, write it to your scratchpad, then read it in chunks with `sed -n`.
   The screen blocks are delimited by `<sc-if value="{{ is_<screen> }}">`.
2. **The state model is at the bottom** of that file, in the
   `<script type="text/x-dc">` block — `SCREENS`, `OB`, `ROOMS`, `FURN`, `DECOR`,
   `STYLES`, `PALETTES`, `DESIGNS`, `STAGES`, and the `Component` class's `state = {…}`.
   That block is the source for `lib/data/catalog.dart` and `lib/state/app_state.dart`.
3. **Don't trust the flow board for content** — it is only PNG thumbnails.
4. `get_file` caps at **256 KiB** and sets `"truncated": true` when it clips. Always
   check that flag on binary fetches.

---

## 3. The design system ("Organic")

Vendored verbatim into `lib/theme/tokens.dart`. Warm sand + terracotta with a sage
secondary; Caprasimo for display, Figtree for UI.

| Token | Light | Dark |
| --- | --- | --- |
| `bg` | `#F5EAD8` | `#1B1917` |
| `card` | `#FDF7EC` | `#282521` |
| `card2` | `#EFE4D1` | `#332F29` |
| `ink` | `#201E1D` | `#F6EFE2` |
| `ink2` | `#6F665A` | `#A89E8E` |
| `line` | `rgba(32,30,29,.13)` | `rgba(246,239,226,.14)` |
| `acc` | `#C67139` | `#F6A06B` |
| `accDeep` | `#8C491A` | `#FFC6A5` |
| `accTint` | `#FFF2EB` | `#3A2C21` |
| `acc2` (sage) | `#7A8A5E` | `#AEBF92` |
| `acc2Tint` | `#F0FAE1` | `#2C3122` |
| `onAcc` | `#FDF7EC` | `#201E1D` |
| `danger` | `#A4442C` (both) | |

**Type.** `T.display(size, color)` → Caprasimo, `-0.02em` tracking, `1.12` line height.
`T.body(size, color, weight:, height:)` → Figtree. `T.eyebrow(color)` → the uppercase
`700 / .1em` section labels ("APPEARANCE", "BUY CREDITS", "REFINE").

**Shape.** Almost everything is a pill (`S.rPill`) or a large radius (`S.r(20..32)`).
`S.sm/md/lg(isDark)` are the elevation ramp; `S.accent(opacity)` is the terracotta lift
under primary CTAs (suppressed in dark).

**Theming is not Material theming.** `RoomlyTheme` is a plain `InheritedWidget`
carrying a `RoomlyColors`. Read it with `RoomlyTheme.of(context)` — conventionally
assigned to a local `final c`. Material's `ThemeData` is configured in `main.dart`
only so ink splashes, page transitions, sliders and default text metrics don't clash.
**Do not** start pulling colours from `Theme.of(context)`.

---

## 4. Architecture

```
lib/
  main.dart                 RoomlyApp: AppState + RoomlyTheme + MaterialApp + the route table
  theme/tokens.dart         RoomlyColors (light/dark), RoomlyTheme, T (type), S (shape/shadow)
  data/catalog.dart         All static sample data, ported from the prototype's JS consts
  state/app_state.dart      AppState (ChangeNotifier) + AppStateScope (InheritedNotifier)
  widgets/
    common.dart             Buttons, chips, StepHeader, SurfaceCard, SettingRow, switches,
                            FavouriteButton, StickyFooter, ShimmerBox, ToastBar, Pressable,
                            RoomPhoto, topInset/bottomInset
    shell.dart              RoomlyScaffold, RoomlyTabBar (NavTab), MasonryTwoColumn
  screens/
    entry.dart              splash, onboarding, auth, home, home_load  (+ RoomlyMark/Wordmark)
    capture.dart            create, perm_camera, camera, preview       (+ TipsPanel)
    create_flow.dart        room, furniture, decor, style, colors, prefs, advanced,
                            placement, review, + the furniture detail bottom sheet
    result.dart             generating, result (before/after compare)
    editing.dart            editmode, addobj, removeobj, replaceobj
    library.dart            designs, details, favorites, inspiration
    account.dart            profile, subscription, credits, settings, help
    states.dart             empty_designs, empty_favs, err_gen, err_photo, err_net,
                            err_credits
```

**Dependencies: none added.** Still just `cupertino_icons` + `flutter_lints`. State
sharing uses a hand-rolled `InheritedNotifier` rather than `provider`, deliberately —
keeps `flutter pub get` offline-friendly and the dependency surface at zero.

### State

`AppState extends ChangeNotifier` mirrors the prototype's `state = {…}` block one field
at a time: `room`, `furniture`, `decor`, `style`, `palette`, `lighting`, `mood`,
`density`, `realism`, `keepExisting`, `preserve`, `creativity`, `placement`,
`favourites`, `credits`, `plan`, `guest`, `compare`, `resultView`, `progress`, `toast`,
plus the browsing/sheet fields.

Access it two ways, and the distinction matters:

- `AppState.of(context)` — **subscribes**. Use in `build`.
- `AppState.read(context)` — **does not subscribe**. Use in callbacks and lifecycle
  methods.

Mutation helpers: `state.set(() => state.x = y)`, `state.toggleIn(set, value)`,
`state.toggleFavourite(id)`, `state.flash('message')` (toast, auto-clears at 2200 ms),
`state.startGeneration(onDone)` / `stopGeneration()`.

### Navigation

Named routes, one per screen, declared in `RoomlyApp._routes`. Route names match the
prototype's screen keys exactly (`/room`, `/err_credits`, `/empty_favs`, …), so you can
map a board tile to a route by name without thinking.

- Back = `Navigator.maybePop()` (the `BackChevron` widget does this by default).
- The five tabbed destinations use `pushReplacementNamed` so the tab bar doesn't stack.
- `RoomlyApp` takes `initialRoute` and `startDark` — added for the tests, and handy
  for jumping straight to a screen while working on it.

### Screen anatomy

Every screen returns a `RoomlyScaffold`, which owns the page background, the toast
overlay, and (when you pass `tab:`) the bottom tab bar. Immersive screens pass an
explicit dark `background:`.

The seven numbered create-flow steps share `_StepScaffold` in `create_flow.dart`
(header + progress + title + blurb + scrolling body + sticky footer). The three
direct-manipulation editors share `_EditorStage` in `editing.dart`. The four error
screens share `_MessageScreen` in `states.dart`. **Extend these rather than
hand-rolling a fifth variant.**

### The safe-area rebase — important

The prototype is a fixed 390×844 shell that draws **its own 52 px status bar** and **no
bottom system bar at all**. The two edges therefore rebase differently, and both live in
`widgets/common.dart`:

```dart
topInset(context, designTop)    // safe.top + (designTop - 47)   — discount the mock bar
bottomInset(context, designBot) // safe.bottom + designBot       — design value is real
```

Top offsets (`top: 58`, `padding-top: 62`) are measured from *above* the mock status
bar, so the 47 comes back off. Bottom offsets are true distances from the screen edge,
so they are kept and the OS inset is added on top. `StickyFooter` insets the same way.

**Always pass the raw design value** — `topInset(context, 58)`, `bottomInset(context, 30)` —
never a hand-computed one.

> Any screen that owns its bottom edge (no tab bar, no `StickyFooter`) **must** run its
> bottom padding through `bottomInset`. Splash, onboarding and auth originally hardcoded
> theirs, and their controls sat under a three-button navigation bar. See §7 — this is
> not something an overflow assertion can catch.

---

## 5. Fonts

`assets/fonts/` holds the real files, downloaded from Google Fonts and declared in
`pubspec.yaml`:

- `Caprasimo-Regular.ttf` (400)
- `Figtree-Regular.ttf` (400), `Figtree-SemiBold.ttf` (600), `Figtree-Bold.ttf` (700)

They are **bundled, not fetched at runtime** — no `google_fonts` dependency, works
offline. If you ever need to re-download them, the URLs come from
`https://fonts.googleapis.com/css2?family=Caprasimo&family=Figtree:wght@400;600;700`.

---

## 6. Photography — read this before touching assets

`assets/photos/` holds the 12 client-supplied interior photos the design uses.

**They did not come from the design project's `assets/` folder.** Those files are PNGs
larger than DesignSync's 256 KiB cap, so `get_file` returns them **truncated** — a
partial PNG that will not decode. The `uploads/photos-*.jpg` originals are JPEGs under
the cap and come back whole. They were then renamed by visually matching each photo to
the design's asset name:

| Design asset name | Source upload |
| --- | --- |
| `entry.jpg` | `photos-1787640495900-ybs9.jpg` |
| `living-teal.jpg` | `photos-1787640495904-be9n.jpg` |
| `japandi.jpg` | `photos-1787640495913-hbqd.jpg` |
| `kitchen-open.jpg` | `photos-1787640495915-z4yy.jpg` |
| `lounge-dark.jpg` | `photos-1787640495918-w0w5.jpg` |
| `living-coastal.jpg` | `photos-1787640495924-qepa.jpg` |
| `living-modern.jpg` | `photos-1787640495925-mxlj.jpg` |
| `media-room.jpg` | `photos-1787640500165-77rs.jpg` |
| `maximalist.jpg` | `photos-1787640500173-ea7t.jpg` |
| `luxe-console.jpg` | `photos-1787640500177-7qan.jpg` |
| `bedroom.jpg` | `photos-1787640500181-tix2.jpg` |
| `rustic-den.jpg` | `photos-1787640500185-ekbw.jpg` |

`lounge-dark.jpg` was additionally cropped — the source had a "26 Biggest Interior
Design Trends" banner across the top ~26%, removed with `sharp`. A few of the others
carry small stock-site watermarks; they are the client's supplied images, left as-is.

**Rendering.** Use the `RoomPhoto` widget, never a bare `Image.asset`. It reproduces
the prototype's `--wash` CSS filter with a saturation/brightness colour matrix
(`saturation: 0.9` by default; pass `1` when the design shows an unwashed photo).

**Furniture thumbnails are intentionally placeholders** — diagonal hatching plus the
label "PRODUCT" (`_ProductPlaceholder` in `create_flow.dart`). The design notes say
production needs cut-out product imagery. Don't "fix" these with photos.

---

## 7. Testing and visual verification

Four files, **56 tests**, all passing. `flutter analyze` is clean.

| File | What it does |
| --- | --- |
| `test/support/app_fonts.dart` | `loadAppFonts()` — Caprasimo, Figtree and the Material icon font. Every layout-sensitive test calls it |
| `test/widget_test.dart` | Two flow tests: splash → onboarding, and onboarding → sign-in |
| `test/routes_test.dart` | Sweeps all 39 routes × {gesture nav, three-button nav} × {light, dark} for `FlutterError`s, then asserts 5 screens clear the navigation bar |
| `test/golden_capture_test.dart` | Renders 45 PNGs into `test/goldens/` at 390×844 — 42 with no system insets, plus splash/onboard/auth again with a three-button bar (`*_navbar.png`) |

Regenerate the images with:

```bash
flutter test --update-goldens test/golden_capture_test.dart
```

### Three traps this suite exists to catch

**1. flutter_test substitutes a placeholder font.** Its metrics differ from Figtree, so
text wraps in the wrong places and layout tests measure something that never ships.
Two real overflows passed clean until fonts were loaded. **Call `loadAppFonts()` in any
new test that reasons about layout.**

**2. `pumpWidget` reuses the element tree.** `MaterialApp.initialRoute` only applies on
first build, so pumping `RoomlyApp(initialRoute: …)` in a loop kept re-rendering the
*first* route — the sweep silently tested one screen 39 times. Fixed with a
`key: ValueKey(route)` per iteration. If you add a route loop, give it a fresh key.

**3. Content under the system bar throws nothing.** It lays out fine and just renders
wrong, so no exception sweep can see it. That is why `routes_test.dart` also asserts
concrete geometry — the bottom-most control on one screen per inset mechanism
(`bottomInset`, `StickyFooter`, tab bar) must sit above `height - padding.bottom`.

### The goldens only help if you look at them

Four bugs here were invisible to every assertion and obvious in the PNG:

- `_RefineCard` titles wrapped to two lines and overflowed a fixed `childAspectRatio`
  → switched to `mainAxisExtent`.
- The Home skeleton's placeholder carousels were wider than the screen
  → wrapped in a non-scrollable horizontal `SingleChildScrollView`.
- The generating screen's progress ring and breathing halo rendered at **zero size** —
  a `CustomPaint` / `DecoratedBox` with no child inside a `Stack` collapses. Fixed with
  `Positioned.fill`.
- The custom-placement drag handles hugged the label instead of the box corners —
  `Container(alignment:)` makes its child shrink-wrap. Fixed with `StackFit.expand`.

So: after a layout change, run the goldens **and open the PNGs.**

---

## 8. Running it

```bash
flutter pub get
flutter run                # android / ios
flutter analyze            # expect: No issues found!
flutter test               # expect: 56 tests passed
```

**Platforms: android + ios only.** A `web/` folder was added temporarily during the
last session to preview the app in a browser, then removed. If you want browser
previews back:

```bash
flutter create --platforms=web .
```

⚠️ Be aware that this command **rewrites `.metadata` and drops the android/ios
entries**. Check `git diff .metadata` afterwards and restore it. (Serving locally
without opening a browser: `flutter run -d web-server --web-port 8080`.)

Toolchain last used: Flutter 3.44.6 stable, Dart SDK constraint `^3.12.2`.

---

## 9. Screen inventory

The flow board shows 42 tiles; three of those are dark-mode variants of screens already
listed, so there are **39 distinct routes** — matching the prototype's `SCREENS` array
exactly.

**1 · Entry & onboarding** — `/` splash · `/onboard` (3 pages) · `/auth` · `/home`

**2 · Create flow** — `/create` (photo, step 1) · `/perm_camera` · `/camera` ·
`/preview` · `/room` (2) · `/furniture` (3) · `/decor` (4) · `/style` (5) · `/colors`
(6) · `/prefs` (7) · `/advanced` · `/placement` · `/review`

**3 · Generation & AI editing** — `/generating` (6 stages) · `/result`
(before/after slider) · `/editmode` · `/addobj` · `/removeobj` · `/replaceobj`

**4 · Library & discovery** — `/designs` (tabs + masonry) · `/details` · `/favorites` ·
`/inspiration`

**5 · Account** — `/profile` · `/subscription` · `/credits` · `/settings` · `/help`

**6 · Empty, error, loading** — `/home_load` (shimmer) · `/empty_designs` ·
`/empty_favs` · `/err_gen` · `/err_photo` · `/err_net` · `/err_credits`

Tab bar (`NavTab`) appears on: home, designs, favorites, profile, inspiration,
home_load, empty_designs, empty_favs.

---

## 10. Conventions to follow

- Read tokens via `final c = RoomlyTheme.of(context);` — never hard-code a palette
  colour that exists as a token. Literal colours are fine only for things the design
  itself fixes regardless of theme (the `#FDF7EC` cream on dark photography, the
  `#F6A06B` glow on the editors).
- Reuse `_StepScaffold` / `_EditorStage` / `_MessageScreen` for new screens in those
  families.
- Pass raw design offsets to `topInset` / `bottomInset`.
- Photos go through `RoomPhoto`.
- Prefer `Pressable` for tap feedback — it reproduces the prototype's
  `transform: scale(.96)` active state.
- Comments explain **why**, not what. Match the existing density; don't narrate.

---

## 11. Obvious next steps (none of these are started)

1. **Persistence** — `AppState` is entirely in-memory. `shared_preferences` for
   favourites / theme / defaults would be the smallest useful step.
2. **Real camera + gallery** — `camera` / `image_picker` behind `/camera` and
   `/create`, plus actual permission handling behind `/perm_camera`.
3. **Generation backend** — replace `AppState.startGeneration`'s timer with a real
   call. The six stage strings in `catalog.dart` already model the progress UX.
4. **Auth** — the three provider buttons on `/auth` are stubs.
5. **Payments** — `/subscription` and `/credits` are display-only.
6. Split `AppState` once real data arrives; a single notifier is right for a UI
   prototype and will not stay right.
