# Shwe Tin

An offline-first Yangon gold showcase and price tracker built with Flutter and
Hive. All prices, shops, designs, and bookmarks are stored locally, so the app
works without a network connection.

## Features

- **Prices & Home** — global gold (USD/oz) and Myanmar 16 Pe Yay / 15 Pe Yay
  rates per tical, buy/sell spreads, daily movement badges, last-updated time,
  and a locally simulated market refresh.
- **Center-docked calculator shortcut** — a metallic-gold FAB in the notched
  `BottomAppBar` opens a dedicated calculator tab. Home, Designs, Shops, and
  Saved remain one tap away, and an `IndexedStack` preserves scroll positions,
  calculator inputs, and filters across tabs.
- **7-Day Trend** — an `fl_chart` line chart under the ticker cards that toggles
  between 16 Pe Yay, 15 Pe Yay, and global series, with a gold gradient fill,
  compact axis labels, touch tooltips, and a 7-day change badge. Each refresh
  appends/updates today's history row and prunes the window to seven days.
- **Calculator tab** — a compact live rate bar (16 / 15 Pe Yay and Yangon 128
  vs Upper Myanmar 120 yway), a 2×2 unit reference grid for 1 kyat, 1 pe,
  1 yway, and 0.5 yway, and an interactive receipt calculator with quick
  presets, Kyat/Pe/Yway steppers, alot kyay, latt kha, and a reverse
  "MMK → Weight" budget mode. Tapping a unit card prefills the calculator.
- **Featured carousel** — a compact horizontal strip of seeded designs on Home
  with a "View All" shortcut into the showcase.
- **Design Showcase** — 12 seeded jewellery pieces across six categories with
  gold quality, Kyat/Pe/Yway weight, craftsmanship notes, shop links, and
  persisted bookmarks.
- **Yangon Shops** — six seeded shops with township filters and full-text
  search by name, address, or township.
- **Saved Designs** — locally persisted favourites.
- **Design detail** — full MMK price receipt computed from the item's
  traditional weight (kyat/pe/yway), wastage (alot kyay) weight, and flat
  craftsmanship (latt kha) fee using the matching Myanmar sell rate, with the
  15 Pe Yay rate derived at 15/16 when no explicit row exists. "Open in
  Calculator" hands the piece's weight, wastage, fee, and quality to the
  calculator tab.
- Luxury dark/light theme using metallic gold `#D4AF37`, deep onyx `#121212`,
  and warm ivory `#FAF8F5`.

## Architecture

Feature-first Clean Architecture under `lib/features/`:

- `prices`, `shops`, and `designs`, each split into `data`, `domain`, and
  `presentation`.
- `flutter_bloc` Cubits for state, `get_it` for dependency injection, and
  `fpdart` `Either<Failures, T>` for error handling.
- Manual Hive `TypeAdapter`s (no code generation) for `GoldPriceModel`,
  `GoldShopModel`, `GoldDesignModel`, and `GoldPriceHistoryEntryModel`.
- `LocalDataSeeder` populates empty Hive boxes on first launch.

## Run

```sh
flutter pub get
flutter run -d windows   # or chrome / an attached device
```

Verification:

```sh
dart format .
flutter analyze
flutter test
flutter build windows --debug
```

## Reset local data

Seed data is only inserted when a box is empty. To re-seed after changing
fixtures, clear the app data (or uninstall the app) and relaunch.

# showe-tin
