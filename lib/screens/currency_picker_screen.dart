import 'package:flutter/material.dart';
import '../models/currency.dart';

class CurrencyPickerScreen extends StatefulWidget {
  const CurrencyPickerScreen({super.key});

  @override
  State<CurrencyPickerScreen> createState() => _CurrencyPickerScreenState();
}

class _CurrencyPickerScreenState extends State<CurrencyPickerScreen> {
  String _searchQuery = '';

  static const _popularCodes = ['USD', 'EUR', 'GBP', 'JPY'];

  List<Currency> get _filteredCurrencies {
    if (_searchQuery.isEmpty) return Currency.allCurrencies;
    return Currency.allCurrencies
        .where((c) =>
            c.code.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            c.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  List<Currency> get _popularCurrencies {
    return Currency.allCurrencies
        .where((c) => _popularCodes.contains(c.code))
        .toList();
  }

  List<Currency> get _allCurrencies {
    if (_searchQuery.isNotEmpty) return _filteredCurrencies;
    return Currency.allCurrencies;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFDCEBDD),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF66786C),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E3D34),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.menu_rounded,
                        color: Color(0xFF1C2B21),
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'SwiftXchange',
                      style: TextStyle(
                        color: Color(0xFF1C2B21),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC7DFC9),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.settings_rounded,
                        color: Color(0xFF1C2B21),
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),

              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    const Text(
                      'Select Currency',
                      style: TextStyle(
                        color: Color(0xFF1C2B21),
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF66786C),
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFC7DFC9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    autofocus: true,
                    onChanged: (value) => setState(() => _searchQuery = value),
                    style: const TextStyle(
                        color: Color(0xFF1C2B21), fontSize: 15),
                    decoration: InputDecoration(
                      hintText: 'Search currencies...',
                      hintStyle: const TextStyle(
                        color: Color(0xFF66786C),
                        fontSize: 15,
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF66786C),
                        size: 22,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 15),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Currency List
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    // Popular Section (only show when not searching)
                    if (_searchQuery.isEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        child: Text(
                          'Popular',
                          style: TextStyle(
                            color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      ..._popularCurrencies.map((currency) => _CurrencyTile(
                            currency: currency,
                            onTap: () =>
                                Navigator.pop(context, currency.code),
                          )),
                      const SizedBox(height: 16),
                    ],

                    // All Currencies Section
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                      child: Text(
                        _searchQuery.isEmpty ? 'All Currencies' : 'Results',
                        style: TextStyle(
                          color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    ...(_searchQuery.isEmpty
                            ? _allCurrencies
                            : _filteredCurrencies)
                        .map((currency) => _CurrencyTile(
                              currency: currency,
                              onTap: () =>
                                  Navigator.pop(context, currency.code),
                            )),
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

  const _CurrencyTile({
    required this.currency,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
              color: const Color(0xFFC7DFC9),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Text(
                  currency.flag,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currency.code,
                        style: const TextStyle(
                          color: Color(0xFF1C2B21),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currency.name,
                        style: const TextStyle(
                          color: Color(0xFF66786C),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Color(0xFF66786C),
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