class Currency {
  final String code;
  final String name;
  final String flag;

  const Currency({
    required this.code,
    required this.name,
    required this.flag,
  });

  static const List<Currency> allCurrencies = [
    Currency(code: 'USD', name: 'US Dollar', flag: '\u{1F1FA}\u{1F1F8}'),
    Currency(code: 'EUR', name: 'Euro', flag: '\u{1F1EA}\u{1F1FA}'),
    Currency(code: 'GBP', name: 'British Pound', flag: '\u{1F1EC}\u{1F1E7}'),
    Currency(code: 'JPY', name: 'Japanese Yen', flag: '\u{1F1EF}\u{1F1F5}'),
    Currency(code: 'AUD', name: 'Australian Dollar', flag: '\u{1F1E6}\u{1F1FA}'),
    Currency(code: 'CAD', name: 'Canadian Dollar', flag: '\u{1F1E8}\u{1F1E6}'),
    Currency(code: 'CHF', name: 'Swiss Franc', flag: '\u{1F1E8}\u{1F1ED}'),
    Currency(code: 'CNY', name: 'Chinese Yuan', flag: '\u{1F1E8}\u{1F1F3}'),
    Currency(code: 'INR', name: 'Indian Rupee', flag: '\u{1F1EE}\u{1F1F3}'),
    Currency(code: 'MXN', name: 'Mexican Peso', flag: '\u{1F1F2}\u{1F1FD}'),
    Currency(code: 'BRL', name: 'Brazilian Real', flag: '\u{1F1E7}\u{1F1F7}'),
    Currency(code: 'KRW', name: 'South Korean Won', flag: '\u{1F1F0}\u{1F1F7}'),
    Currency(code: 'SGD', name: 'Singapore Dollar', flag: '\u{1F1F8}\u{1F1EC}'),
    Currency(code: 'HKD', name: 'Hong Kong Dollar', flag: '\u{1F1ED}\u{1F1F0}'),
    Currency(code: 'NOK', name: 'Norwegian Krone', flag: '\u{1F1F3}\u{1F1F4}'),
    Currency(code: 'SEK', name: 'Swedish Krona', flag: '\u{1F1F8}\u{1F1EA}'),
    Currency(code: 'DKK', name: 'Danish Krone', flag: '\u{1F1E9}\u{1F1F0}'),
    Currency(code: 'PLN', name: 'Polish Zloty', flag: '\u{1F1F5}\u{1F1F1}'),
    Currency(code: 'THB', name: 'Thai Baht', flag: '\u{1F1F9}\u{1F1ED}'),
    Currency(code: 'ZAR', name: 'South African Rand', flag: '\u{1F1FF}\u{1F1E6}'),
    Currency(code: 'RUB', name: 'Russian Ruble', flag: '\u{1F1F7}\u{1F1FA}'),
    Currency(code: 'TRY', name: 'Turkish Lira', flag: '\u{1F1F9}\u{1F1F7}'),
    Currency(code: 'AED', name: 'UAE Dirham', flag: '\u{1F1E6}\u{1F1EA}'),
    Currency(code: 'SAR', name: 'Saudi Riyal', flag: '\u{1F1F8}\u{1F1E6}'),
    Currency(code: 'IDR', name: 'Indonesian Rupiah', flag: '\u{1F1EE}\u{1F1E9}'),
    Currency(code: 'MYR', name: 'Malaysian Ringgit', flag: '\u{1F1F2}\u{1F1FE}'),
    Currency(code: 'PHP', name: 'Philippine Peso', flag: '\u{1F1F5}\u{1F1ED}'),
    Currency(code: 'CZK', name: 'Czech Koruna', flag: '\u{1F1E8}\u{1F1FF}'),
    Currency(code: 'ILS', name: 'Israeli Shekel', flag: '\u{1F1EE}\u{1F1F1}'),
    Currency(code: 'CLP', name: 'Chilean Peso', flag: '\u{1F1E8}\u{1F1F1}'),
    Currency(code: 'NZD', name: 'New Zealand Dollar', flag: '\u{1F1F3}\u{1F1FF}'),
    Currency(code: 'TWD', name: 'Taiwan Dollar', flag: '\u{1F1F9}\u{1F1FC}'),
    Currency(code: 'ARS', name: 'Argentine Peso', flag: '\u{1F1E6}\u{1F1F7}'),
    Currency(code: 'COP', name: 'Colombian Peso', flag: '\u{1F1E8}\u{1F1F4}'),
    Currency(code: 'EGP', name: 'Egyptian Pound', flag: '\u{1F1EA}\u{1F1EC}'),
    Currency(code: 'VND', name: 'Vietnamese Dong', flag: '\u{1F1FB}\u{1F1F3}'),
    Currency(code: 'BDT', name: 'Bangladeshi Taka', flag: '\u{1F1E7}\u{1F1E9}'),
    Currency(code: 'PKR', name: 'Pakistani Rupee', flag: '\u{1F1F5}\u{1F1F0}'),
    Currency(code: 'NGN', name: 'Nigerian Naira', flag: '\u{1F1F3}\u{1F1EC}'),
    Currency(code: 'KES', name: 'Kenyan Shilling', flag: '\u{1F1F0}\u{1F1EA}'),
  ];

  static Currency? findByCode(String code) {
    try {
      return allCurrencies.firstWhere((c) => c.code == code);
    } catch (_) {
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Currency && code == other.code;

  @override
  int get hashCode => code.hashCode;
}
