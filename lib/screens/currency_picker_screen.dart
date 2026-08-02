import 'package:flutter/material.dart';
import '../models/currency.dart';
import '../theme/app_colors.dart';

class CurrencyPickerScreen extends StatefulWidget {
  const CurrencyPickerScreen({super.key});

  @override
  State<CurrencyPickerScreen> createState() => _CurrencyPickerScreenState();
}

class _CurrencyPickerScreenState extends State<CurrencyPickerScreen> {
  String _searchQuery = '';

  // Explicit allowlist rather than "the first four in Currency.allCurrencies",
  // so reordering that list cannot silently change what appears here.
  static const _popularCodes = ['USD', 'EUR', 'GBP', 'JPY'];

  // Matches on code OR name, so both "GBP" and "Pound" find the same entry.
  // Filtering 43 static items on each keystroke is cheap enough to do inline;
  // this would need debouncing only if the list came from the network.
  List<Currency> get _filteredCurrencies {
    if (_searchQuery.isEmpty) return Currency.allCurrencies;
    return Currency.allCurrencies
        .where(
          (c) =>
              c.code.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              c.name.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
  }

  List<Currency> get _popularCurrencies {
    return Currency.allCurrencies
        .where((c) => _popularCodes.contains(c.code))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: colors.currencyPickerBg,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.currencyPickerHandle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Text(
                      'SwiftXchange',
                      style: TextStyle(
                        color: colors.currencyPickerText,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Text(
                      'Select Currency',
                      style: TextStyle(
                        color: colors.currencyPickerText,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.currencyPickerMuted,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: colors.currencyPickerSearchBar,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    autofocus: true,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    style: TextStyle(
                      color: colors.currencyPickerText,
                      fontSize: 15,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search currencies...',
                      hintStyle: TextStyle(
                        color: colors.currencyPickerMuted,
                        fontSize: 15,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: colors.currencyPickerMuted,
                        size: 22,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Popular section is hidden once searching starts —
                    // otherwise USD could appear twice, once here and once in
                    // the results below.
                    if (_searchQuery.isEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        child: Text(
                          'Popular',
                          style: TextStyle(
                            color: colors.currencyPickerText.withValues(
                              alpha: 0.5,
                            ),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ..._popularCurrencies.map(
                        (currency) => _CurrencyTile(
                          currency: currency,
                          onTap: () => Navigator.pop(context, currency.code),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Text(
                        _searchQuery.isEmpty ? 'All Currencies' : 'Results',
                        style: TextStyle(
                          color: colors.currencyPickerText.withValues(
                            alpha: 0.5,
                          ),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    ..._filteredCurrencies.map(
                      (currency) => _CurrencyTile(
                        currency: currency,
                        onTap: () => Navigator.pop(context, currency.code),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CurrencyTile extends StatelessWidget {
  final Currency currency;
  final VoidCallback onTap;

  const _CurrencyTile({required this.currency, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: colors.currencyPickerTile,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Text(currency.flag, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currency.code,
                        style: TextStyle(
                          color: colors.currencyPickerText,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currency.name,
                        style: TextStyle(
                          color: colors.currencyPickerMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.currencyPickerMuted,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
