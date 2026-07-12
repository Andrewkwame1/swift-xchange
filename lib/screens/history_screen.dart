import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/history_viewmodel.dart';
import '../models/conversion_record.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDCEBDD),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C2B21),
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
            const SizedBox(height: 24),

            // Title Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'History',
                          style: TextStyle(
                            color: Color(0xFF1C2B21),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Review your recent exchange activity',
                          style: TextStyle(
                            color: const Color(0xFF1C2B21).withValues(alpha: 0.6),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC7DFC9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF1C2B21),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Consumer<HistoryViewModel>(
                    builder: (_, vm, _) {
                      if (vm.state.isEmpty) return const SizedBox();
                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC7DFC9),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: GestureDetector(
                          onTap: () => _confirmClear(context, vm),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFF1C2B21),
                            size: 24,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // History List
            Expanded(
              child: Consumer<HistoryViewModel>(
                builder: (context, vm, _) {
                  final state = vm.state;

                  if (state.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: const BoxDecoration(
                              color: Color(0xFFC7DFC9),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              color: const Color(0xFF1C2B21).withValues(alpha: 0.3),
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No conversions yet',
                            style: TextStyle(
                              color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your saved conversions will appear here',
                            style: TextStyle(
                              color: const Color(0xFF1C2B21).withValues(alpha: 0.3),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  // Group records by date
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final yesterday = today.subtract(const Duration(days: 1));

                  final todayRecords = state.records.where((r) {
                    final recordDate = DateTime(
                        r.timestamp.year, r.timestamp.month, r.timestamp.day);
                    return recordDate.isAtSameMomentAs(today);
                  }).toList();

                  final yesterdayRecords = state.records.where((r) {
                    final recordDate = DateTime(
                        r.timestamp.year, r.timestamp.month, r.timestamp.day);
                    return recordDate.isAtSameMomentAs(yesterday);
                  }).toList();

                  final olderRecords = state.records.where((r) {
                    final recordDate = DateTime(
                        r.timestamp.year, r.timestamp.month, r.timestamp.day);
                    return recordDate.isBefore(yesterday);
                  }).toList();

                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (todayRecords.isNotEmpty) ...[
                          _SectionHeader(title: 'Today'),
                          ...todayRecords.map((r) => _HistoryTile(record: r)),
                        ],
                        if (yesterdayRecords.isNotEmpty) ...[
                          _SectionHeader(title: 'Yesterday'),
                          ...yesterdayRecords.map((r) => _HistoryTile(record: r)),
                        ],
                        if (olderRecords.isNotEmpty) ...[
                          _SectionHeader(title: 'Older'),
                          ...olderRecords.map((r) => _HistoryTile(record: r)),
                        ],

                        // Weekly Volume
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Weekly Volume',
                                style: TextStyle(
                                  color: Color(0xFF1C2B21),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                                    .map((day) => _WeekDot(
                                          label: day,
                                          hasData: _hasDataForDay(
                                              state.records, day),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _hasDataForDay(List<ConversionRecord> records, String day) {
    final now = DateTime.now();
    final dayIndex = ['M', 'T', 'W', 'T', 'F', 'S', 'S'].indexOf(day);
    final currentDayIndex = now.weekday - 1;
    final daysAgo = currentDayIndex - dayIndex;
    if (daysAgo < 0) return false;
    final targetDate = now.subtract(Duration(days: daysAgo));
    return records.any((r) =>
        r.timestamp.year == targetDate.year &&
        r.timestamp.month == targetDate.month &&
        r.timestamp.day == targetDate.day);
  }

  void _confirmClear(BuildContext context, HistoryViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFC7DFC9),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Clear History',
          style: TextStyle(
              color: Color(0xFF1C2B21), fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Delete all conversion records?',
          style: TextStyle(color: Color(0xFF66786C)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF66786C))),
          ),
          TextButton(
            onPressed: () {
              vm.clearAll();
              Navigator.pop(ctx);
            },
            child: const Text('Clear',
                style: TextStyle(color: Color(0xFF1C2B21))),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: Text(
        title,
        style: TextStyle(
          color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final ConversionRecord record;

  const _HistoryTile({required this.record});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(record.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        context.read<HistoryViewModel>().deleteRecord(record.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Conversion deleted',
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
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 10, left: 24, right: 24),
        decoration: BoxDecoration(
          color: const Color(0xFF1C2B21),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_rounded,
          color: Color(0xFFDCEBDD),
          size: 28,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10, left: 24, right: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFC7DFC9),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF2E3D34),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                record.fromCurrency == 'USD'
                    ? Icons.currency_exchange_rounded
                    : Icons.sync_alt_rounded,
                color: const Color(0xFFDCEBDD),
                size: 20,
              ),
            ),
            const SizedBox(width: 14),

            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${record.fromCurrency} to ${record.toCurrency}',
                    style: const TextStyle(
                      color: Color(0xFF1C2B21),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('hh:mm a').format(record.timestamp),
                    style: TextStyle(
                      color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Amounts
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${record.result.toStringAsFixed(2)} ${record.toCurrency}',
                  style: const TextStyle(
                    color: Color(0xFF1C2B21),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${record.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: const Color(0xFF1C2B21).withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekDot extends StatelessWidget {
  final String label;
  final bool hasData;

  const _WeekDot({required this.label, required this.hasData});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: hasData ? const Color(0xFF2E3D34) : const Color(0xFFC7DFC9),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: hasData
                    ? const Color(0xFFDCEBDD)
                    : const Color(0xFF1C2B21).withValues(alpha: 0.3),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}