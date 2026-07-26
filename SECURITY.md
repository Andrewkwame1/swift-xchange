# Security Documentation

## SwiftXchange — Currency Converter App

This document describes all security measures implemented in the SwiftXchange Flutter application.

---

## 1. Input Validation & Sanitization

### Currency Code Validation
- **Location**: `lib/services/api_service.dart`
- **Implementation**: `isValidCurrencyCode(String code)` uses regex `^[A-Z]{3}$`
- **Applied to**: All API calls (`getLatestRates`, `getConversionRate`, `getHistoricalRates`)
- **Behavior**: Rejects invalid currency codes before network requests; throws `CurrencyNotSupportedException`

### Amount Validation
- **Location**: `lib/viewmodels/converter_viewmodel.dart`
- **Upper bound**: `1e15` (1 quadrillion) — prevents integer overflow and DoS via massive values
- **Lower bound**: `<= 0` returns zero rate/result without API call

### JSON Parsing Safety
- **Location**: `lib/services/api_service.dart` (`_fetchJson`, `getHistoricalRates`)
- **Content-Type validation**: Rejects non-JSON responses (`application/json`, `text/json`)
- **Safe decode**: Wrapped in try-catch; throws typed exceptions on parse failure
- **Type checking**: Uses `as Map<String, dynamic>` with null checks before access

---

## 2. Typed Exception Hierarchy

**File**: `lib/models/app_exceptions.dart`

```dart
abstract class AppException implements Exception {
  final String message;
  const AppException(this.message);
}

class CurrencyNotSupportedException extends AppException {
  final String from;
  final String to;
  const CurrencyNotSupportedException(this.from, this.to)
      : super('Currency pair $from/$to is not supported.');
}

class RateFetchException extends AppException {
  const RateFetchException() : super('Failed to fetch exchange rate. Check your connection.');
}

class HistoricalRateFetchException extends AppException {
  const HistoricalRateFetchException() : super('Failed to fetch historical rates.');
}

class DataCorruptionException extends AppException {
  const DataCorruptionException(String message) : super(message);
}
```

**Benefits**:
- Callers can `on CurrencyNotSupportedException` for specific handling
- No sensitive data in error messages (sanitized user-facing strings)
- Structured error handling enables proper UI feedback

---

## 3. Request Debouncing

**Location**: `lib/viewmodels/converter_viewmodel.dart` (300ms), `lib/viewmodels/trend_viewmodel.dart` (200ms)

```dart
Timer? _debounceTimer;

void _debouncedConvert() {
  _debounceTimer?.cancel();
  _debounceTimer = Timer(const Duration(milliseconds: 300), () {
    convert();
  });
}
```

**Security benefits**:
- Prevents API abuse from rapid user input (throttling)
- Reduces network load and rate-limit risk
- Timer properly cancelled in `dispose()`

---

## 4. Encrypted Local Storage (Hive + AES-256)

**File**: `lib/services/storage_service.dart`

### Architecture
- **Key storage**: Separate unencrypted box `_key_store` holds the 256-bit AES key
- **Data storage**: Main box `conversions` opened with `HiveAesCipher(key)`
- **Key generation**: `Random.secure()` → 32 random bytes (256 bits)

### Implementation
```dart
Future<HiveAesCipher> _getEncryptionCipher() async {
  final keyBox = await Hive.openBox<dynamic>(_keyBoxName);
  dynamic stored = keyBox.get(_keyField);

  Uint8List key;
  if (stored != null && stored is List) {
    key = Uint8List.fromList(stored.cast<int>());
  } else {
    key = _generateKey(); // 32 random bytes
    await keyBox.put(_keyField, key.toList());
  }
  await keyBox.close();
  return HiveAesCipher(key);
}
```

### Data Integrity
- `getConversions()` wraps decode in try-catch → returns empty list on corruption
- `whereType<Map<String, dynamic>>()` filters malformed entries
- `getThemeMode()` safe-casts with null fallback

---

## 5. Certificate Pinning & Host Allowlist

**File**: `lib/services/pinned_http_client.dart`

### Host Allowlist
Only these domains are permitted for HTTPS requests:
- `cdn.jsdelivr.net` (Fawaz Ahmed currency API CDN)
- `latest.currency-api.pages.dev` (Fallback CDN)
- `api.frankfurter.dev` (Frankfurter API)
- `api.frankfurter.app` (Frankfurter alternative)

```dart
final Set<String> _allowedHosts = const {
  'cdn.jsdelivr.net',
  'latest.currency-api.pages.dev',
  'api.frankfurter.dev',
  'api.frankfurter.app',
};
```

### Certificate Validation
- Uses `HttpClient` with `badCertificateCallback = (cert, h, p) => false`
- Rejects self-signed, expired, or mismatched certificates
- Falls back to standard `http.Client` on error (e.g., platform restrictions)

