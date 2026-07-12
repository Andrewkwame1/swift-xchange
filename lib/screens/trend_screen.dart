import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../viewmodels/trend_viewmodel.dart';
import '../models/trend_state.dart';

class TrendScreen extends StatelessWidget {
  const TrendScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDCEBDD),
      body: SafeArea(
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
    final sortedDates = state.sortedDates;
    final values = state.sortedValues;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),

          // Header
          Row(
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

          const SizedBox(height: 32),

          // Title Section
          Row(
            children: [
              Text(
                '${state.fromCurrency} / ${state.toCurrency}',
                style: const TextStyle(
                  color: Color(0xFF1C2B21),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Rate and Change
          if (state.hasData && values.isNotEmpty) ...[
            Row(
              children: [
                Text(
                  state.currentValue.toStringAsFixed(4),
                  style: const TextStyle(
                    color: Color(0xFF1C2B21),
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E3D34),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        values.last >= values.first
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        color: const Color(0xFFDCEBDD),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${((values.last - values.first) / values.first * 100).abs().toStringAsFixed(2)}%',
                        style: const TextStyle(
                          color: Color(0xFFDCEBDD),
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

          // Period Selector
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

          // Chart Card
          Container(
            width: double.infinity,
            height: 280,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFC7DFC9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: state.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF1C2B21),
                      strokeWidth: 2.5,
                    ),
                  )
                : state.hasError
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFF1C2B21),
                              size: 40,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              state.errorMessage ?? 'Error',
                              style: const TextStyle(
                                color: Color(0xFF66786C),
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
                        ? const Center(
                            child: Text(
                              'No data available',
                              style: TextStyle(
                                color: Color(0xFF66786C),
                                fontSize: 14,
                              ),
                            ),
                          )
                        : _buildChart(sortedDates, values, state.minY, state.maxY),
          ),

          const SizedBox(height: 20),

          // Date and Rate Info
          if (state.hasData && sortedDates.isNotEmpty && values.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('MMM d').format(DateTime.parse(sortedDates.last)),
                  style: TextStyle(
                    color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                ),
                Text(
                  values.last.toStringAsFixed(4),
                  style: const TextStyle(
                    color: Color(0xFF1C2B21),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Low/High (24h)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Low (24h)',
                        style: TextStyle(
                          color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.lowValue.toStringAsFixed(4),
                        style: const TextStyle(
                          color: Color(0xFF1C2B21),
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
                          color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.highValue.toStringAsFixed(4),
                        style: const TextStyle(
                          color: Color(0xFF1C2B21),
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

            // Market Sentiment
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFC7DFC9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Text(
                    'Market Sentiment',
                    style: TextStyle(
                      color: const Color(0xFF1C2B21).withValues(alpha: 0.6),
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2E3D34),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      values.last >= values.first ? 'Bullish' : 'Bearish',
                      style: const TextStyle(
                        color: Color(0xFFDCEBDD),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Set Rate Alert Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Rate alerts coming soon!',
                        style: TextStyle(color: Color(0xFFDCEBDD)),
                      ),
                      backgroundColor: const Color(0xFF1C2B21),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.notifications_active_outlined,
                  color: Color(0xFF1C2B21),
                ),
                label: const Text(
                  'Set Rate Alert',
                  style: TextStyle(
                    color: Color(0xFF1C2B21),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEAF3EC),
                  foregroundColor: const Color(0xFF1C2B21),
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
      List<String> sortedDates, List<double> values, double minY, double maxY) {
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
          getDrawingHorizontalLine: (value) => FlLine(
            color: const Color(0xFF2E3D34),
            strokeWidth: 1,
          ),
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
                      color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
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
            color: const Color(0xFF1C2B21),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF2E3D34).withValues(alpha: 0.3),
                  const Color(0xFF2E3D34).withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => const Color(0xFF2E3D34),
            tooltipRoundedRadius: 12,
            getTooltipItems: (spots) {
              return spots.map((spot) {
                final idx = spot.x.toInt();
                final dateStr = idx < sortedDates.length
                    ? DateFormat('MMM d')
                        .format(DateTime.parse(sortedDates[idx]))
                    : '';
                return LineTooltipItem(
                  '${spot.y.toStringAsFixed(4)}\n',
                  const TextStyle(
                    color: Color(0xFFDCEBDD),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: dateStr,
                      style: const TextStyle(
                        color: Color(0xFF66786C),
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2E3D34) : const Color(0xFFC7DFC9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? const Color(0xFFDCEBDD)
                : const Color(0xFF1C2B21).withValues(alpha: 0.5),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}