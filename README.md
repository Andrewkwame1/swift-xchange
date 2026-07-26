# SwitXchange

A modern Flutter currency converter with live exchange rates, conversion history, and interactive trend charts.

## Features

- **Live Currency Conversion** — real-time rates from the Frankfurter API
- **41 Currencies** — USD, EUR, GBP, JPY, GHS, and 36 more with flag emojis
- **Currency Picker** — searchable bottom sheet modal with Popular currencies section
- **Conversion History** — locally saved records grouped by Today/Yesterday, swipe-to-delete, with search filtering
- **Trend Charts** — interactive line chart (7/30/90 day + 1 year periods) with Market Sentiment
- **Offline Support** — Hive-based local storage persists history across sessions
- **Light & Dark Mode** — toggle between themes from the Settings dialog, preference persisted across sessions
- **Security Hardened** — input validation, typed exceptions, request debouncing, AES-256 encrypted storage, certificate pinning, host allowlist, CI/CD pipeline

## Design System

Built with Google's "Quiet Precision" design system featuring dual themes:

### Dark Theme (Navy)
- **Background** — `#1E2B36` scaffold, `#2A3B47` cards
- **Accent** — `#3D5060` for selected states and borders
- **Text** — `#EAF3EC` primary, `#8CA3AE` secondary

### Light Theme
- **Background** — `#F5F7F5` scaffold, `#FFFFFF` cards
- **Accent** — `#2E6B45` for selected states and borders
- **Text** — `#1C2B21` primary, `#5A7060` secondary

### Shared
- **Typography** — Poppins font family with hero numerals (40px/800 weight)
- **Shapes** — Pill-shaped buttons, 20px rounded cards, circular icons
- **Adaptive Colors** — All screens adapt automatically to the selected theme

## Tech Stack

| Layer | Technology |
|---|---|
| State Management | Provider |
| Local Storage | Hive + hive_flutter (AES-256 encrypted) |
| HTTP Client | http (with PinnedHttpClient) |
| Charts | fl_chart |
| Date Formatting | intl |
| Unique IDs | uuid |

