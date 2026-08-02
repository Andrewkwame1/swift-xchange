import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../widgets/settings_dialog.dart';
import '../viewmodels/trend_viewmodel.dart';
import '../models/trend_state.dart';

/// Trends screen.
///
/// LIMITATION: the currency pair is fixed at the TrendState defaults
/// (USD/EUR) — the period chips are adjustable but the pair is not exposed
/// anywhere in this UI, even though TrendViewModel already supports changing
/// it via setFromCurrency / setToCurrency.
class TrendScreen extends StatelessWidget {
  const TrendScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.scaffold,
      body: SafeArea(
        // Consumer sits here, below Scaffold, so a data change repaints only
        // the content and not the whole page structure.
        child: Consumer<TrendViewModel>(
          builder: (context, vm, _) {
            final state = vm.state;
            return _TrendContent(state: state, vm: vm);
          },
        ),
      ),
    );
  }
}

class _TrendContent extends StatelessWidget {
  final TrendState state;
  final TrendViewModel vm;

  const _TrendContent({required this.state, required this.vm});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final sortedDates = state.sortedDates;
    final values = state.sortedValues;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          Row(
            children: [
              GestureDetector(
                onTap: () => _showMenu(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.menu_rounded,
                    color: colors.textPrimary,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'SwiftXchange',
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => SettingsDialog.show(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.settings_rounded,
                    color: colors.textPrimary,
                    size: 26,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          Row(
            children: [
              Text(
                '${state.fromCurrency} / ${state.toCurrency}',
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (state.hasData && values.isNotEmpty) ...[
            Row(
              children: [
                Text(
                  state.currentValue.toStringAsFixed(4),
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.accent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        values.last >= values.first
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        color: colors.textPrimary,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${((values.last - values.first) / values.first * 100).abs().toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 24),

          Row(
            children: [
              _PeriodChip(
                label: '7D',
                isSelected: state.selectedDays == 7,
                onTap: () => vm.setSelectedDays(7),
              ),
              const SizedBox(width: 8),
              _PeriodChip(
                label: '30D',
                isSelected: state.selectedDays == 30,
                onTap: () => vm.setSelectedDays(30),
              ),
              const SizedBox(width: 8),
              _PeriodChip(
                label: '90D',
                isSelected: state.selectedDays == 90,
                onTap: () => vm.setSelectedDays(90),
              ),
              const SizedBox(width: 8),
              _PeriodChip(
                label: '1Y',
                isSelected: state.selectedDays == 365,
                onTap: () => vm.setSelectedDays(365),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Container(
            width: double.infinity,
            height: 280,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: state.isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: colors.textPrimary,
                      strokeWidth: 2.5,
                    ),
                  )
                : state.hasError
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: colors.textPrimary,
                          size: 40,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.errorMessage ?? 'Error',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: vm.fetchHistoricalRates,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : !state.hasData
                ? Center(
                    child: Text(
                      'No data available',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  )
                : _buildChart(
                    sortedDates,
                    values,
                    state.minY,
                    state.maxY,
                    context,
                  ),
          ),

          const SizedBox(height: 20),

          if (state.hasData && sortedDates.isNotEmpty && values.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMM d').format(DateTime.parse(sortedDates.last)),
                  style: TextStyle(
                    color: colors.textPrimary.withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                ),
                Text(
                  values.last.toStringAsFixed(4),
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Low (24h)',
                        style: TextStyle(
                          color: colors.textPrimary.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.lowValue.toStringAsFixed(4),
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'High (24h)',
                        style: TextStyle(
                          color: colors.textPrimary.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.highValue.toStringAsFixed(4),
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Text(
                    'Market Sentiment',
                    style: TextStyle(
                      color: colors.textPrimary.withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: colors.accent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    // NAIVE INDICATOR: compares only the last value to the
                    // first. That is the entire calculation.
                    //
                    // It ignores everything in between — volatility, the size
                    // of the move, and any reversal within the window. A pair
                    // that crashed and then recovered by a fraction still
                    // reads 'Bullish'. A flat rate reads 'Bullish' too,
                    // because the comparison is >=.
                    //
                    // Adequate as a visual cue; not analysis. A moving average
                    // with a volatility band would be the honest version.
                    child: Text(
                      values.last >= values.first ? 'Bullish' : 'Bearish',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 56,
              // -------------------------------------------------------------
              // PLACEHOLDER: this feature does not exist.
              //
              // The button is fully styled and responds to taps, but its only
              // effect is the snackbar below. There is no threshold storage,
              // no background monitoring and no notification permission
              // anywhere in the project. The user will never be alerted.
              //
              // Implementing it needs: a persisted threshold per pair, a
              // background worker (workmanager or equivalent), and
              // flutter_local_notifications. Until then the button arguably
              // promises more than the app delivers.
              // -------------------------------------------------------------
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Rate alerts coming soon!',
                        style: TextStyle(color: colors.textPrimary),
                      ),
                      backgroundColor: colors.accent,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                },
                icon: Icon(
                  Icons.notifications_active_outlined,
                  color: colors.scaffold,
                ),
                label: Text(
                  'Set Rate Alert',
                  style: TextStyle(
                    color: colors.scaffold,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.textPrimary,
                  foregroundColor: colors.scaffold,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildChart(
    List<String> sortedDates,
    List<double> values,
    double minY,
    double maxY,
    BuildContext context,
  ) {
    final colors = AppColors.of(context);
    final spots = <FlSpot>[];
    for (var i = 0; i < values.length; i++) {
      spots.add(FlSpot(i.toDouble(), values[i]));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxY - minY) / 4,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: colors.border, strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: (sortedDates.length / 4).ceilToDouble(),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= sortedDates.length) {
                  return const SizedBox.shrink();
                }
                final date = DateTime.tryParse(sortedDates[idx]);
                if (date == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    DateFormat('MMM d').format(date),
                    style: TextStyle(
                      color: colors.textPrimary.withValues(alpha: 0.5),
                      fontSize: 11,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (sortedDates.length - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: colors.textPrimary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.border.withValues(alpha: 0.3),
                  colors.border.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => colors.border,
            tooltipRoundedRadius: 12,
            getTooltipItems: (spots) {
              return spots.map((spot) {
                final idx = spot.x.toInt();
                final dateStr = idx < sortedDates.length
                    ? DateFormat(
                        'MMM d',
                      ).format(DateTime.parse(sortedDates[idx]))
                    : '';
                return LineTooltipItem(
                  '${spot.y.toStringAsFixed(4)}\n',
                  TextStyle(
                    color: colors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: dateStr,
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  void _showMenu(BuildContext context) {
    final colors = AppColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.textSecondary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'SwiftXchange',
              style: TextStyle(
                color: colors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Currency Converter v1.0.0',
              style: TextStyle(
                color: colors.textPrimary.withValues(alpha: 0.5),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            _MenuTile(
              icon: Icons.currency_exchange_rounded,
              label: 'Converter',
              onTap: () => Navigator.pop(ctx),
            ),
            _MenuTile(
              icon: Icons.history_rounded,
              label: 'History',
              onTap: () => Navigator.pop(ctx),
            ),
            _MenuTile(
              icon: Icons.show_chart_rounded,
              label: 'Trends',
              onTap: () => Navigator.pop(ctx),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return ListTile(
      leading: Icon(icon, color: colors.textPrimary),
      title: Text(
        label,
        style: TextStyle(
          color: colors.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? colors.accent : colors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? colors.textPrimary
                : colors.textPrimary.withValues(alpha: 0.5),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
