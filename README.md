# SwiftXchange

A Flutter currency converter with live rates, encrypted local history, and historical trend charts.

Built as a layered-architecture exercise: the conversion UI is deliberately simple, and the engineering effort sits in provider resilience, state management, encrypted persistence, and test coverage.

> **Package identifier:** `swit_xchange` · **Display name:** SwiftXchange · **Version:** 1.0.0+1
> The package name in `pubspec.yaml` predates the display name and is retained to avoid breaking imports.

---

## At a glance

| | |
|---|---|
| **Framework** | Flutter · Dart SDK `^3.12.2` |
| **Architecture** | Four layers — Screens → ViewModels → Repositories → Services |
| **State management** | `provider` with immutable state objects |
| **Currencies** | 43 |
| **Tests** | 64 (38 unit · 22 widget · 4 integration) |
| **Targets** | Android · iOS · Web · Windows |
| **Rate sources** | Fawaz Ahmed currency-api (+ mirror) · Frankfurter v2 |
| **API keys required** | None |

---

## Features

| Feature | Status | Notes |
|---|---|---|
| Live conversion across 43 currencies | Complete | Debounced at 300 ms |
| Searchable currency picker | Complete | Filters on code or name; four codes pinned under "Popular" |
| Swap currencies | Complete | |
| Conversion history | Complete | AES-256 encrypted, grouped Today / Yesterday / Older |
| History search | Complete | Filters on currency code or amount |
| Swipe-to-delete · clear all | Complete | Clear-all is confirmation-gated |
| Trend chart (7 / 30 / 90 / 365 day) | Complete | Real ECB series via `fl_chart` |
| Light & dark themes | Complete | Choice persisted to Hive |
| Market rates table | **Partial** | Only *Interbank Mid* is real — see [Known limitations](#known-limitations) |
| Market sentiment | **Simplistic** | Compares last value to first; nothing more |
| Set Rate Alert | **Placeholder** | Button renders and taps, but no alert system exists |

---

## Screens

**Converter** — amount input, from/to cards with swap, and a dedicated result card with distinct idle, loading, error and success states. Below it a market-rates table. The Convert button *saves* to history; the result itself updates automatically as you type.

**History** — saved conversions newest-first under Today / Yesterday / Older headings, with live search, swipe-to-delete, confirmation-gated clear-all, and a weekly activity strip.

**Trends** — line chart over a selectable window, with computed high/low and a sentiment pill. The settings gear opens a dialog holding the app version and the dark-mode switch.

---

## Data sources

Two providers, each chosen for a different job.

### Latest rates — CDN, with automatic failover

```
Primary   https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1
Fallback  https://latest.currency-api.pages.dev/v1
```

The primary is edge-cached, so a read is typically faster than an origin API call. If it fails for any reason, `ApiService.getLatestRates` transparently retries the mirror. Callers above the service layer never learn which source answered.

### Historical series — Frankfurter v2

```
GET https://api.frankfurter.dev/v2/rates?base={base}&quotes={target}&from={start}&to={end}
```

Sourced from European Central Bank reference rates. Used for the trend chart specifically because it returns a whole date range in a single request, whereas the CDN provider publishes daily snapshots.

Neither provider requires an API key. Note that ECB reference rates publish once per working day — this is suitable for estimation, not for trading.

---

## Architecture

Each layer may only call the one directly beneath it. No screen imports a service; no service imports a widget.

```
┌──────────────────────────────────────────────────────────┐
│ SCREENS          home · history · trend · currency_picker│
│                  Pure presentation. No arithmetic, no I/O│
├──────────────────────────────────────────────────────────┤
│ VIEWMODELS       converter · history · trend · theme     │
│                  ChangeNotifier. Owns state and logic    │
├──────────────────────────────────────────────────────────┤
│ REPOSITORIES     currency · conversion                   │
│                  Single source of truth for each domain  │
├──────────────────────────────────────────────────────────┤
│ SERVICES         api · storage · pinned_http_client      │
│                  Stateless adapters to network and disk  │
└──────────────────────────────────────────────────────────┘

State flows down.  Events flow up.
```

**Why it earns its keep.** The rate provider was migrated from a single Frankfurter v1 endpoint to a CDN primary with a mirror fallback, and not one ViewModel or screen changed — the rewrite stopped at the service layer. The same seam is what allows 60 of the 64 tests to run without a device or a network.

### Principles

| Principle | How it shows up |
|---|---|
| Separation of concerns | Screens contain no business logic; ViewModels contain no widgets |
| Single source of truth | Repositories own domain data access |
| Unidirectional data flow | State down via `Consumer`, events up via ViewModel methods |
| UI as a function of state | Each screen renders one immutable state object |
| Dependency injection | All dependencies constructed in `main()` and passed down |

---

## Project structure

```
lib/
├── main.dart                        Composition root, theming, navigation
├── models/
│   ├── currency.dart                43 currencies (code, name, flag, symbol)
│   ├── conversion_record.dart       A saved conversion + JSON round-trip
│   ├── converter_state.dart         Immutable state + ConversionStatus
│   ├── history_state.dart           Immutable state
│   ├── trend_state.dart             Immutable state + chart geometry
│   ├── app_theme.dart               AppThemeMode enum
│   └── app_exceptions.dart          Four typed exceptions
├── theme/
│   └── app_colors.dart              Semantic colour roles for both themes
├── services/
│   ├── api_service.dart             Dual-provider rate client
│   ├── storage_service.dart         Encrypted Hive wrapper
│   └── pinned_http_client.dart      Host allowlist + cert rejection
├── repositories/
│   ├── currency_repository.dart     Rate data access
│   └── conversion_repository.dart   History data access
├── viewmodels/
│   ├── converter_viewmodel.dart     Conversion logic, 300 ms debounce
│   ├── history_viewmodel.dart       History CRUD + search
│   ├── trend_viewmodel.dart         Historical data, 200 ms debounce
│   └── theme_viewmodel.dart         Theme state + persistence
├── widgets/
│   ├── settings_dialog.dart         About + dark-mode switch
│   └── swit_xchange_logo.dart       Brand mark (currently unused)
└── screens/
    ├── home_screen.dart             Converter
    ├── history_screen.dart          History
    ├── trend_screen.dart            Trends
    └── currency_picker_screen.dart  Searchable picker sheet
```

Every file carries inline comments explaining the non-obvious decisions.

---

## Tech stack

| Package | Version | Role |
|---|---|---|
| `provider` | ^6.1.2 | State management |
| `hive` · `hive_flutter` | ^2.2.3 · ^1.1.0 | Encrypted local database |
| `http` | ^1.2.0 | Network transport |
| `fl_chart` | ^0.70.2 | Trend chart |
| `intl` | ^0.20.2 | Date and number formatting |
| `uuid` | ^4.5.1 | Record identifiers |
| `flutter_lints` | ^6.0.0 | Lint rules (dev) |
| `flutter_launcher_icons` | ^0.14.3 | Icon generation (dev) |

---

## Security

| Control | Status | Implementation |
|---|---|---|
| Currency code validation | Enforced | `^[A-Z]{3}$` checked before any URL is built |
| Amount bound | Enforced | Values above `1e15` rejected in `ConverterViewModel` |
| Response validation | Enforced | Status code, `content-type` and safe JSON decode |
| Typed exceptions | Enforced | Four distinct types, caught by name at call sites |
| Encryption at rest | Enforced | AES-256 via `HiveAesCipher`; 32-byte key from `Random.secure()`, held in a separate box |
| Host allowlist | Enforced | Four permitted domains; anything else throws before a socket opens |
| Invalid certificate rejection | Enforced | `badCertificateCallback` returns `false` |
| Request rate limiting | Enforced | Debounced dispatch (300 ms converter, 200 ms trends) |
| Android backup | Enforced | `android:allowBackup="false"` |
| Static analysis | Enforced | `strict-casts`, `strict-inference`, `strict-raw-types` + security lints |
| **True certificate pinning** | **Not implemented** | See below |

**On `PinnedHttpClient`.** Despite the name, this class does not pin a certificate or public key — there is no fingerprint comparison anywhere in it. It enforces the host allowlist and rejects invalid certificate chains, which is real transport hardening, but any valid certificate from any trusted CA for an allowlisted host is accepted. Its `catch` block also falls back to the unhardened inner client, so a failure in the hardened path silently downgrades the request. Both gaps are documented inline in the source.

No account, no telemetry, no analytics. The app has no backend; the only outbound traffic is public rate lookups containing nothing about the user.

---

## Testing

```bash
flutter test                    # 60 unit + widget tests
flutter test integration_test/  # 4 integration tests
flutter analyze                 # static analysis
```

| Layer | Count | Coverage |
|---|---|---|
| Unit | 38 | Repositories and ViewModels — state transitions, swap, save, and every failure branch |
| Widget | 22 | All four screens render correctly for a given state |
| Integration | 4 | End-to-end on a device: input → convert → save → verify |

```
test/
├── fakes/
│   ├── fake_currency_repository.dart      In-memory, with a shouldFail flag
│   ├── fake_conversion_repository.dart    In-memory
│   └── test_data.dart                     Sample fixtures
├── unit/
│   ├── currency_repository_test.dart      7
│   ├── conversion_repository_test.dart    9
│   ├── converter_viewmodel_test.dart     10
│   ├── history_viewmodel_test.dart        5
│   └── trend_viewmodel_test.dart          7
└── widget/
    ├── home_screen_test.dart              7
    ├── history_screen_test.dart           5
    ├── trend_screen_test.dart             5
    └── currency_picker_screen_test.dart   5

integration_test/
└── app_test.dart                          4
```

**Fakes over mocks.** Test doubles are hand-written in-memory implementations rather than generated mocks — readable, steppable in a debugger, no extra dependency, and error-path testing is a one-line `shouldFail = true`.

---

## CI/CD

`.github/workflows/ci.yml` runs on every push and pull request to `main`, as three jobs:

**`analyze-and-test`** → `flutter pub get` → `dart format --set-exit-if-changed` → `flutter analyze --no-pub` → `flutter test --no-pub`

**`build-android`** (needs `analyze-and-test`) → `flutter build apk --release` on Java 17

**`build-ios`** (needs `analyze-and-test`) → `flutter build ios --release --no-codesign` on macOS

`.github/dependabot.yml` opens weekly update PRs for pub packages and GitHub Actions.

---

## Getting started

**Prerequisites** — Flutter (stable channel), Dart SDK `^3.12.2`.

```bash
git clone <your-repository-url>
cd swift_xchange
flutter pub get
flutter run
```

No API key or `.env` file is needed.

### Builds

```bash
flutter build apk       # Android
flutter build ios       # iOS
flutter build web       # Web
flutter build windows   # Windows
```

---

## Known limitations

Recorded here because they are visible in the running app and a reader deserves to know which numbers are real.

**Buy and Sell prices are simulated.** In the Converter's market-rates table, only *Interbank Mid* is a fetched rate. *Our Buy Price* is `rate × 1.012` and *Our Sell Price* is `rate × 0.988` — a hardcoded ±1.2 % spread illustrating what a dealer margin looks like. They are not quotes and no counterparty will trade at them. The caption "Live precision pricing enabled" beneath the table is decorative text.

**Set Rate Alert does nothing.** The button is styled and responds, but its only effect is a "coming soon" snackbar. There is no threshold storage, background worker, or notification permission in the project.

**Market sentiment is a two-point comparison.** Bullish/Bearish is decided by `values.last >= values.first`. It ignores volatility, magnitude and any reversal in between, and a perfectly flat rate reads Bullish.

**No offline rate caching.** History reads offline, but rates are never cached — losing connectivity produces an error state rather than a stale-but-useful figure.

**Trend pair is fixed.** The Trends screen is hardcoded to the `TrendState` defaults (USD/EUR). `TrendViewModel` already supports changing the pair; the UI does not expose it.

**Poppins is not bundled.** `ThemeData.fontFamily` is set to `'Poppins'`, but no font file ships with the app and there is no `fonts:` section in `pubspec.yaml` or a `google_fonts` dependency. The app therefore renders in the platform default font. Either add the font assets or remove the declaration.

**Dead code.** `DataCorruptionException` is declared but never thrown or caught — `StorageService.getConversions()` swallows corruption and returns an empty list instead. `SwitXchangeLogo` is a complete widget that nothing imports.

**Chart edge case.** If every value in a window is identical, `TrendState.minY` and `maxY` collapse to the same number and the chart axis degenerates. Rare, but unhandled.

---

## Roadmap

Ordered by risk rather than by appeal.

1. **Correctness** — implement real public-key pinning and remove the fallback that bypasses it; label the simulated buy/sell figures in the UI; resolve the Poppins declaration; delete or wire up the dead code.
2. **Resilience** — cache the last successful rate set with a fetched-at timestamp and serve stale-with-age on failure; add retry with backoff before failing over to the mirror.
3. **Capability** — real rate alerts (threshold storage, background check, local notification); replace naive sentiment with a moving average and volatility band; user-selectable trend pair; CSV export of history.

---

## Documentation

| File | Audience |
|---|---|
| `README.md` | This file — developers |
| `NON_DEVELOPER_GUIDE.md` | Non-technical readers; plain-English walkthrough |
| `SwiftXchange_Defense_Deck.html` | Presentation deck (open in a browser; Ctrl+P for PDF) |
| `TECHNICAL_GUIDE.md` | **Out of date** — describes a single Frankfurter v1 source and 41 currencies. Superseded by this file and the inline source comments |
| `SECURITY.md` | **Partly out of date** — documents a shared `AppException` base class that does not exist in the code |

---

## Licence

MIT. See [LICENSE](LICENSE) for full terms. You are free to use, modify, and distribute this software for any purpose, provided you include the copyright notice and this licence in any copies.

**Copyright © 2026 Jihan Kichoussi**

`pubspec.yaml` sets `publish_to: 'none'`, so the package is not intended for pub.dev.
