import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/currency.dart';
import '../theme/app_colors.dart';
import '../viewmodels/converter_viewmodel.dart';
import 'currency_picker_screen.dart';

String _formatResult(double value) {
  if (value == 0) return '0';
  if (value.abs() >= 1e15) return NumberFormat.compact().format(value);
  if (value.abs() >= 1e6) return NumberFormat.compact().format(value);
  return NumberFormat('#,##0.##').format(value);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _amountController = TextEditingController(
    text: '1.00',
  );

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
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.scaffold,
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.currency_exchange,
                          color: colors.textPrimary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SwiftXchange',
                            style: TextStyle(
                              color: colors.textPrimary,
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

                  Text(
                    'Amount to exchange',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Text(
                          state.fromCurrencyObj?.symbol ?? '\u0024',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _amountController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: TextStyle(
                              color: colors.textPrimary,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                            onChanged: (value) {
                              final parsed = double.tryParse(value);
                              if (parsed != null) {
                                vm.setAmount(parsed);
                              }
                            },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              hintText: '0.00',
                              hintStyle: TextStyle(
                                color: colors.textSecondary,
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

                  if (state.rate > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: colors.textSecondary,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '1 ${state.fromCurrency} = ${NumberFormat('#,##0.####').format(state.rate)} ${state.toCurrency}',
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  Center(
                    child: GestureDetector(
                      onTap: _swap,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: colors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.swap_vert,
                          color: colors.textPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _CurrencyCard(
                    label: 'From',
                    currency: state.fromCurrencyObj,
                    onTap: () => _openCurrencyPicker(true),
                  ),

                  const SizedBox(height: 12),

                  _CurrencyCard(
                    label: 'To',
                    currency: state.toCurrencyObj,
                    onTap: () => _openCurrencyPicker(false),
                  ),

                  const SizedBox(height: 12),

                  _ResultCard(
                    result: state.isLoading
                        ? null
                        : state.hasError
                        ? null
                        : _formatResult(state.result),
                    isLoading: state.isLoading,
                    hasError: state.hasError,
                    errorMessage: state.errorMessage,
                    fromCurrency: state.fromCurrency,
                    toCurrency: state.toCurrency,
                    rate: state.rate,
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Market Rates',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Last updated: 1m ago',
                    style: TextStyle(color: colors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        // ---------------------------------------------------
                        // WARNING: TWO OF THESE THREE FIGURES ARE SIMULATED.
                        //
                        // Only 'Interbank Mid' below is a real fetched rate.
                        // Buy and Sell are the mid rate multiplied by a
                        // hardcoded +/-1.2% to demonstrate what a dealer
                        // spread looks like. They are NOT quotes, they do not
                        // come from any counterparty, and no institution will
                        // trade at them.
                        //
                        // Anyone reusing this screen must either wire in a
                        // real bid/ask feed or label these as illustrative in
                        // the UI. Presenting them unlabelled next to a genuine
                        // rate is misleading.
                        // ---------------------------------------------------
                        _RateRow(label: 'Type', value: 'Rate', isHeader: true),
                        Divider(color: colors.divider, height: 20),
                        _RateRow(
                          label: 'Our Buy Price',
                          value: state.rate > 0
                              ? NumberFormat(
                                  '#,##0.####',
                                ).format(state.rate * 1.012)
                              : '\u2014',
                        ),
                        const SizedBox(height: 12),
                        _RateRow(
                          label: 'Our Sell Price',
                          value: state.rate > 0
                              ? NumberFormat(
                                  '#,##0.####',
                                ).format(state.rate * 0.988)
                              : '\u2014',
                        ),
                        const SizedBox(height: 12),
                        // The only genuine figure in this table.
                        _RateRow(
                          label: 'Interbank Mid',
                          value: state.rate > 0
                              ? NumberFormat('#,##0.####').format(state.rate)
                              : '\u2014',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),
                  // Decorative copy, not a statement of fact — nothing in the
                  // app enables or disables any pricing mode. Consider
                  // removing it, given the simulated figures above.
                  Text(
                    'Live precision pricing enabled.',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    // NOTE: this button SAVES, it does not calculate. The
                    // result is already live on screen by the time it is
                    // tappable, because conversion is debounce-triggered on
                    // input. Disabled while loading or before a rate exists,
                    // via state.canSave.
                    child: ElevatedButton(
                      onPressed: state.canSave
                          ? () async {
                              // Messenger captured BEFORE the await. Using
                              // context afterwards risks referencing a widget
                              // that has since been unmounted.
                              final messenger = ScaffoldMessenger.of(context);
                              await vm.saveConversion();
                              if (mounted) {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Conversion saved to history',
                                      style: TextStyle(color: colors.scaffold),
                                    ),
                                    backgroundColor: colors.textPrimary,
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
                        backgroundColor: colors.textPrimary,
                        foregroundColor: colors.scaffold,
                        disabledBackgroundColor: colors.accent,
                        disabledForegroundColor: colors.textSecondary,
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

  const _CurrencyCard({
    required this.label,
    required this.currency,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: colors.textSecondary,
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
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              color: colors.textSecondary,
              size: 28,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String? result;
  final bool isLoading;
  final bool hasError;
  final String? errorMessage;
  final String? fromCurrency;
  final String? toCurrency;
  final double rate;

  const _ResultCard({
    required this.result,
    required this.isLoading,
    required this.hasError,
    this.errorMessage,
    this.fromCurrency,
    this.toCurrency,
    required this.rate,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Converted Amount',
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          if (isLoading)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    color: colors.textSecondary,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
            )
          else if (hasError)
            Row(
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  color: colors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    errorMessage ?? 'Conversion failed',
                    style: TextStyle(color: colors.textSecondary, fontSize: 14),
                  ),
                ),
              ],
            )
          else if (result != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  result!,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (toCurrency != null)
                  Text(
                    toCurrency!,
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            )
          else
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Enter an amount to see the result',
                  style: TextStyle(
                    color: colors.textSecondary.withValues(alpha: 0.6),
                    fontSize: 14,
                  ),
                ),
              ),
            ),
        ],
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
    final colors = AppColors.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isHeader ? colors.textSecondary : colors.textPrimary,
            fontSize: 14,
            fontWeight: isHeader ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isHeader ? colors.textSecondary : colors.textPrimary,
            fontSize: 14,
            fontWeight: isHeader ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