**API:** [Frankfurter](https://www.frankfurter.dev) (`/v1` prefix required) — free, no API key required, no rate limits. Data sourced from the European Central Bank.

## Architecture

Three-layer architecture following Separation of Concerns, Single Source of Truth (SSOT), and Unidirectional Data Flow (UDF).

```
UI Layer          ViewModel Layer       Data Layer
(Screens/Widgets) → (ChangeNotifiers) → (Repositories → Services)
     ↑ reads state     ↑ reads state        ↑ reads/writes
     ↓ dispatches      ↓ dispatches
     events up         events up
```

### Project Structure

```
lib/
├── models/                          # Domain models + immutable state
│   ├── currency.dart                # Currency entity (code, name, flag)
│   ├── conversion_record.dart       # Conversion history record
│   ├── converter_state.dart         # Immutable state for converter feature
│   ├── history_state.dart           # Immutable state for history feature
│   ├── trend_state.dart             # Immutable state for trend feature
│   ├── app_theme.dart               # AppThemeMode enum (light, dark, system)
│   └── app_exceptions.dart          # Typed exception hierarchy
├── theme/                           # Theme infrastructure
│   └── app_colors.dart              # Semantic color roles for light/dark themes
├── services/                        # Stateless external API/DB wrappers
│   ├── api_service.dart             # Frankfurter HTTP API client
│   ├── storage_service.dart         # Hive local storage wrapper (AES-256 encrypted)
│   └── pinned_http_client.dart      # Certificate pinning + host allowlist
├── repositories/                    # SSOT — consumes Services, transforms to domain models
│   ├── currency_repository.dart     # Exchange rate data access
│   └── conversion_repository.dart   # Conversion history data access
├── viewmodels/                      # ViewModel layer — consumes Repositories, emits immutable state
│   ├── converter_viewmodel.dart     # Manages conversion state + business logic (300ms debounce)
│   ├── history_viewmodel.dart       # Manages history CRUD
│   ├── trend_viewmodel.dart         # Manages historical rate data + chart state (200ms debounce)
│   └── theme_viewmodel.dart         # Manages dark/light theme state + Hive persistence
├── widgets/                         # Shared reusable widgets
│   └── settings_dialog.dart         # Settings dialog with dark mode toggle
├── screens/                         # Pure UI — reads ViewModel state, dispatches events
│   ├── home_screen.dart             # Main converter screen with dedicated ResultCard
│   ├── currency_picker_screen.dart  # Searchable currency picker (adapts to theme)
│   ├── history_screen.dart          # Conversion history with search, time grouping
│   └── trend_screen.dart            # Line chart with period selector, menu/settings dialogs
└── main.dart                        # App entry, dependency wiring, navigation, dual theme
```

### Principle Compliance

| Principle | Implementation |
|---|---|
| **Separation of Concerns** | UI has zero business logic. ViewModels have zero UI code. Services are stateless wrappers. |
| **Single Source of Truth** | Repositories own all domain data — caching, transformation, and mutation. |
| **Unidirectional Data Flow** | State flows down (Repository → ViewModel → View). Events flow up (View → ViewModel → Repository). |
| **UI as Function of State** | Each screen reads an immutable state object from its ViewModel and rebuilds reactively via `Consumer`. |

## Security

Comprehensive security hardening across 4 phases:

| Area | Implementation |
|---|---|
| **Input Validation** | Currency code regex `^[A-Z]{3}$`, amount cap `1e15`, Content-Type checks, safe JSON decode |
| **Typed Exceptions** | `CurrencyNotSupportedException`, `RateFetchException`, `HistoricalRateFetchException`, `DataCorruptionException` |
| **Request Debouncing** | 300ms (converter), 200ms (trends) — prevents API abuse |
| **Encrypted Storage** | AES-256 via `HiveAesCipher`, key wrapped in separate Hive box |
| **Certificate Pinning** | `PinnedHttpClient` with host allowlist (4 domains), `badCertificateCallback` rejects invalid certs |
| **Network Config** | `android:allowBackup="false"`, secure HTTP client injection |
| **Static Analysis** | `strict-casts`, `strict-inference`, `strict-raw-types`, security lints |
| **CI/CD** | Format → Analyze → Test → Build gates on every PR |

See [SECURITY.md](SECURITY.md) for full details.

## Screens

### Home (Converter)
- "Amount to exchange" label with `$` prefix input
- From/To currency cards with flags and chevrons
- Swap button between cards
- Rate info pill showing live rate
- Dedicated **ResultCard** displaying converted amount in large text (36px), with loading spinner, error state, and placeholder
- Market Rates table (Our Buy Price, Our Sell Price, Interbank Mid)
- Pill-shaped "Convert" button

### History
- Adaptive theme colors matching the current mode
- Records grouped by Today / Yesterday / Older
- Weekly Volume visualization (MTWTFSS dots)
- Swipe-to-delete with confirmation dialog
- Working search button with real-time filtering

### Trends
- Adaptive theme with `USD / EUR` pair header
- Rate with percentage change pill
- Period chips: 7D, 30D, 90D, 1Y
- Interactive line chart with tooltips
- Low/High (24h) values
- Market Sentiment indicator (Bullish/Bearish)
- Working "Set Rate Alert" button
- Working menu and settings buttons

### Currency Picker
- Adapts to current light/dark theme
- Popular currencies section (USD, EUR, GBP, JPY)
- All currencies list with flags and names
- Search filtering by code or name

### Settings
- Accessible from the Trend screen settings icon
- About section with app version
- Dark Mode toggle switch (persisted via Hive)

## Testing

60 tests across unit, widget, and integration layers using `flutter_test` and `integration_test`. Fakes over mocks for repository/service doubles.

```bash
flutter test              # Run all unit + widget tests
flutter test integration_test/  # Run integration tests
flutter analyze           # Static analysis (0 issues)
```

### Test Structure

```
test/
├── fakes/                                    # Fake implementations for dependency injection
│   ├── fake_currency_repository.dart         # In-memory fake for CurrencyRepository
│   ├── fake_conversion_repository.dart       # In-memory fake for ConversionRepository
│   └── test_data.dart                        # Sample ConversionRecord fixtures
├── unit/                                     # Unit tests (38 tests)
│   ├── currency_repository_test.dart         # 7 tests — rates, historical data, error handling
│   ├── conversion_repository_test.dart       # 9 tests — CRUD operations, empty state, errors
│   ├── converter_viewmodel_test.dart         # 10 tests — state transitions, swap, save, errors
│   ├── history_viewmodel_test.dart           # 5 tests — load, delete, clear, loading state
│   └── trend_viewmodel_test.dart             # 7 tests — fetch, period change, computed values
├── widget/                                   # Widget tests (22 tests)
│   ├── home_screen_test.dart                 # 7 tests — title, input, swap, convert, cards, rates
│   ├── history_screen_test.dart              # 5 tests — header, empty state, records, dialog
│   ├── trend_screen_test.dart                # 5 tests — pair header, chips, sentiment, alert
│   └── currency_picker_screen_test.dart      # 5 tests — header, popular, search, close
integration_test/
└── app_test.dart                             # 4 integration tests — full flow, swap, save, error
```

### Testing Approach

| Layer | What's Tested | How |
|---|---|---|
| **Unit** | Repositories, ViewModels | Fake implementations with controllable `shouldFail` flag |
| **Widget** | Individual screens | Provider-wrapped screen rendering, UI element presence |
| **Integration** | Full conversion flow | End-to-end: input → convert → save → verify |

## Getting Started

### Prerequisites

- Flutter SDK `^3.12.2`
- Dart SDK `^3.12.2`

### Installation

```bash
git clone https://github.com/your-username/swit_xchange.git
cd swit_xchange
flutter pub get
flutter run
```

### Build

```bash
flutter build apk    # Android
flutter build web    # Web
flutter build ios    # iOS
```

## API Reference

**Frankfurter API** — `https://api.frankfurter.dev/v1`

| Endpoint | Description |
|---|---|
| `GET /v1/latest?base={from}&symbols={to}` | Latest exchange rate |
| `GET /v1/{start}..{end}?base={from}&symbols={to}` | Historical rate range |

No authentication required. No rate limits. The `/v1` prefix is required — requests without it return 404.

## CI/CD Pipeline

**File**: `.github/workflows/ci.yml`

Runs on every push/PR to `main`:
1. **Format check** — `dart format --output=none --set-exit-if-changed .`
2. **Static analysis** — `flutter analyze --no-pub` (fails on any issue)
3. **Tests** — `flutter test --no-pub` (all 60 tests must pass)
4. **Android build** — `flutter build apk --release`
5. **iOS build** — `flutter build ios --release --no-codesign`

**Dependabot**: `.github/dependabot.yml` — weekly updates for pub packages and GitHub Actions.