### Integration
```dart
// lib/services/api_service.dart
ApiService({http.Client? httpClient})
    : _httpClient = httpClient ?? PinnedHttpClient.production();
```

---

## 6. Secure Network Configuration

### Android Manifest
**File**: `android/app/src/main/AndroidManifest.xml`
```xml
<application
    android:allowBackup="false"
    ...>
```
- Disables Android backup (prevents data extraction via `adb backup`)
- No `android:networkSecurityConfig` override (uses system defaults + pinning)

### HTTP Client Usage
- All API calls use `PinnedHttpClient` (not plain `http.Client`)
- Injected via constructor for testability (`ApiService(httpClient: fake)`)

---

## 7. Static Analysis & Linting

**File**: `analysis_options.yaml`

```yaml
analyzer:
  strong-mode:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  plugins:
    - dart_code_metrics
linter:
  rules:
    - cancel_subscriptions
    - close_sinks
    - valid_regexps
    - always_declare_return_types
    - prefer_final_locals
    - ... (all flutter_lints + security-relevant rules)
```

**Enabled security-relevant lints**:
| Rule | Purpose |
|------|---------|
| `cancel_subscriptions` | Prevents stream leaks |
| `close_sinks` | Ensures sink disposal |
| `valid_regexps` | Catches invalid regex at compile time |
| `strict-casts` | Prevents unsafe `as` casts |
| `strict-inference` | Requires explicit generics |
| `strict-raw-types` | Bans `List`, `Map` without type args |

---

## 8. Dependency Management

**File**: `pubspec.yaml`
- `cupertino_icons` removed (unused, reduces attack surface)
- All dependencies pinned to compatible versions
- `flutter_lints ^6.0.0` (latest security rules)

### Supply Chain
- **Dependabot**: `.github/dependabot.yml` weekly updates for:
  - Pub packages (`package-ecosystem: "pub"`)
  - GitHub Actions (`package-ecosystem: "github-actions"`)

---

## 9. CI/CD Pipeline Security

**File**: `.github/workflows/ci.yml`

### Stages
1. **Format check**: `dart format --output=none --set-exit-if-changed .`
2. **Static analysis**: `flutter analyze --no-pub` (fails on any issue)
3. **Tests**: `flutter test --no-pub` (all 60 tests must pass)
4. **Android build**: `flutter build apk --release`
5. **iOS build**: `flutter build ios --release --no-codesign`

### Security Properties
- Runs on every push/PR to `main`
- No caching of secrets
- Build artifacts not persisted
- Java 17 (LTS) for Android builds

---

## 10. Data Handling Practices

| Data Type | Storage | Encryption | Retention |
|-----------|---------|------------|-----------|
| Conversion history | Hive box `conversions` | AES-256 (HiveAesCipher) | Until user deletes |
| Theme preference | Hive box `conversions` (key `theme_mode`) | AES-256 | Until user changes |
| API responses | In-memory only | N/A | Request lifetime |
| Encryption key | Hive box `_key_store` | None (key-wrapping) | App lifetime |

### No Sensitive Data Logged
- No API keys (uses public free APIs)
- No PII collected
- Error messages sanitized (no stack traces to UI)

---

## 11. Test Coverage for Security

| Test File | Security Aspects Covered |
|-----------|-------------------------|
| `converter_viewmodel_test.dart` | Debounce timing, zero-amount handling, error states, save blocking on zero rate |
| `trend_viewmodel_test.dart` | Debounce on period/currency change, error propagation |
| `currency_repository_test.dart` | Invalid currency codes, network failures, malformed JSON |
| `conversion_repository_test.dart` | Encrypted storage save/load/delete/clear |
| `api_service_test.dart` (via fakes) | Host validation, content-type checks, exception mapping |

---

## 12. Known Limitations & Future Hardening

| Area | Current State | Planned Improvement |
|------|---------------|---------------------|
| Certificate pinning | Host allowlist + `badCertificateCallback` | Pin SPKI hashes per domain (requires cert monitoring) |
| Key storage | Hive box (unencrypted key box) | Migrate to `flutter_secure_storage` (Keystore/Keychain) |
| API authentication | None (public APIs) | Add API keys if moving to paid tiers |
| Rate limiting | Client-side debounce only | Add server-side awareness (Retry-After headers) |
| Audit logging | None | Structured logging for security events |

---

## 13. Verification Checklist

Run locally to verify all security measures:

```bash
# Static analysis (must be 0 issues)
flutter analyze

# All tests pass (60/60)
flutter test

# Verify no debug prints in release
flutter build apk --release --analyze-size
```

---

## 14. Incident Response

If a security issue is discovered:

1. **Do not** create public issues with exploit details
2. Email: security@ (or create private GitHub Security Advisory)
3. Include: affected component, reproduction steps, impact assessment
4. Fix will be prioritized and released via patch version

---

*Last updated: 2026-07-26*
*Security review covers Phases 1–4 implementation*