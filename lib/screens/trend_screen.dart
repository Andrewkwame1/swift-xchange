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
      backgroundColor: const Color(0xFF1E2B36),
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
              GestureDetector(
                onTap: () => _showMenu(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3D5060),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.menu_rounded,
                    color: Color(0xFFEAF3EC),
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'SwiftXchange',
                style: TextStyle(
                  color: Color(0xFFEAF3EC),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => _showSettings(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A3B47),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.settings_rounded,
                    color: Color(0xFFEAF3EC),
                    size: 26,
                  ),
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
                  color: Color(0xFFEAF3EC),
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
                    color: Color(0xFFEAF3EC),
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
                    color: const Color(0xFF3D5060),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        values.last >= values.first
                            ? Icons.arrow_upward_rounded
                            : Icons.arrow_downward_rounded,
                        color: const Color(0xFFEAF3EC),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${((values.last - values.first) / values.first * 100).abs().toStringAsFixed(2)}%',
                        style: const TextStyle(
                          color: Color(0xFFEAF3EC),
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
              color: const Color(0xFF2A3B47),
              borderRadius: BorderRadius.circular(20),
            ),
            child: state.isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFEAF3EC),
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
                          color: Color(0xFFEAF3EC),
                          size: 40,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.errorMessage ?? 'Error',
                          style: const TextStyle(
                            color: Color(0xFF8CA3AE),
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
                      style: TextStyle(color: Color(0xFF8CA3AE), fontSize: 14),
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
                    color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
                    fontSize: 13,
                  ),
                ),
                Text(
                  values.last.toStringAsFixed(4),
                  style: const TextStyle(
                    color: Color(0xFFEAF3EC),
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
                          color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.lowValue.toStringAsFixed(4),
                        style: const TextStyle(
                          color: Color(0xFFEAF3EC),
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
                          color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.highValue.toStringAsFixed(4),
                        style: const TextStyle(
                          color: Color(0xFFEAF3EC),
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
                color: const Color(0xFF2A3B47),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Text(
                    'Market Sentiment',
                    style: TextStyle(
                      color: const Color(0xFFEAF3EC).withValues(alpha: 0.6),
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
                      color: const Color(0xFF3D5060),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      values.last >= values.first ? 'Bullish' : 'Bearish',
                      style: const TextStyle(
                        color: Color(0xFFEAF3EC),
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
                        style: TextStyle(color: Color(0xFFEAF3EC)),
                      ),
                      backgroundColor: const Color(0xFF3D5060),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.notifications_active_outlined,
                  color: Color(0xFF1E2B36),
                ),
                label: const Text(
                  'Set Rate Alert',
                  style: TextStyle(
                    color: Color(0xFF1E2B36),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEAF3EC),
                  foregroundColor: const Color(0xFF1E2B36),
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
  ) {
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
              FlLine(color: const Color(0xFF3D5060), strokeWidth: 1),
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
                      color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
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
            color: const Color(0xFFEAF3EC),
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF3D5060).withValues(alpha: 0.3),
                  const Color(0xFF3D5060).withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => const Color(0xFF3D5060),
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
                  const TextStyle(
                    color: Color(0xFFEAF3EC),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  children: [
                    TextSpan(
                      text: dateStr,
                      style: const TextStyle(
                        color: Color(0xFF8CA3AE),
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
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF2A3B47),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF8CA3AE),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'SwiftXchange',
              style: TextStyle(
                color: Color(0xFFEAF3EC),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Currency Converter v1.0.0',
              style: TextStyle(
                color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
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

  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2A3B47),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Color(0xFFEAF3EC),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFF8CA3AE)),
              title: const Text(
                'About',
                style: TextStyle(color: Color(0xFFEAF3EC)),
              ),
              subtitle: Text(
                'SwiftXchange v1.0.0',
                style: TextStyle(
                  color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
              onTap: () => Navigator.pop(ctx),
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(color: Color(0xFF3D5060)),
            ListTile(
              leading: const Icon(
                Icons.color_lens_rounded,
                color: Color(0xFF8CA3AE),
              ),
              title: const Text(
                'Dark Mode',
                style: TextStyle(color: Color(0xFFEAF3EC)),
              ),
              subtitle: Text(
                'Always on',
                style: TextStyle(
                  color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
              trailing: const Icon(
                Icons.check_circle,
                color: Color(0xFF8CA3AE),
                size: 20,
              ),
              onTap: () => Navigator.pop(ctx),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF8CA3AE)),
            ),
          ),
        ],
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
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFEAF3EC)),
      title: Text(
        label,
        style: const TextStyle(
          color: Color(0xFFEAF3EC),
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: Color(0xFF8CA3AE),
      ),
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF3D5060) : const Color(0xFF2A3B47),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? const Color(0xFFEAF3EC)
                : const Color(0xFFEAF3EC).withValues(alpha: 0.5),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
