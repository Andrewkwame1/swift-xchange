import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../viewmodels/history_viewmodel.dart';
import '../models/conversion_record.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.scaffold,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  Text(
                    'SwiftXchange',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'History',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Review your recent exchange activity',
                          style: TextStyle(
                            color: colors.textSecondary.withValues(alpha: 0.6),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Consumer<HistoryViewModel>(
                    builder: (_, vm, _) => GestureDetector(
                      onTap: () => vm.toggleSearch(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: vm.isSearching
                              ? colors.accent
                              : colors.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          vm.isSearching
                              ? Icons.close_rounded
                              : Icons.search_rounded,
                          color: colors.textPrimary,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Consumer<HistoryViewModel>(
                    builder: (_, vm, _) {
                      if (vm.state.isEmpty) return const SizedBox();
                      return GestureDetector(
                        onTap: () => _confirmClear(context, vm),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.delete_outline_rounded,
                            color: colors.textPrimary,
                            size: 24,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            Consumer<HistoryViewModel>(
              builder: (context, vm, _) {
                if (!vm.isSearching) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      autofocus: true,
                      onChanged: (value) => vm.setSearchQuery(value),
                      style: TextStyle(color: colors.textPrimary, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Search conversions...',
                        hintStyle: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 15,
                        ),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: colors.textSecondary,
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
                );
              },
            ),

            const SizedBox(height: 16),

            Expanded(
              child: Consumer<HistoryViewModel>(
                builder: (context, vm, _) {
                  final records = vm.filteredRecords;

                  if (records.isEmpty && vm.state.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              color: colors.textPrimary.withValues(alpha: 0.3),
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No conversions yet',
                            style: TextStyle(
                              color: colors.textPrimary.withValues(alpha: 0.5),
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your saved conversions will appear here',
                            style: TextStyle(
                              color: colors.textPrimary.withValues(alpha: 0.3),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (records.isEmpty) {
                    return Center(
                      child: Text(
                        'No results for "${vm.searchQuery}"',
                        style: TextStyle(
                          color: colors.textPrimary.withValues(alpha: 0.5),
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  // Grouping compares calendar days, not elapsed hours: each
                  // timestamp is truncated to year/month/day before the
                  // comparison. A conversion at 23:59 and one at 00:01 are
                  // correctly placed in different groups, which a simple
                  // "less than 24 hours ago" check would get wrong.
                  //
                  // Uses local device time, so the grouping shifts if the user
                  // crosses a time zone. Acceptable — the labels are meant to
                  // read naturally, not to be an audit trail.
                  final now = DateTime.now();
                  final today = DateTime(now.year, now.month, now.day);
                  final yesterday = today.subtract(const Duration(days: 1));

                  final todayRecords = records.where((r) {
                    final recordDate = DateTime(
                      r.timestamp.year,
                      r.timestamp.month,
                      r.timestamp.day,
                    );
                    return recordDate.isAtSameMomentAs(today);
                  }).toList();

                  final yesterdayRecords = records.where((r) {
                    final recordDate = DateTime(
                      r.timestamp.year,
                      r.timestamp.month,
                      r.timestamp.day,
                    );
                    return recordDate.isAtSameMomentAs(yesterday);
                  }).toList();

                  final olderRecords = records.where((r) {
                    final recordDate = DateTime(
                      r.timestamp.year,
                      r.timestamp.month,
                      r.timestamp.day,
                    );
                    return recordDate.isBefore(yesterday);
                  }).toList();

                  return SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Each header is emitted only when its group has
                        // content, so an empty "Yesterday" heading never
                        // appears above nothing.
                        if (todayRecords.isNotEmpty) ...[
                          _SectionHeader(title: 'Today'),
                          ...todayRecords.map((r) => _HistoryTile(record: r)),
                        ],
                        if (yesterdayRecords.isNotEmpty) ...[
                          _SectionHeader(title: 'Yesterday'),
                          ...yesterdayRecords.map(
                            (r) => _HistoryTile(record: r),
                          ),
                        ],
                        if (olderRecords.isNotEmpty) ...[
                          _SectionHeader(title: 'Older'),
                          ...olderRecords.map((r) => _HistoryTile(record: r)),
                        ],

                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Weekly Volume',
                                style: TextStyle(
                                  color: colors.textPrimary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                                    .map(
                                      (day) => _WeekDot(
                                        label: day,
                                        hasData: _hasDataForDay(
                                          vm.state.records,
                                          day,
                                        ),
                                      ),
                                    )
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
    return records.any(
      (r) =>
          r.timestamp.year == targetDate.year &&
          r.timestamp.month == targetDate.month &&
          r.timestamp.day == targetDate.day,
    );
  }

  void _confirmClear(BuildContext context, HistoryViewModel vm) {
    final colors = AppColors.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Clear History',
          style: TextStyle(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'Delete all conversion records?',
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: colors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              vm.clearAll();
              Navigator.pop(ctx);
            },
            child: Text('Clear', style: TextStyle(color: colors.textPrimary)),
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
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
      child: Text(
        title,
        style: TextStyle(
          color: colors.textPrimary.withValues(alpha: 0.5),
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
    final colors = AppColors.of(context);
    return Dismissible(
      key: Key(record.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) {
        context.read<HistoryViewModel>().deleteRecord(record.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Conversion deleted',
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
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 10, left: 24, right: 24),
        decoration: BoxDecoration(
          color: colors.accent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_rounded, color: colors.textPrimary, size: 28),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10, left: 24, right: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                record.fromCurrency == 'USD'
                    ? Icons.currency_exchange_rounded
                    : Icons.sync_alt_rounded,
                color: colors.textPrimary,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${record.fromCurrency} to ${record.toCurrency}',
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('hh:mm a').format(record.timestamp),
                    style: TextStyle(
                      color: colors.textPrimary.withValues(alpha: 0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${record.result.toStringAsFixed(2)} ${record.toCurrency}',
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${record.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: colors.textPrimary.withValues(alpha: 0.5),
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
    final colors = AppColors.of(context);
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: hasData ? colors.accent : colors.surface,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: hasData
                    ? colors.textPrimary
                    : colors.textPrimary.withValues(alpha: 0.3),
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
