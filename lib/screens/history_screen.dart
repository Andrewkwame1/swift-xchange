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
      backgroundColor: const Color(0xFF1E2B36),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _showMenu(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A3B47),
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
                            color: Color(0xFFEAF3EC),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Review your recent exchange activity',
                          style: TextStyle(
                            color: const Color(
                              0xFFEAF3EC,
                            ).withValues(alpha: 0.6),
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
                              ? const Color(0xFF3D5060)
                              : const Color(0xFF2A3B47),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          vm.isSearching
                              ? Icons.close_rounded
                              : Icons.search_rounded,
                          color: const Color(0xFFEAF3EC),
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
                            color: const Color(0xFF2A3B47),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFEAF3EC),
                            size: 24,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Search Bar
            Consumer<HistoryViewModel>(
              builder: (context, vm, _) {
                if (!vm.isSearching) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A3B47),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      autofocus: true,
                      onChanged: (value) => vm.setSearchQuery(value),
                      style: const TextStyle(
                        color: Color(0xFFEAF3EC),
                        fontSize: 15,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search conversions...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF8CA3AE),
                          fontSize: 15,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF8CA3AE),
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

            // History List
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
                            decoration: const BoxDecoration(
                              color: Color(0xFF2A3B47),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.receipt_long_rounded,
                              color: const Color(
                                0xFFEAF3EC,
                              ).withValues(alpha: 0.3),
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No conversions yet',
                            style: TextStyle(
                              color: const Color(
                                0xFFEAF3EC,
                              ).withValues(alpha: 0.5),
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Your saved conversions will appear here',
                            style: TextStyle(
                              color: const Color(
                                0xFFEAF3EC,
                              ).withValues(alpha: 0.3),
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
                          color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
                          fontSize: 16,
                        ),
                      ),
                    );
                  }

                  // Group records by date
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
                                  color: Color(0xFFEAF3EC),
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
            _MenuItem(
              icon: Icons.currency_exchange_rounded,
              label: 'Converter',
              onTap: () {
                Navigator.pop(ctx);
                // Already on converter if coming from home
              },
            ),
            _MenuItem(
              icon: Icons.history_rounded,
              label: 'History',
              onTap: () => Navigator.pop(ctx),
            ),
            _MenuItem(
              icon: Icons.show_chart_rounded,
              label: 'Trends',
              onTap: () {
                Navigator.pop(ctx);
              },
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

  void _confirmClear(BuildContext context, HistoryViewModel vm) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2A3B47),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Clear History',
          style: TextStyle(
            color: Color(0xFFEAF3EC),
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          'Delete all conversion records?',
          style: TextStyle(color: Color(0xFF8CA3AE)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF8CA3AE)),
            ),
          ),
          TextButton(
            onPressed: () {
              vm.clearAll();
              Navigator.pop(ctx);
            },
            child: const Text(
              'Clear',
              style: TextStyle(color: Color(0xFFEAF3EC)),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuItem({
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
          color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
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
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 10, left: 24, right: 24),
        decoration: BoxDecoration(
          color: const Color(0xFF3D5060),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_rounded,
          color: Color(0xFFEAF3EC),
          size: 28,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10, left: 24, right: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF2A3B47),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF3D5060),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                record.fromCurrency == 'USD'
                    ? Icons.currency_exchange_rounded
                    : Icons.sync_alt_rounded,
                color: const Color(0xFFEAF3EC),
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
                      color: Color(0xFFEAF3EC),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('hh:mm a').format(record.timestamp),
                    style: TextStyle(
                      color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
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
                    color: Color(0xFFEAF3EC),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${record.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: const Color(0xFFEAF3EC).withValues(alpha: 0.5),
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
            color: hasData ? const Color(0xFF3D5060) : const Color(0xFF2A3B47),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: hasData
                    ? const Color(0xFFEAF3EC)
                    : const Color(0xFFEAF3EC).withValues(alpha: 0.3),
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
