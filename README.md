# SwitXchange

A modern Flutter currency converter with live exchange rates, conversion history, and interactive trend charts.

## Features

- **Live Currency Conversion** — real-time rates from the Frankfurter API
- **41 Currencies** — USD, EUR, GBP, JPY, GHS, and 36 more with flag emojis
- **Currency Picker** — searchable bottom sheet modal with Popular currencies section
- **Conversion History** — locally saved records grouped by Today/Yesterday, swipe-to-delete, with search filtering
- **Trend Charts** — interactive line chart (7/30/90 day + 1 year periods) with Market Sentiment
- **Offline Support** — Hive-based local storage persists history across sessions

## Design System

Built with Google's "Quiet Precision" design system featuring:

- **Dark Theme (Navy)** — `#1E2B36` background used consistently across all screens
- **Surface Colors** — `#2A3B47` cards, `#3D5060` accents, `#8CA3AE` secondary text
- **Typography** — Poppins font family with hero numerals (48px/800 weight)
- **Shapes** — Pill-shaped buttons, 20px rounded cards, circular icons
- **Neutral Tones** — No red/green semantic colors; directional indicators use surface contrast

## Tech Stack

| Layer | Technology |
|---|---|
| State Management | Provider |
| Local Storage | Hive + hive_flutter |
| HTTP Client | http |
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
│   └── trend_state.dart             # Immutable state for trend feature
├── services/                        # Stateless external API/DB wrappers
│   ├── api_service.dart             # Frankfurter HTTP API client
│   └── storage_service.dart         # Hive local storage wrapper
├── repositories/                    # SSOT — consumes Services, transforms to domain models
│   ├── currency_repository.dart     # Exchange rate data access
│   └── conversion_repository.dart   # Conversion history data access
├── viewmodels/                      # ViewModel layer — consumes Repositories, emits immutable state
│   ├── converter_viewmodel.dart     # Manages conversion state + business logic
│   ├── history_viewmodel.dart       # Manages history CRUD
│   └── trend_viewmodel.dart         # Manages historical rate data + chart state
├── screens/                         # Pure UI — reads ViewModel state, dispatches events
│   ├── home_screen.dart             # Main converter screen (dark navy theme, Currency?-typed _CurrencyCard)
│   ├── currency_picker_screen.dart  # Searchable currency picker (light sage theme bottom sheet)
│   ├── history_screen.dart          # Conversion history with search, time grouping, menu/settings dialogs (dark theme)
│   └── trend_screen.dart            # Line chart with period selector, menu/settings dialogs (dark theme)
└── main.dart                        # App entry, dependency wiring, navigation
```

### Principle Compliance

| Principle | Implementation |
|---|---|
| **Separation of Concerns** | UI has zero business logic. ViewModels have zero UI code. Services are stateless wrappers. |
| **Single Source of Truth** | Repositories own all domain data — caching, transformation, and mutation. |
| **Unidirectional Data Flow** | State flows down (Repository → ViewModel → View). Events flow up (View → ViewModel → Repository). |
| **UI as Function of State** | Each screen reads an immutable state object from its ViewModel and rebuilds reactively via `Consumer`. |

## Screens

### Home (Converter)
- "Amount to exchange" label with `$` prefix input
- From/To currency cards with flags and chevrons
- Swap button between cards
- Rate info pill showing live rate
- Market Rates table (Our Buy Price, Our Sell Price, Interbank Mid)
- Pill-shaped "Convert" button

### History
- Dark navy theme (`#1E2B36`) matching the converter
- Records grouped by Today / Yesterday / Older
- Weekly Volume visualization (MTWTFSS dots)
- Swipe-to-delete with confirmation dialog
- Working search button with real-time filtering
- Working menu and settings buttons

### Trends
- Dark navy theme with `USD / EUR` pair header
- Rate with percentage change pill
- Period chips: 7D, 30D, 90D, 1Y
- Interactive line chart with tooltips
- Low/High (24h) values
- Market Sentiment indicator (Bullish/Bearish)
- Working "Set Rate Alert" button
- Working menu and settings buttons

### Currency Picker
- Light sage theme bottom sheet
- Popular currencies section (USD, EUR, GBP, JPY)
- All currencies list with flags and names
- Search filtering by code or name

## Testing

61 tests across unit, widget, and integration layers using `flutter_test` and `integration_test`. Fakes over mocks for repository/service doubles.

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
└── widget_test.dart                          # 1 smoke test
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
