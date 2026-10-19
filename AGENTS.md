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
- Bootstrap order is `main.dart` → Hive init/adapters → open 4 boxes →
  `LocalDataSeeder.seedIfNeeded()` → `initDependencies()` → `runApp`.
- `project-rules.md` is a verbatim copy of `../blog_app/project-rules.md`. Its
  Clean Architecture/BLoC/GetIt/no-codegen rules still apply, but its Supabase,
  `hive_ce`, and `blog_app` references are stale. Use `hive`/`hive_flutter` as
  installed, and import this package as `package:shwe_tin/...`.

## Hive persistence

- Boxes: `gold_prices_box`, `gold_shops_box`, `gold_designs_box`,
  `gold_price_history_box` (`lib/core/storage/hive_boxes.dart`).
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
  fields 11–14 default to `0` when reading pre-upgrade records.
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
- `MyanmarGoldCalculator.getUnitRates(...)` derives 1 kyat / pe / yway / 0.5
  yway MMK prices; `weightForBudget(...)` is the reverse (MMK → weight).
  `QuickUnitRateGrid` renders the four live unit cards with a 16/15 toggle and
  `GoldUnitConverterSheet` handles presets, Kyat/Pe/Yway steppers, alot kyay,
  and reverse mode. Both read the live rates passed down from `PricesPage`.
- Currency/unit are stored per row (`USD`/`per ounce`, `MMK`/`per tical`).

## Commands

```sh
flutter pub get
dart format .
flutter analyze
flutter test
flutter test test/app_smoke_test.dart     # boots Hive + seeds + navigates
flutter test --plain-name "seeded app renders prices and opens a design detail"
flutter run -d windows                    # or chrome / attached device
flutter build windows --debug
```

## Testing quirks

- `test/app_smoke_test.dart` uses a temporary Hive directory and the real DI
  graph, so it exercises main-app wiring. Widget-test fake async does not
  complete Hive writes; wrap taps that write (e.g. favourites) in
  `tester.runAsync(...)`. Do not add `await Hive.close()` to that test's
  teardown — it can hang under the fake clock.
- `project-rules.md` still requires zero analyzer issues; `flutter analyze` is
  currently clean.
