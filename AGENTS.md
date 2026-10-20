# AGENTS.md

Offline-first Flutter app `shwe_tin`: Yangon gold prices, shop directory, and a
saved-design showcase. Dart SDK `^3.12.1`, Flutter 3.44.1. Run all
`flutter`/`dart` commands from this directory; the parent `flutter_class/` folder
is a collection of unrelated Flutter projects, not a workspace.

## Architecture

- Feature-first Clean Architecture: `lib/features/<feature>/{data,domain,presentation}`
  for `prices`, `shops`, and `designs`. Shared code is in `lib/core/`.
- Presentation uses **flutter_bloc Cubits**; DI is **get_it**
  (`lib/init_dependencies.dart`); fallible operations return
  `Either<Failures, T>` via **fpdart**.
- `lib/app/home_shell.dart` owns the 5-slot `IndexedStack`: 0 Prices, 1 Designs,
  2 Calculator, 3 Shops, 4 Saved. A `BottomAppBar` (`CircularNotchedRectangle`,
  `notchMargin: 8`) with a 48px center spacer hosts the four nav items; the
  center-docked gold FAB selects slot 2. Because every tab stays mounted, use
  unique Hero tags per grid (see below).
- Cross-tab calculator hand-off uses `GoldCalculatorInput`
  (`lib/features/prices/domain/entities/gold_calculator_input.dart`) plus an
  incrementing `prefillRevision`; `GoldCalculatorScreen` applies a new prefill
  in `didUpdateWidget` and the unit grid / design detail both feed it.
- Every main tab list uses `AppRefreshIndicator`
  (`lib/core/common/widgets/app_refresh_indicator.dart`) with
  `kFeedScrollPhysics` (`AlwaysScrollableScrollPhysics` over
  `BouncingScrollPhysics`). Home waits 700ms, refreshes the simulated market,
  and shows a floating "Gold prices updated • Just now" toast; Designs and Shops
  reload their Hive box while the skeleton is held, Saved reloads after 600ms,
  and the calculator refreshes rates in place. The shared `GoldPriceCubit` keeps
  the calculator banner and unit cards in sync with a Home refresh.
- Loading and refresh states use the custom `GoldShimmer`/`ShimmerBox`
  (`lib/core/common/widgets/gold_shimmer.dart`, a `ShaderMask` sweep with no
  extra dependency) plus `SkeletonSwitcher` (`skeleton_switcher.dart`, 250ms
  fade, 700ms minimum). `HomePriceSkeleton`, `DesignGridSkeleton`, and
  `ShopListSkeleton` mirror their screens; `GoldDesignState` and
  `GoldShopState` expose `isRefreshing`, and category/township changes hold the
  skeleton for 700ms.
- Localization is app-wide and offline. `LanguageCubit`
  (`lib/core/localization/language_cubit.dart`) reads/writes `language_code` in
  `app_settings_box`, exposes an `AppLanguage`/`Locale`, and defaults to `en`.
  `AppStrings` plus the `context.tr` / `context.appLanguage` extensions
  (`lib/core/localization/app_strings.dart`) hold the hand-written `en`/`my`
  dictionary; widgets rebuild immediately when the AppBar
  `LanguageToggleButton` (`lib/core/common/widgets/language_toggle_button.dart`)
  switches language. `MaterialApp` wires `locale`, `supportedLocales`, and the
  global localization delegates in `lib/app/app.dart`.
- Stored model keys stay English (`GoldQuality.label`, category keys such as
  `Rings`, township keys such as `Pabedan`). Translate only at display time via
  `tr.qualityLabel`, `tr.category`, and `tr.township`. `GoldShop` and
  `GoldDesign` carry optional `nameMy` / `townshipMy` / `addressMy` / `titleMy`
  fields and `localizedName(AppLanguage)` helpers; missing Myanmar text falls
  back to English.
- Bootstrap order is `main.dart` → Hive init/adapters → open 4 data boxes +
  `app_settings_box` → `LocalDataSeeder.seedIfNeeded()` → `initDependencies()`
  → `runApp`.
- `project-rules.md` is a verbatim copy of `../blog_app/project-rules.md`. Its
  Clean Architecture/BLoC/GetIt/no-codegen rules still apply, but its Supabase,
  `hive_ce`, and `blog_app` references are stale. Use `hive`/`hive_flutter` as
  installed, and import this package as `package:shwe_tin/...`.

## Hive persistence

- Boxes: `gold_prices_box`, `gold_shops_box`, `gold_designs_box`,
  `gold_price_history_box`, and `app_settings_box`
  (`lib/core/storage/hive_boxes.dart`). The settings box is
  `Box<dynamic>` and stores `language_code`.
- Project rules forbid code generation. All adapters are **manual**
  (`TypeAdapter`, typeIds 0/1/2/3) and registered in `main.dart`; there are no
  `.g.dart` files. Adding a model requires: model, manual adapter, typeId
  registration, box open, DI registration, and seed data.
- `LocalDataSeeder` seeds only when a box is empty (3 price rows, 6 shops,
  12 designs, 7 history days). Existing box data survives code changes — delete
  app data (or the box) to force reseeding after changing seed fixtures.
- When the designs box is non-empty, `LocalDataSeeder` runs an upgrade pass
  that fills `alotKyay*`/`lattKhaMmk` on known seeded ids whose pricing is
  still zero, without touching favourites or user-added designs. Adapter
  fields 11–14 default to `0` when reading pre-upgrade records. A second pass
  backfills `titleMy` on seeded designs (adapter field 15) and
  `nameMy`/`townshipMy`/`addressMy` on seeded shops (adapter fields 7–9), so
  existing installs gain bilingual data without reseeding.
