# SwitXchange — Technical Deep Dive

A complete, beginner-friendly technical walkthrough of every layer, file, class, and concept in the SwitXchange Flutter currency converter app.

---

## Table of Contents

1. [What This App Does](#1-what-this-app-does)
2. [How to Run It](#2-how-to-run-it)
3. [Architecture Overview](#3-architecture-overview)
4. [The Three Layers in Plain English](#4-the-three-layers-in-plain-english)
5. [File-by-File Walkthrough](#5-file-by-file-walkthrough)
   - 5.1 [Entry Point — main.dart](#51-entry-point--maindart)
   - 5.2 [Models](#52-models)
   - 5.3 [Theme Infrastructure](#53-theme-infrastructure)
   - 5.4 [Services](#54-services)
   - 5.5 [Repositories](#55-repositories)
   - 5.6 [ViewModels](#56-viewmodels)
   - 5.7 [Screens](#57-screens)
   - 5.8 [Shared Widgets](#58-shared-widgets)
6. [Data Flow — A Conversion From Start to Finish](#6-data-flow--a-conversion-from-start-to-finish)
7. [State Management Explained](#7-state-management-explained)
8. [Testing Explained](#8-testing-explained)
9. [Dependencies Explained](#9-dependencies-explained)
10. [Glossary](#10-glossary)

---

## 1. What This App Does

SwitXchange is a currency converter. You pick two currencies, type an amount, and it tells you the result using real-time exchange rates from the European Central Bank (via the Frankfurter API).

It has three screens:

- **Converter** — The main screen. Enter an amount, pick "From" and "To" currencies, see the result instantly in a dedicated ResultCard. Shows a Market Rates table with Our Buy/Sell prices and Interbank Mid rate. Save conversions to history.
- **History** — A list of every conversion you've saved, grouped by Today/Yesterday/Older. Swipe left to delete one, or tap the delete icon to clear all. Includes a search button for real-time filtering.
- **Trends** — A line chart showing how the exchange rate between two currencies has changed over 7, 30, 90 days, or 1 year. Shows Market Sentiment (Bullish/Bearish) and a Rate Alert button. Includes working menu and settings buttons.

### Light & Dark Mode

The app supports **light and dark themes**. Users can toggle between them from the Settings dialog on the Trend screen. The theme preference is persisted across app sessions using Hive local storage.

### Design System

The app follows Google's "Quiet Precision" design philosophy with two complete color themes:

| Theme | Background | Cards | Text | Accent | Use |
|---|---|---|---|---|---|
| **Dark (Navy)** | `#1E2B36` | `#2A3B47` | `#EAF3EC` | `#3D5060` | All screens in dark mode |
| **Light** | `#F5F7F5` | `#FFFFFF` | `#1C2B21` | `#2E6B45` | All screens in light mode |

Typography uses **Poppins** throughout with a "one hero number" rule — each screen has a single dominant numeral for focus.

---

## 2. How to Run It

```bash
# Install dependencies
flutter pub get

# Run on a connected device or emulator
flutter run

# Run all 60 tests
flutter test

# Run integration tests
flutter test integration_test/

# Check for code issues
flutter analyze
```

No API key is needed. The Frankfurter API is completely free.

---

## 3. Architecture Overview

The app uses a **three-layer architecture**:

```
┌─────────────────────────────────────────────┐
│              UI LAYER                       │
│  Screens + Widgets                          │
│  (Pure presentation — reads state,          │
│   dispatches user actions)                  │
├─────────────────────────────────────────────┤
│            VIEWMODEL LAYER                  │
│  ChangeNotifiers                            │
│  (Business logic — consumes Repositories,   │
 holds immutable state, calls notifyListeners)│
├─────────────────────────────────────────────┤
│              DATA LAYER                     │
│  Repositories → Services                    │
│  (API calls, local storage,                 │
│   data transformation)                      │
└─────────────────────────────────────────────┘
```

Data flows **down** (from API → Repository → ViewModel → Screen). User actions flow **up** (from Screen → ViewModel → Repository). This is called **Unidirectional Data Flow (UDF)**.

### Why This Architecture?

| Problem Without It | Solution With It |
|---|---|
| Screen handles API calls, business logic, AND rendering — impossible to test | Each layer has one job. You can test ViewModels without rendering any UI |
| Changing the API means rewriting screen code | Swap ApiService for a fake in tests without touching any screen |
| Two screens showing the same data get out of sync | Both screens read from the same ViewModel (Single Source of Truth) |

---

## 4. The Three Layers in Plain English

### Layer 1: Services (The "Messengers")

Services talk to the outside world. They know nothing about your app.

- `ApiService` sends HTTP requests to the Frankfurter API and returns raw JSON data
- `StorageService` reads and writes to Hive (a local database) and persists theme preferences

Think of them as postal workers — they deliver letters (data) but don't write them.

### Layer 2: Repositories (The "Librarians")

Repositories sit between Services and the rest of the app. They are the **Single Source of Truth** for data.

- `CurrencyRepository` wraps `ApiService` — it's the only thing that touches exchange rates
- `ConversionRepository` wraps `StorageService` — it's the only thing that touches saved conversions

Think of them as librarians — they organize information so the rest of the app doesn't have to worry about where it comes from.

### Layer 3: ViewModels (The "Managers")

ViewModels hold the app's state and business logic. They are `ChangeNotifier`s — when their state changes, they call `notifyListeners()` and all listening screens rebuild.

- `ConverterViewModel` — handles currency conversion (swap, convert, save)
- `HistoryViewModel` — handles the history list (load, delete, clear)
- `TrendViewModel` — handles trend chart data (fetch, period change)
- `ThemeViewModel` — handles light/dark theme state and persistence

Think of them as restaurant managers — they take your order (user action), talk to the kitchen (Repository), and bring back the food (updated state).

### Layer 0: Screens and Widgets (The "Waiters")

Screens are pure UI. They read state from ViewModels and display it. When the user taps something, they call a method on the ViewModel. Screens contain **zero business logic**.

- `HomeScreen` — the converter interface with dedicated ResultCard
- `HistoryScreen` — the history list with search (adaptive theme colors)
- `TrendScreen` — the chart with menu and settings (adaptive theme colors)
- `CurrencyPickerScreen` — a searchable currency picker bottom sheet (adaptive theme colors)

---

## 5. File-by-File Walkthrough

### 5.1 Entry Point — main.dart

**What it does:** Wires everything together and launches the app.

```
main() →
  1. Creates ApiService (HTTP client)
  2. Creates StorageService and initializes Hive
  3. Creates CurrencyRepository (wraps ApiService)
  4. Creates ConversionRepository (wraps StorageService)
  5. Passes repositories + storageService to SwitXchangeApp
  6. SwitXchangeApp creates ViewModels using the repositories
  7. SwitXchangeApp creates ThemeViewModel using storageService
  8. Sets up dual ThemeData (light + dark) and themeMode from ThemeViewModel
  9. Sets up the bottom navigation bar (Converter, History, Trends)
```

**Key concept — Dependency Injection:**
Instead of each file creating its own ApiService, we create it once in `main()` and pass it down. This is called "dependency injection" — you inject (provide) dependencies from the outside rather than creating them internally.

```dart
// main.dart creates it once
final apiService = ApiService();

// Passes it to the repository
final currencyRepository = CurrencyRepository(apiService: apiService);

// Repository stores it and uses it
class CurrencyRepository {
  final ApiService _apiService;  // <-- stored here
  CurrencyRepository({required this._apiService});
}
```

**Why?** Because in tests, you can pass a `FakeCurrencyRepository` instead, and the ViewModel won't know the difference. This is called "coding to an interface."

**Navigation:**
The app uses a `NavigationBar` with 3 tabs. `MainNavigation` is a `StatefulWidget` that tracks which tab is selected (`_currentIndex`) and switches between `HomeScreen`, `HistoryScreen`, and `TrendScreen`.

```dart
final _screens = const [
  HomeScreen(),    // index 0 — Converter
  HistoryScreen(), // index 1 — History
  TrendScreen(),   // index 2 — Trends
];
```

When the History tab is tapped, it also calls `loadHistory()` to refresh the data from storage.

**Theme:**
The app uses `Consumer<ThemeViewModel>` to dynamically switch between light and dark `ThemeData`:

```dart
MaterialApp(
  themeMode: themeVm.flutterThemeMode,  // ThemeMode.light, .dark, or .system
  theme: ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: Color(0xFFF5F7F5),  // Light background
    fontFamily: 'Poppins',
    colorScheme: ColorScheme.light(
      primary: Color(0xFF1C2B21),
      secondary: Color(0xFF5A7060),
      surface: Color(0xFFFFFFFF),
    ),
  ),
  darkTheme: ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: Color(0xFF1E2B36),  // Navy dark
    fontFamily: 'Poppins',
    colorScheme: ColorScheme.dark(
      primary: Color(0xFFEAF3EC),
      secondary: Color(0xFF8CA3AE),
      surface: Color(0xFF2A3B47),
    ),
  ),
)
```

The `ThemeViewModel` is added to the `MultiProvider` alongside the three feature ViewModels, making it accessible throughout the widget tree.

---

### 5.2 Models

Models are plain Dart classes. They hold data and nothing else — no API calls, no business logic, no Flutter widgets.

#### currency.dart — The Currency Entity

```dart
class Currency {
  final String code;    // "USD"
  final String name;    // "US Dollar"
  final String flag;    // "🇺🇸" (emoji)
}
```

- Contains a `static const allCurrencies` list with 41 currencies (USD, EUR, GBP, JPY, GHS, etc.)
- Has `findByCode("USD")` to look up a currency by its 3-letter code
- Overrides `==` and `hashCode` so two Currency objects with the same code are considered equal

**What is `static const`?**
- `static` means it belongs to the class, not to any instance. You access it as `Currency.allCurrencies`, not `someCurrency.allCurrencies`.
- `const` means it's a compile-time constant — it never changes. This is efficient because Flutter doesn't need to rebuild it.

#### conversion_record.dart — A Saved Conversion

```dart
class ConversionRecord {
  final String id;            // "a1b2c3d4-..." (UUID)
  final String fromCurrency;  // "USD"
  final String toCurrency;    // "EUR"
  final double amount;        // 100.0
  final double result;        // 92.0
  final double rate;          // 0.92
  final DateTime timestamp;   // 2025-01-15 10:30:00
}
```

Has `toJson()` and `fromJson()` methods for serialization (converting to/from JSON so it can be stored in Hive).

#### converter_state.dart — The Converter Screen's State

This is the **immutable state** for the converter feature. It's a plain class with `final` fields — once created, it cannot be changed.

```dart
class ConverterState {
  final String fromCurrency;       // "USD"
  final String toCurrency;         // "EUR"
  final double amount;             // 1.0
  final double result;             // 0.92
  final double rate;               // 0.92
  final ConversionStatus status;   // idle | loading | success | error
  final String? errorMessage;      // null or "Failed to fetch rate..."
}
```

**Computed getters** (derived from the stored data):
```dart
bool get isLoading => status == ConversionStatus.loading;
bool get hasError => status == ConversionStatus.error;
bool get canSave => rate > 0 && !isLoading;
```

**The `copyWith` pattern:**
Since the state is immutable, you can't change it directly. Instead, `copyWith` creates a new instance with the changes you want:

```dart
// Before: fromCurrency = "USD", toCurrency = "EUR"
_state = _state.copyWith(fromCurrency: "GBP");
// After: fromCurrency = "GBP", toCurrency = "EUR" (everything else unchanged)
```

This is the standard Flutter pattern for immutable state. Every state change creates a new object. This is important because:
1. It guarantees the UI always shows consistent data
2. It makes state changes predictable and traceable
3. It prevents accidental mutations

#### history_state.dart — The History Screen's State

```dart
class HistoryState {
  final List<ConversionRecord> records;  // the saved conversions
  final bool isLoading;                   // loading indicator
}
```

Simple and clean. `isEmpty` is a computed getter: `bool get isEmpty => records.isEmpty;`

#### trend_state.dart — The Trend Screen's State

The most complex state model. Holds historical rate data and computes chart values:

```dart
class TrendState {
  final String fromCurrency;
  final String toCurrency;
  final int selectedDays;               // 7, 30, 90, or 365
  final Map<String, double> historicalRates;  // {"2025-01-15": 0.92, ...}
  final TrendStatus status;
}
```

**Computed getters for the chart:**
```dart
List<String> get sortedDates => historicalRates.keys.toList()..sort();
List<double> get sortedValues => sortedDates.map((d) => historicalRates[d]!).toList();

double get minY => /* lowest value minus 15% padding */;
double get maxY => /* highest value plus 15% padding */;
double get currentValue => sortedValues.last;   // most recent rate
double get highValue => /* maximum value */;
double get lowValue => /* minimum value */;
```

#### app_theme.dart — Theme Mode Enum

```dart
enum AppThemeMode { light, dark, system }
```

A simple enum representing the three possible theme modes. Used by `ThemeViewModel` to manage which theme is active.

---

### 5.3 Theme Infrastructure

#### app_colors.dart — Semantic Color Roles

This file defines the complete color palettes for both light and dark themes using abstract classes and a factory method:

```dart
abstract class ColorPalette {
  final Color scaffold;         // page background
  final Color surface;          // card/surface background
  final Color surfaceAlt;       // alternate surface
  final Color accent;           // accent/highlight color
  final Color textPrimary;      // main text color
  final Color textSecondary;    // muted/secondary text
  final Color border;           // divider/border color
  final Color currencyPickerBg; // currency picker background
  final Color currencyPickerTile; // currency picker tile background
  // ... and more
}
```

Two concrete implementations:
- `_DarkColors` — navy palette (`#1E2B36` scaffold, `#2A3B47` surface, `#EAF3EC` text)
- `_LightColors` — light palette (`#F5F7F5` scaffold, `#FFFFFF` surface, `#1C2B21` text)

Access via:
```dart
final colors = AppColors.of(context);  // returns _DarkColors or _LightColors
colors.scaffold   // Color — the correct scaffold color for the current theme
colors.textPrimary // Color — the correct text color for the current theme
```

Screens use `AppColors.of(context)` instead of hardcoded `Color(0xFF...)` values, making every widget automatically adapt to the current theme.

---

### 5.4 Services

#### api_service.dart — The Frankfurter API Client

This file makes HTTP requests to `https://api.frankfurter.dev/v1`. The `/v1` prefix is required — requests without it return 404.

**Constructor accepts an optional `http.Client`:**
```dart
class ApiService {
  final http.Client _httpClient;
  ApiService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();
}
```

**Why optional?** In tests, you can pass a fake HTTP client that returns predetermined responses instead of making real network calls. In production, it defaults to a real `http.Client()`.

**Three methods:**

1. `getConversionRate(from: "USD", to: "EUR")` → Returns `0.92`
2. `getHistoricalRates(base: "USD", target: "EUR", startDate: ..., endDate: ...)` → Returns `{"2025-01-15": 0.92, "2025-01-16": 0.921, ...}`

**Error handling:** If the API returns a non-200 status code, the method throws an `Exception`. The ViewModel catches this and sets the error state.

#### storage_service.dart — The Hive Local Database

Hive is a lightweight key-value database for Flutter. It stores data on the device so it persists when the app is closed.

**How it works:**
```
Hive Box ("conversions")
├── Key: "conversion_list"
│   └── Value: '[{"id":"abc","from":"USD","to":"EUR",...}, ...]'
└── Key: "theme_mode"
    └── Value: 'dark'  (or 'light' or 'system')
```

**Methods:**
```dart
init()                          // Opens the Hive box
saveConversion(record)          // Adds a record to the front of the list
getConversions()                // Returns all saved records
deleteConversion(id)            // Removes a record by ID
clearConversions()              // Deletes everything
saveThemeMode(String mode)      // Persists theme preference ('dark', 'light', 'system')
getThemeMode()                  // Returns saved theme mode or null
```

---

### 5.5 Repositories

#### currency_repository.dart

Wraps `ApiService`. All methods pass through to the service:

```dart
getConversionRate(from, to)     → _apiService.getConversionRate(from, to)
getHistoricalRates(...)         → _apiService.getHistoricalRates(...)
```

**"But why have a Repository if it just passes everything through?"**

Two reasons:
1. **Abstraction** — ViewModels depend on `CurrencyRepository`, not `ApiService`. If you switch from Frankfurter to a different API, you only change the Repository, not every ViewModel.
2. **Testability** — In tests, you inject a `FakeCurrencyRepository` that returns hardcoded data. The ViewModel doesn't know the difference.

#### conversion_repository.dart

Wraps `StorageService`. Same pattern:

```dart
getAll()       → _storageService.getConversions()
save(record)   → _storageService.saveConversion(record)
delete(id)     → _storageService.deleteConversion(id)
clearAll()     → _storageService.clearConversions()
```

---

### 5.6 ViewModels

ViewModels are the heart of the app. They extend `ChangeNotifier` (from Flutter's `provider` package) and expose immutable state.

#### converter_viewmodel.dart — The Conversion Engine

```dart
class ConverterViewModel extends ChangeNotifier {
  final CurrencyRepository _currencyRepository;
  final ConversionRepository _conversionRepository;
  ConverterState _state = const ConverterState();
  ConverterState get state => _state;
```

**State exposure pattern:**
- `_state` is private (with underscore prefix) — nothing outside this class can modify it
- `state` is a public getter — anyone can READ it, but not WRITE to it
- This enforces immutability at the class level

**User actions → state changes:**

```dart
setFromCurrency("GBP")
  → _state = _state.copyWith(fromCurrency: "GBP")
  → notifyListeners()   // tells screens to rebuild
  → convert()           // fetches new rate for GBP → EUR

setAmount(100)
  → _state = _state.copyWith(amount: 100)
  → notifyListeners()
  → convert()           // recalculates result

swapCurrencies()
  → _state = _state.copyWith(fromCurrency: toCurrency, toCurrency: fromCurrency)
  → notifyListeners()
  → convert()
```

**The convert() method — step by step:**

```dart
Future<void> convert() async {
  // 1. If amount is zero or negative, clear the result
  if (_state.amount <= 0) {
    _state = _state.copyWith(result: 0, rate: 0);
    notifyListeners();
    return;
  }

  // 2. Set status to loading (UI shows spinner)
  _state = _state.copyWith(status: ConversionStatus.loading, clearError: true);
  notifyListeners();

  try {
    // 3. Fetch the rate from the API via the Repository
    final conversionRate = await _currencyRepository.getConversionRate(
      from: _state.fromCurrency,
      to: _state.toCurrency,
    );

    // 4. Calculate the result and set status to success
    _state = _state.copyWith(
      rate: conversionRate,
      result: _state.amount * conversionRate,
      status: ConversionStatus.success,
    );
  } catch (e) {
    // 5. If anything fails, set error state
    _state = _state.copyWith(
      status: ConversionStatus.error,
      errorMessage: 'Failed to fetch rate. Check your connection.',
    );
  }

  notifyListeners();  // tell screens to rebuild with new state
}
```

#### history_viewmodel.dart — History CRUD + Search

```dart
loadHistory() {
  _state = _state.copyWith(isLoading: true);
  notifyListeners();

  final records = _conversionRepository.getAll();  // reads from Hive
  _state = _state.copyWith(records: records, isLoading: false);
  notifyListeners();
}

deleteRecord(String id) {
  await _conversionRepository.delete(id);  // deletes from Hive
  final updated = _state.records.where((r) => r.id != id).toList();
  _state = _state.copyWith(records: updated);
  notifyListeners();
}

clearAll() {
  await _conversionRepository.clearAll();  // clears Hive
  _state = _state.copyWith(records: []);
  notifyListeners();
}
```

**Search functionality:**
The HistoryViewModel maintains search state and provides a filtered list of records:

```dart
String _searchQuery = '';
bool _isSearching = false;

List<ConversionRecord> get filteredRecords {
  if (_searchQuery.isEmpty) return _state.records;
  return _state.records.where((r) =>
      r.fromCurrency.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      r.toCurrency.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      r.amount.toString().contains(_searchQuery)).toList();
}

void toggleSearch() {
  _isSearching = !_isSearching;
  if (!_isSearching) _searchQuery = '';
  notifyListeners();
}

void setSearchQuery(String query) {
  _searchQuery = query;
  notifyListeners();
}
```

#### trend_viewmodel.dart — Historical Data + Charts

```dart
fetchHistoricalRates() async {
  _state = _state.copyWith(status: TrendStatus.loading, clearError: true);
  notifyListeners();

  try {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: _state.selectedDays));

    final rates = await _currencyRepository.getHistoricalRates(
      base: _state.fromCurrency,
      target: _state.toCurrency,
      startDate: start,
      endDate: now,
    );

    _state = _state.copyWith(
      historicalRates: rates,      // Map<"2025-01-15", 0.92>
      status: TrendStatus.success,
    );
  } catch (e) {
    _state = _state.copyWith(
      status: TrendStatus.error,
      errorMessage: 'Failed to load historical data',
    );
  }
  notifyListeners();
}
```

#### theme_viewmodel.dart — Theme State Management

```dart
class ThemeViewModel extends ChangeNotifier {
  final StorageService _storageService;
  AppThemeMode _themeMode = AppThemeMode.dark;

  ThemeViewModel({required this._storageService}) {
    _loadThemeMode();  // reads saved preference from Hive
  }

  ThemeMode get flutterThemeMode {
    switch (_themeMode) {
      case AppThemeMode.light: return ThemeMode.light;
      case AppThemeMode.dark: return ThemeMode.dark;
      case AppThemeMode.system: return ThemeMode.system;
    }
  }

  bool get isDark => _themeMode == AppThemeMode.dark;

  void toggleTheme() {
    _setThemeMode(isDark ? AppThemeMode.light : AppThemeMode.dark);
  }

  void _setThemeMode(AppThemeMode mode) {
    _themeMode = mode;
    _storageService.saveThemeMode(mode.name);  // persist to Hive
    notifyListeners();  // triggers MaterialApp rebuild with new theme
  }

  void _loadThemeMode() {
    final saved = _storageService.getThemeMode();
    if (saved != null) {
      _themeMode = AppThemeMode.values.firstWhere(
        (e) => e.name == saved,
        orElse: () => AppThemeMode.dark,
      );
    }
    notifyListeners();
  }
}
```

---

### 5.7 Screens

#### home_screen.dart — The Main Converter

**Structure:**
```
Scaffold (backgroundColor: colors.scaffold — adaptive)
└── SafeArea
    └── Consumer<ConverterViewModel>     ← listens for state changes
        └── SingleChildScrollView
            └── Column
                ├── Title ("SwiftXchange" + icon)
                ├── "Amount to exchange" label
                ├── Amount Input Card ($ prefix + TextField)
                ├── Rate Info Pill ("1 USD = 0.92 EUR")
                ├── Swap Button (circular, centered)
                ├── From Currency Card (flag + code + chevron)
                ├── To Currency Card (flag + code + chevron)
                ├── ResultCard (dedicated result area)
                │   ├── Loading spinner
                │   ├── Error message
                │   ├── Large result text (36px) + currency code
                │   └── Placeholder text ("Enter an amount...")
                ├── Market Rates Section
                │   ├── "Our Buy Price" | rate
                │   ├── "Our Sell Price" | rate
                │   └── "Interbank Mid" | rate
                └── "Convert" Button (pill-shaped, adaptive colors)
```

**The `_ResultCard` widget:**
A dedicated card for displaying the conversion result, replacing the old FittedBox approach that shrank numbers. Shows:
- A "Converted Amount" label
- Loading: centered `CircularProgressIndicator`
- Error: error icon + message text
- Success: large result text (36px) + currency code
- Empty: placeholder "Enter an amount to see the result"

```dart
class _ResultCard extends StatelessWidget {
  final String? result;
  final bool isLoading;
  final bool hasError;
  final String? errorMessage;
  final String? toCurrency;
  final double rate;
  // ...
}
```

**How state flows to the UI:**

```dart
Consumer<ConverterViewModel>(
  builder: (context, vm, _) {
    final state = vm.state;  // read the current state
    final colors = AppColors.of(context);  // get theme colors

    return Column(
      children: [
        Text(state.result.toStringAsFixed(2),
          style: TextStyle(color: colors.textPrimary)),
        if (state.isLoading) CircularProgressIndicator(),
        if (state.hasError) Text(state.errorMessage ?? 'Error'),
        ElevatedButton(
          onPressed: state.canSave ? () => vm.saveConversion() : null,
        ),
      ],
    );
  },
)
```

**`Consumer` explained:**
`Consumer<ConverterViewModel>` is a widget that listens for changes to the ViewModel. Whenever `notifyListeners()` is called, the `builder` function runs again with fresh state. Only the widgets inside the builder rebuild — the rest of the screen stays the same.

#### currency_picker_screen.dart — The Searchable Picker

**Structure:**
```
DraggableScrollableSheet (slides up from bottom, adapts to current theme)
└── Container
    ├── Handle (gray bar at top)
    ├── Header ("SwiftXchange" title only — no icons)
    ├── Title ("Select Currency" + close button)
    ├── Search TextField
    ├── Popular Section (USD, EUR, GBP, JPY with flags)
    └── All Currencies List (flag + code + name + chevron)
```

Uses `AppColors.of(context)` for `currencyPickerBg`, `currencyPickerTile`, `currencyPickerText`, etc.

**Search filtering:**
```dart
String _searchQuery = '';

List<Currency> get _filteredCurrencies {
  if (_searchQuery.isEmpty) return Currency.allCurrencies;
  return Currency.allCurrencies
      .where((c) =>
          c.code.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          c.name.toLowerCase().contains(_searchQuery.toLowerCase()))
      .toList();
}
```

#### history_screen.dart — The History List

**Structure:**
```
Scaffold (backgroundColor: colors.scaffold — adaptive)
└── SafeArea
    └── Column
        ├── Header ("SwiftXchange" title only — no menu/settings icons)
        ├── Title Section ("History" + "Review your recent exchange activity")
        │   └── Search button (toggles search bar) + Delete button
        ├── Search Bar (appears when search is active, real-time filtering)
        └── Consumer<HistoryViewModel>
            ├── Empty State (if no records)
            │   ├── Receipt icon
            │   ├── "No conversions yet"
            │   └── "Your saved conversions will appear here"
            └── ListView (if records exist)
                ├── "Today" section header
                │   └── _HistoryTile (per record)
                ├── "Yesterday" section header
                │   └── _HistoryTile (per record)
                └── "Weekly Volume" section
                    └── MTWTFSS dots (filled = has data)
```

Uses `AppColors.of(context)` for all colors, making it fully theme-adaptive.

**Swipe to delete:**
Each tile is wrapped in a `Dismissible` widget. Swiping left shows a delete background and removes the record:

```dart
Dismissible(
  key: Key(record.id),
  direction: DismissDirection.endToStart,
  onDismissed: (_) {
    context.read<HistoryViewModel>().deleteRecord(record.id);
  },
  background: Container(
    color: colors.accent,
    child: Icon(Icons.delete_rounded, color: colors.textPrimary),
  ),
  child: /* the actual tile */,
)
```

#### trend_screen.dart — The Chart

**Structure:**
```
Scaffold (backgroundColor: colors.scaffold — adaptive)
└── SafeArea
    └── Consumer<TrendViewModel>
        └── SingleChildScrollView
            └── Column
                ├── Header (menu button → bottom sheet + "SwiftXchange" + settings button → SettingsDialog)
                ├── Pair Title ("USD / EUR")
                ├── Rate + Change Pill (0.9241 + 1.24% north)
                ├── Period Chips (7D | 30D | 90D | 1Y)
                ├── Chart Card (280px height, adaptive surface)
                │   ├── Loading spinner (while fetching)
                │   ├── Error state (with Retry button)
                │   └── LineChart (from fl_chart package)
                ├── Date + Rate Row
                ├── Low/High (24h) Row
                ├── Market Sentiment (Bullish/Bearish pill)
                └── "Set Rate Alert" Button (pill-shaped)
```

**The chart uses `fl_chart`:**
```dart
LineChart(
  LineChartData(
    spots: spots,
    minY: state.minY,
    maxY: state.maxY,
    lineBarsData: [
      LineChartBarData(
        spots: spots,
        isCurved: true,
        color: colors.textPrimary,  // adaptive color
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            colors: [colors.border.withValues(alpha: 0.3), colors.border.withValues(alpha: 0.0)],
          ),
        ),
      ),
    ],
  ),
)
```

---

### 5.8 Shared Widgets

#### settings_dialog.dart — The Settings Dialog

A reusable `StatelessWidget` used by the Trend screen (and potentially other screens):

```dart
class SettingsDialog extends StatelessWidget {
  static void show(BuildContext context) {
    showDialog(context: context, builder: (_) => const SettingsDialog());
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final themeVm = context.watch<ThemeViewModel>();

    return AlertDialog(
      // About section + Dark Mode toggle switch
      // Switch calls themeVm.toggleTheme()
    );
  }
}
```

The settings dialog contains:
1. **About** — displays "SwiftXchange v1.0.0"
2. **Dark Mode** — a `Switch` widget that toggles between light and dark themes

---

## 6. Data Flow — A Conversion From Start to Finish

Here's exactly what happens when you type "100" in the amount field and have USD → EUR selected:

```
1. User types "100" in the TextField
2. TextField.onChanged("100") fires
3. double.tryParse("100") → 100.0
4. vm.setAmount(100.0) is called
5. Inside ViewModel:
   a. _state = _state.copyWith(amount: 100.0)
   b. notifyListeners() → screens rebuild
   c. convert() is called
6. Inside convert():
   a. Status → loading
   b. notifyListeners() → screen shows spinner in ResultCard
   c. await _currencyRepository.getConversionRate(from: "USD", to: "EUR")
7. Inside CurrencyRepository:
   a. Calls _apiService.getConversionRate(from: "USD", to: "EUR")
8. Inside ApiService:
    a. Builds query params: {"base": "USD", "symbols": "EUR"}
    b. HTTP GET https://api.frankfurter.dev/v1/latest?base=USD&symbols=EUR
    c. Parses JSON: {"rates": {"EUR": 0.92}}
    d. Returns 0.92
9. Back in convert():
   a. result = 100.0 * 0.92 = 92.0
   b. Status → success
   c. notifyListeners() → screen rebuilds
10. ResultCard shows: "92.00" in large 36px text with "EUR" subtitle
11. Market Rates table shows:
    - Our Buy Price: 0.9312
    - Our Sell Price: 0.9089
    - Interbank Mid: 0.9200
```

---

## 7. State Management Explained

The app uses **Provider** — Flutter's recommended state management solution.

### How Provider Works

```
                    ┌─────────────────────────┐
                    │   MultiProvider (root)  │
                    │                         │
                    │  ┌───────────────────┐  │
                    │  │ ChangeNotifier    │  │
                    │  │ Provider          │  │
                    │  │                   │  │
                    │  │ ThemeViewModel    │  │
                    │  │ ConverterVM       │  │
                    │  └────────┬──────────┘  │
                    └───────────┼─────────────┘
                                │
                    ┌───────────┼─────────────┐
                    │           │             │
              ┌─────┴─────┐ ┌──┴───┐ ┌───────┴──────┐
              │ Consumer  │ │      │ │              │
              │ <Converter│ │      │ │              │
              │   VM>     │ │      │ │              │
              └───────────┘ └──────┘ └──────────────┘
```

1. **MultiProvider** at the root creates all ViewModels (including ThemeViewModel) and makes them available to the entire widget tree
2. **Consumer<T>** anywhere in the tree can access the nearest ViewModel of type T
3. When the ViewModel calls `notifyListeners()`, only the Consumer widgets rebuild

### Why Not setState()?

`setState()` only works within a single widget. If two screens need the same data (e.g., saving a conversion on the Home screen should update the History screen), `setState()` can't help. Provider solves this by putting the state in a ViewModel that both screens can access.

### The State Lifecycle

```
ViewModel created
    ↓
_initial state (e.g., ConverterState with default values)
    ↓
User action (e.g., setAmount(100))
    ↓
_state = _state.copyWith(amount: 100)
    ↓
notifyListeners()
    ↓
Consumer rebuilds with new state
    ↓
[repeat for every action]
```

---

## 8. Testing Explained

The app has **60 tests** across three layers, plus integration tests.

### Test Structure

```
test/
├── fakes/                          # Test doubles (fake implementations)
│   ├── fake_currency_repository.dart
│   ├── fake_conversion_repository.dart
│   └── test_data.dart              # Sample data for tests
├── unit/                           # Unit tests
│   ├── currency_repository_test.dart      (7 tests)
│   ├── conversion_repository_test.dart    (9 tests)
│   ├── converter_viewmodel_test.dart     (10 tests)
│   ├── history_viewmodel_test.dart        (5 tests)
│   └── trend_viewmodel_test.dart          (7 tests)
├── widget/                         # Widget tests
│   ├── home_screen_test.dart              (7 tests)
│   ├── history_screen_test.dart           (5 tests)
│   ├── trend_screen_test.dart             (5 tests)
│   └── currency_picker_screen_test.dart   (5 tests)
integration_test/
└── app_test.dart                   # 4 integration tests
```

### Fakes Over Mocks

The project uses **fakes** instead of mocks. A fake is a hand-written class that implements the same interface but with simplified behavior.

**FakeCurrencyRepository:**
```dart
class FakeCurrencyRepository implements CurrencyRepository {
  final Map<String, double> _rates = {'EUR': 0.92, 'GBP': 0.79, ...};
  bool shouldFail = false;

  @override
  Future<double> getConversionRate({required String from, required String to}) async {
    if (shouldFail) throw Exception('Network error');
    return _rates[to]!;
  }
  // ... all other methods
}
```

**Why fakes over mocks?**
- Fakes are readable — you can see exactly what they do
- Fakes are debuggable — you can step through them with a debugger
- Fakes don't need a mocking library dependency
- Fakes give you full control (e.g., `shouldFail = true` to test error handling)

### Unit Tests Example

```dart
test('setAmount updates amount and recalculates result', () async {
  viewModel = createViewModel();
  await Future.delayed(Duration(milliseconds: 50));

  viewModel.setAmount(10);
  await Future.delayed(Duration(milliseconds: 50));

  expect(viewModel.state.amount, 10.0);
  expect(viewModel.state.result, closeTo(9.2, 0.001));
});
```

### Widget Tests Example

```dart
testWidgets('displays title', (tester) async {
  await tester.pumpWidget(buildApp());
  await tester.pumpAndSettle();

  expect(find.text('SwiftXchange'), findsOneWidget);
});
```

### Integration Tests Example

```dart
testWidgets('full conversion flow', (tester) async {
  await tester.pumpWidget(buildApp());
  await tester.pumpAndSettle();

  await tester.enterText(find.byType(TextField), '100');
  await tester.pumpAndSettle();

  expect(find.textContaining('92'), findsWidgets);
});
```

---

## 9. Dependencies Explained

| Package | Version | What It Does | Where It's Used |
|---|---|---|---|
| `http` | ^1.2.0 | Makes HTTP requests | `api_service.dart` — calls the Frankfurter API |
| `hive` | ^2.2.3 | Fast local key-value database | `storage_service.dart` — stores conversion history + theme preference |
| `hive_flutter` | ^1.1.0 | Flutter integration for Hive | `storage_service.dart` — `Hive.initFlutter()` |
| `provider` | ^6.1.2 | State management | All ViewModels + Screens — distributes and reads state |
| `fl_chart` | ^0.70.2 | Beautiful, interactive charts | `trend_screen.dart` — renders the line chart |
| `intl` | ^0.20.2 | Date/number formatting | `history_screen.dart` — formats timestamps as "09:42 AM" |
| `uuid` | ^4.5.1 | Generates unique IDs | `converter_viewmodel.dart` — creates unique IDs for saved conversions |
| `flutter_test` | (SDK) | Testing framework | `test/` — all unit, widget, and integration tests |
| `integration_test` | (SDK) | Integration testing | `integration_test/` — end-to-end tests |
| `flutter_lints` | ^6.0.0 | Code quality rules | Enforces best practices via `flutter analyze` |

---

## 10. Glossary

| Term | Definition |
|---|---|
| **ChangeNotifier** | A class that calls `notifyListeners()` when its data changes, causing all listening widgets to rebuild |
| **Consumer** | A Provider widget that rebuilds when the nearest ViewModel changes |
| **copyWith** | A method that creates a copy of an object with some fields changed. The original stays unchanged |
| **Dependency Injection** | Providing an object's dependencies from outside rather than creating them internally |
| **Fake** | A hand-written test double that implements a real class's interface with simplified behavior |
| **Hive** | A fast, lightweight key-value database for Flutter |
| **Immutable** | Cannot be changed after creation. State models use `final` fields |
| **JSON** | JavaScript Object Notation — a text format for exchanging data. `{"key": "value"}` |
| **NotifyListeners** | Method on ChangeNotifier that tells all Consumer widgets to rebuild |
| **Repository** | A class that provides a clean API for data access, hiding the underlying data source |
| **ResultCard** | A dedicated widget in the home screen that displays the conversion result prominently |
| **Serialization** | Converting an object to a storable format (JSON string) and back |
| **Single Source of Truth** | One authoritative source of data. Repositories are the SSOT in this app |
| **StatefulWidget** | A Flutter widget that can change over time (has mutable state) |
| **StatelessWidget** | A Flutter widget that never changes once built (no mutable state) |
| **ThemeViewModel** | A ViewModel that manages light/dark theme state and persists the user's preference |
| **UDF** | Unidirectional Data Flow — data flows one way: down to display, up from user actions |
| **UUID** | Universally Unique Identifier — a random string like "a1b2c3d4-e5f6-..." that's guaranteed unique |
| **ViewModel** | A class that holds UI state and business logic, sitting between the View and the data layer |

---

*Generated for SwitXchange v1.0.0+1 — 60 tests, 0 analysis issues, 3-layer architecture, light & dark themes.*
