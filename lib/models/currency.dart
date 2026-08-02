/// A supported currency. Static reference data, not fetched from anywhere —
/// names, flags and symbols do not change, so shipping them avoids a network
/// round-trip just to populate the picker.
///
/// 43 entries are defined below. README.md says 41; this list is correct.
class Currency {
  final String code;
  final String name;
  final String flag;

  // Display symbol ($, EUR, GBP) for the amount field. Distinct from `code`,
  // because several currencies share a symbol while codes are unique.
  final String symbol;

  const Currency({
    required this.code,
    required this.name,
    required this.flag,
    required this.symbol,
  });

  // Flags are written as escaped Unicode regional-indicator pairs rather than
  // pasted emoji, so the source file stays pure ASCII and cannot be mangled
  // by an editor or a diff tool with the wrong encoding.
  //
  // Order here drives the picker's "All Currencies" list only. The "Popular"
  // section is a separate explicit allowlist (_popularCodes in
  // currency_picker_screen.dart), so reordering this list will not change it.
  static const List<Currency> allCurrencies = [
    Currency(
      code: 'USD',
      name: 'US Dollar',
      flag: '\u{1F1FA}\u{1F1F8}',
      symbol: '\u0024',
    ),
    Currency(
      code: 'EUR',
      name: 'Euro',
      flag: '\u{1F1EA}\u{1F1FA}',
      symbol: '\u20AC',
    ),
    Currency(
      code: 'GBP',
      name: 'British Pound',
      flag: '\u{1F1EC}\u{1F1E7}',
      symbol: '\u00A3',
    ),
    Currency(
      code: 'JPY',
      name: 'Japanese Yen',
      flag: '\u{1F1EF}\u{1F1F5}',
      symbol: '\u00A5',
    ),
    Currency(
      code: 'AUD',
      name: 'Australian Dollar',
      flag: '\u{1F1E6}\u{1F1FA}',
      symbol: 'A\u0024',
    ),
    Currency(
      code: 'CAD',
      name: 'Canadian Dollar',
      flag: '\u{1F1E8}\u{1F1E6}',
      symbol: 'C\u0024',
    ),
    Currency(
      code: 'CHF',
      name: 'Swiss Franc',
      flag: '\u{1F1E8}\u{1F1ED}',
      symbol: 'CHF',
    ),
    Currency(
      code: 'CNY',
      name: 'Chinese Yuan',
      flag: '\u{1F1E8}\u{1F1F3}',
      symbol: '\u00A5',
    ),
    Currency(
      code: 'INR',
      name: 'Indian Rupee',
      flag: '\u{1F1EE}\u{1F1F3}',
      symbol: '\u20B9',
    ),
    Currency(
      code: 'MXN',
      name: 'Mexican Peso',
      flag: '\u{1F1F2}\u{1F1FD}',
      symbol: '\u0024',
    ),
    Currency(
      code: 'BRL',
      name: 'Brazilian Real',
      flag: '\u{1F1E7}\u{1F1F7}',
      symbol: 'R\u0024',
    ),
    Currency(
      code: 'KRW',
      name: 'South Korean Won',
      flag: '\u{1F1F0}\u{1F1F7}',
      symbol: '\u20A9',
    ),
    Currency(
      code: 'SGD',
      name: 'Singapore Dollar',
      flag: '\u{1F1F8}\u{1F1EC}',
      symbol: 'S\u0024',
    ),
    Currency(
      code: 'HKD',
      name: 'Hong Kong Dollar',
      flag: '\u{1F1ED}\u{1F1F0}',
      symbol: 'HK\u0024',
    ),
    Currency(
      code: 'NOK',
      name: 'Norwegian Krone',
      flag: '\u{1F1F3}\u{1F1F4}',
      symbol: 'kr',
    ),
    Currency(
      code: 'SEK',
      name: 'Swedish Krona',
      flag: '\u{1F1F8}\u{1F1EA}',
      symbol: 'kr',
    ),
    Currency(
      code: 'DKK',
      name: 'Danish Krone',
      flag: '\u{1F1E9}\u{1F1F0}',
      symbol: 'kr',
    ),
    Currency(
      code: 'PLN',
      name: 'Polish Zloty',
      flag: '\u{1F1F5}\u{1F1F1}',
      symbol: 'z\u0142',
    ),
    Currency(
      code: 'THB',
      name: 'Thai Baht',
      flag: '\u{1F1F9}\u{1F1ED}',
      symbol: '\u0E3F',
    ),
    Currency(
      code: 'ZAR',
      name: 'South African Rand',
      flag: '\u{1F1FF}\u{1F1E6}',
      symbol: 'R',
    ),
    Currency(
      code: 'RUB',
      name: 'Russian Ruble',
      flag: '\u{1F1F7}\u{1F1FA}',
      symbol: '\u20BD',
    ),
    Currency(
      code: 'TRY',
      name: 'Turkish Lira',
      flag: '\u{1F1F9}\u{1F1F7}',
      symbol: '\u20BA',
    ),
    Currency(
      code: 'AED',
      name: 'UAE Dirham',
      flag: '\u{1F1E6}\u{1F1EA}',
      symbol: 'AED',
    ),
    Currency(
      code: 'SAR',
      name: 'Saudi Riyal',
      flag: '\u{1F1F8}\u{1F1E6}',
      symbol: 'SAR',
    ),
    Currency(
      code: 'IDR',
      name: 'Indonesian Rupiah',
      flag: '\u{1F1EE}\u{1F1E9}',
      symbol: 'Rp',
    ),
    Currency(
      code: 'MYR',
      name: 'Malaysian Ringgit',
      flag: '\u{1F1F2}\u{1F1FE}',
      symbol: 'RM',
    ),
    Currency(
      code: 'PHP',
      name: 'Philippine Peso',
      flag: '\u{1F1F5}\u{1F1ED}',
      symbol: '\u20B1',
    ),
    Currency(
      code: 'CZK',
      name: 'Czech Koruna',
      flag: '\u{1F1E8}\u{1F1FF}',
      symbol: 'K\u010D',
    ),
    Currency(
      code: 'ILS',
      name: 'Israeli Shekel',
      flag: '\u{1F1EE}\u{1F1F1}',
      symbol: '\u20AA',
    ),
    Currency(
      code: 'CLP',
      name: 'Chilean Peso',
      flag: '\u{1F1E8}\u{1F1F1}',
      symbol: '\u0024',
    ),
    Currency(
      code: 'NZD',
      name: 'New Zealand Dollar',
      flag: '\u{1F1F3}\u{1F1FF}',
      symbol: 'NZ\u0024',
    ),
    Currency(
      code: 'TWD',
      name: 'Taiwan Dollar',
      flag: '\u{1F1F9}\u{1F1FC}',
      symbol: 'NT\u0024',
    ),
    Currency(
      code: 'ARS',
      name: 'Argentine Peso',
      flag: '\u{1F1E6}\u{1F1F7}',
      symbol: '\u0024',
    ),
    Currency(
      code: 'COP',
      name: 'Colombian Peso',
      flag: '\u{1F1E8}\u{1F1F4}',
      symbol: '\u0024',
    ),
    Currency(
      code: 'EGP',
      name: 'Egyptian Pound',
      flag: '\u{1F1EA}\u{1F1EC}',
      symbol: 'EGP',
    ),
    Currency(
      code: 'VND',
      name: 'Vietnamese Dong',
      flag: '\u{1F1FB}\u{1F1F3}',
      symbol: '\u20AB',
    ),
    Currency(
      code: 'BDT',
      name: 'Bangladeshi Taka',
      flag: '\u{1F1E7}\u{1F1E9}',
      symbol: '\u09F3',
    ),
    Currency(
      code: 'PKR',
      name: 'Pakistani Rupee',
      flag: '\u{1F1F5}\u{1F1F0}',
      symbol: '\u20A8',
    ),
    Currency(
      code: 'NGN',
      name: 'Nigerian Naira',
      flag: '\u{1F1F3}\u{1F1EC}',
      symbol: '\u20A6',
    ),
    Currency(
      code: 'KES',
      name: 'Kenyan Shilling',
      flag: '\u{1F1F0}\u{1F1EA}',
      symbol: 'KSh',
    ),
    Currency(
      code: 'GHS',
      name: 'Ghanaian Cedi',
      flag: '\u{1F1EC}\u{1F1ED}',
      symbol: 'GH\u20B5',
    ),
    Currency(
      code: 'HUF',
      name: 'Hungarian Forint',
      flag: '\u{1F1ED}\u{1F1FA}',
      symbol: 'Ft',
    ),
    Currency(
      code: 'ISK',
      name: 'Icelandic Kr\u00F3na',
      flag: '\u{1F1EE}\u{1F1F8}',
      symbol: 'kr.',
    ),
  ];

  // Returns null rather than throwing for an unknown code. Callers are UI
  // getters (ConverterState.fromCurrencyObj and friends) that render a
  // fallback when the lookup misses, so a null is easier to handle than an
  // exception mid-build.
  static Currency? findByCode(String code) {
    try {
      return allCurrencies.firstWhere((c) => c.code == code);
    } catch (_) {
      return null;
    }
  }

  // Identity is the code alone — name, flag and symbol are presentation
  // detail. This lets two Currency instances describing USD compare equal,
  // which is what DropdownButton and Set membership rely on.
  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Currency && code == other.code;

  // Must be overridden alongside == or hash-based collections break.
  @override
  int get hashCode => code.hashCode;
}
