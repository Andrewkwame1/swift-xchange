import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/currency.dart';
import '../viewmodels/converter_viewmodel.dart';
import 'currency_picker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _amountController =
      TextEditingController(text: '1.00');

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _openCurrencyPicker(bool isFrom) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CurrencyPickerScreen(),
    );
    if (result != null && mounted) {
      final vm = context.read<ConverterViewModel>();
      if (isFrom) {
        vm.setFromCurrency(result);
      } else {
        vm.setToCurrency(result);
      }
    }
  }

  void _swap() {
    context.read<ConverterViewModel>().swapCurrencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E2B36),
      body: SafeArea(
        child: Consumer<ConverterViewModel>(
          builder: (context, vm, _) {
            final state = vm.state;
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // App Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A3B47),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.currency_exchange,
                          color: Color(0xFFEAF3EC),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SwiftXchange',
                            style: TextStyle(
                              color: Color(0xFFEAF3EC),
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),

                  // Amount to Exchange Label
                  const Text(
                    'Amount to exchange',
                    style: TextStyle(
                      color: Color(0xFF8CA3AE),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Amount Input
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A3B47),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Text(
                          state.fromCurrencyObj?.symbol ?? '\u0024',
                          style: const TextStyle(
                            color: Color(0xFFEAF3EC),
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _amountController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                                    decimal: true),
                            style: const TextStyle(
                              color: Color(0xFFEAF3EC),
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                            onChanged: (value) {
                              final parsed = double.tryParse(value);
                              if (parsed != null) {
                                vm.setAmount(parsed);
                              }
                            },
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: '0.00',
                              hintStyle: TextStyle(
                                color: Color(0xFF8CA3AE),
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Rate Info Pill
                  if (state.rate > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A3B47),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Color(0xFF8CA3AE),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '1 ${state.fromCurrency} = ${state.rate.toStringAsFixed(2)} ${state.toCurrency}',
                            style: const TextStyle(
                              color: Color(0xFF8CA3AE),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Swap Button
                  Center(
                    child: GestureDetector(
                      onTap: _swap,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: Color(0xFF2A3B47),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.swap_vert,
                          color: Color(0xFFEAF3EC),
                          size: 24,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // From Currency Card
                  _CurrencyCard(
                    label: 'From',
                    currency: state.fromCurrencyObj,
                    onTap: () => _openCurrencyPicker(true),
                  ),

                  const SizedBox(height: 12),

                  // To Currency Card
                  _CurrencyCard(
                    label: 'To',
                    currency: state.toCurrencyObj,
                    onTap: () => _openCurrencyPicker(false),
                    result: state.isLoading
                        ? null
                        : state.hasError
                            ? null
                            : state.result.toStringAsFixed(2),
                  ),

                  const SizedBox(height: 24),

                  // Market Rates Section
                  const Text(
                    'Market Rates',
                    style: TextStyle(
                      color: Color(0xFFEAF3EC),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Last updated: 1m ago',
                    style: TextStyle(
                      color: Color(0xFF8CA3AE),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Market Rates Table
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A3B47),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _RateRow(
                          label: 'Type',
                          value: 'Rate',
                          isHeader: true,
                        ),
                        const Divider(color: Color(0xFF3D5060), height: 20),
                        _RateRow(
                          label: 'Our Buy Price',
                          value: state.rate > 0
                              ? (state.rate * 1.012).toStringAsFixed(4)
                              : '—',
                        ),
                        const SizedBox(height: 12),
                        _RateRow(
                          label: 'Our Sell Price',
                          value: state.rate > 0
                              ? (state.rate * 0.988).toStringAsFixed(4)
                              : '—',
                        ),
                        const SizedBox(height: 12),
                        _RateRow(
                          label: 'Interbank Mid',
                          value: state.rate > 0
                              ? state.rate.toStringAsFixed(4)
                              : '—',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  const Text(
                    'Live precision pricing enabled.',
                    style: TextStyle(
                      color: Color(0xFF8CA3AE),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Convert Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: state.canSave
                          ? () async {
                              final messenger =
                                  ScaffoldMessenger.of(context);
                              await vm.saveConversion();
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Conversion saved to history',
                                      style: TextStyle(color: Color(0xFF1E2B36)),
                                    ),
                                    backgroundColor:
                                        const Color(0xFFEAF3EC),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                );
                              }
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEAF3EC),
                        foregroundColor: const Color(0xFF1E2B36),
                        disabledBackgroundColor: const Color(0xFF3D5060),
                        disabledForegroundColor: const Color(0xFF8CA3AE),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Convert',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CurrencyCard extends StatelessWidget {
  final String label;
  final Currency? currency;
  final VoidCallback onTap;
  final String? result;

  const _CurrencyCard({
    required this.label,
    required this.currency,
    required this.onTap,
    this.result,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF2A3B47),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF8CA3AE),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      currency?.flag ?? '',
                      style: const TextStyle(fontSize: 24),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${currency?.code ?? ''} - ${currency?.name ?? ''}',
                      style: const TextStyle(
                        color: Color(0xFFEAF3EC),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            if (result != null)
              Text(
                result!,
                style: const TextStyle(
                  color: Color(0xFFEAF3EC),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              )
            else
              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFF8CA3AE),
                size: 28,
              ),
          ],
        ),
      ),
    );
  }
}

class _RateRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isHeader;

  const _RateRow({
    required this.label,
    required this.value,
    this.isHeader = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isHeader
                ? const Color(0xFF8CA3AE)
                : const Color(0xFFEAF3EC),
            fontSize: 14,
            fontWeight: isHeader ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isHeader
                ? const Color(0xFF8CA3AE)
                : const Color(0xFFEAF3EC),
            fontSize: 14,
            fontWeight: isHeader ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}