- Favourites live on `GoldDesignModel.isFavorite` in the designs box; there is
  no separate favourites box.

## Domain rules

- Weights use `MyanmarGoldWeight` / `MyanmarGoldCalculator`
  (`lib/core/utils/myanmar_gold_calculator.dart`). `GoldQuality` is an enum
  (`sixteenPeYay` / `fifteenPeYay`) whose `.label` is the Hive-stored string;
  `YwayStandard` selects `yangon128` (1 pe = 8 yway) or `upperMyanmar120`
  (1 pe = 7.5 yway). `1 kyat = 16 pe` in both.
- Design detail builds a full MMK receipt via
  `MyanmarGoldCalculator.calculateTotalPrice()`: `goldValueMmk +
  alotKyayValueMmk + lattKhaMmk`, rounded to whole MMK. The wastage
  (`alotKyay*`) and craftsmanship (`lattKhaMmk`) values live on
  `GoldDesign`/`GoldDesignModel` (adapter fields 11–14).
- If Hive has no explicit 15 Pe Yay row, the calculator derives its rate as
  `sixteenPeYayRate * 15 / 16`. 15 Pe Yay items must never use the 16 Pe Yay
  rate directly.
- `GoldCalculator` keeps the legacy helpers used by widgets/tests
  (`weightInKyat`, `weightLabel`, `priceForQuality`).
- Price "refresh" is simulated locally in `GoldPriceRepositoryImpl` (random
  movement stored as previous buy/sell). There is no network layer; keep it
  working offline.
- `GoldPriceHistoryEntry` (adapter typeId 3) is one row per calendar day; its id
  is `GoldPriceHistoryEntry.idForDate(...)`. Each refresh upserts today's row
  from the live sell prices and prunes the box to the last 7 days. Seed values
  walk backwards from the live rates so the newest chart point matches the
  ticker cards.
- The Prices dashboard renders `GoldPriceTrendChartCard` (fl_chart) below the
  ticker cards, switching between 16 Pe Yay, 15 Pe Yay, and Global series from
  `GoldPriceState.sortedHistory`.
- The Home (Prices) tab is market-only: compact market strip, global + Myanmar
  ticker cards, a one-line `1 Yway = … · Tap Calculator` pill, the 7-day chart,
  and a compact featured-design carousel with a "View All" shortcut to slot 1.
- The dedicated Calculator tab has a live rate bar (16/15 Pe Yay + Yangon 128 /
  Upper Myanmar 120 toggle), `QuickUnitRateGrid`, and `GoldCalculatorCard`.
  `MyanmarGoldCalculator.getUnitRates(...)` derives 1 kyat / pe / yway / 0.5
  yway MMK prices; `weightForBudget(...)` is the reverse (MMK → weight). Tapping
  a unit card prefills the weight; the card also supports alot kyay and latt kha
  and always shows a Base Gold / Alot Kyay / Latt Kha / Grand Total receipt.
- Design detail's "Open in Calculator" pops the route and sends the piece's
  weight, alot kyay, latt kha, and `GoldQuality` to the calculator tab.
- IndexedStack keeps every grid mounted, so `DesignGrid`/`DesignCard` take a
  `heroTagPrefix` (`designs` / `saved`) and the featured carousel uses no Hero.
  Never reintroduce a shared `design_image_<id>` tag across tabs.
- Currency/unit are stored per row (`USD`/`per ounce`, `MMK`/`per tical`).

## Commands

```sh
flutter pub get
dart format .
flutter analyze
flutter test
flutter test test/app_smoke_test.dart     # boots Hive + seeds + navigates
flutter test --plain-name "seeded app renders the market overview and calculator hub"
flutter run -d windows                    # or chrome / attached device
flutter build windows --debug
```

## Testing quirks

- `test/app_smoke_test.dart` uses a temporary Hive directory and the real DI
  graph, so it exercises main-app wiring. It sets a 390×844 viewport to catch
  phone-width ticker/calculator overflows; keep that viewport when editing the
  layout. Widget-test fake async does not complete Hive writes; wrap taps that
  write (e.g. favourites) in `tester.runAsync(...)`. Do not add
  `await Hive.close()` to that test's teardown — it can hang under the fake
  clock.
- The Home tab's calculator card is a lazy `ListView` child, so tests must
  `scrollUntilVisible` before asserting its "Live Calculator" header or fields.
  The same weight string can appear twice in reverse mode (equivalent card and
  receipt), so use `.first` / `findsWidgets` there.
- `GoldShimmer` repeats its sweep. Use `pump(Duration)` to assert skeleton
  frames; `pumpAndSettle` only settles after the 700ms `SkeletonSwitcher` gate
  removes the skeleton.
- `test/localization_test.dart` covers the dictionary, Myanmar digits,
  bilingual entity fallbacks, and `LanguageCubit` persistence. The smoke test
  toggles EN↔မြန်မာ, walks every tab plus both detail pages in Myanmar, and
  re-checks the calculator at 320px wide. Language writes still need
  `tester.runAsync(...)`; `tester.pageBack()` cannot find the English "Back"
  tooltip while the app is in Myanmar, so tap `find.byType(BackButton)`.
- `project-rules.md` still requires zero analyzer issues; `flutter analyze` is
  currently clean.
