import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/transaction.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/price_calculator.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../providers/transactions_providers.dart';
import '../widgets/transaction_card.dart';
import '../widgets/transaction_filter_bar.dart';

final class TransactionHistoryScreen extends ConsumerStatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  ConsumerState<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

final class _TransactionHistoryScreenState
    extends ConsumerState<TransactionHistoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final initial = ref.read(transactionSearchQueryProvider);
    _searchController.text = initial;
    _searchQuery = initial;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transactionsAsync = ref.watch(transactionsProvider);
    final filtered = ref.watch(filteredTransactionsProvider);
    final typeFilter = ref.watch(transactionTypeFilterProvider);
    final dateRange = ref.watch(transactionDateRangeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          if (dateRange != null)
            IconButton(
              icon: const Icon(Icons.clear_rounded),
              tooltip: 'Clear date filter',
              onPressed: () =>
                  ref.read(transactionDateRangeProvider.notifier).update(null),
            ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.date_range_rounded),
            tooltip: 'Date filter',
            onSelected: (value) => _onDateFilter(context, ref, value),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'today', child: Text('Today')),
              const PopupMenuItem(value: 'week', child: Text('This Week')),
              const PopupMenuItem(value: 'month', child: Text('This Month')),
              const PopupMenuItem(value: 'custom', child: Text('Custom Range')),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'clear',
                enabled: dateRange != null,
                child: Text('Clear Filter',
                    style: TextStyle(color: theme.colorScheme.error)),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (v) {
                _searchQuery = v;
                ref.read(transactionSearchQueryProvider.notifier).update(v);
              },
              decoration: InputDecoration(
                hintText: 'Search transactions...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _searchQuery = '';
                          ref
                              .read(transactionSearchQueryProvider.notifier)
                              .update('');
                        },
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 4),
          TransactionFilterBar(
            selectedType: typeFilter,
            onTypeChanged: (type) =>
                ref.read(transactionTypeFilterProvider.notifier).update(type),
          ),
          if (dateRange != null) _DateRangeBanner(dateRange: dateRange),
          const SizedBox(height: 8),
          Expanded(
            child: transactionsAsync.when(
              data: (_) => filtered.isEmpty
                  ? _buildEmptyState(theme)
                  : _buildTransactionList(context, filtered),
              loading: () => const _TransactionShimmer(),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Unable to load transactions',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) => Center(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer
                      .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  size: 48,
                  color: theme.colorScheme.onSurfaceVariant
                      .withValues(alpha: 0.4),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'No transactions found',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Transactions from sales, dues, and payments\nwill appear here.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );

  Widget _buildTransactionList(
    BuildContext context,
    List<Transaction> items,
  ) {
    final theme = Theme.of(context);
    final total = items.fold<double>(0, (sum, t) => sum + t.amount);
    final count = items.length;

    return ResponsiveLayout(
      mobile: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
            child: Text(
              '$count transaction${count == 1 ? '' : 's'} — ${PriceCalculator.formatBdt(total)} total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ...items.map((tx) => TransactionCard(transaction: tx)),
        ],
      ),
      tablet: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
            child: Text(
              '$count transaction${count == 1 ? '' : 's'} — ${PriceCalculator.formatBdt(total)} total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ...items.map((tx) => TransactionCard(transaction: tx)),
        ],
      ),
      desktop: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
            child: Text(
              '$count transaction${count == 1 ? '' : 's'} — ${PriceCalculator.formatBdt(total)} total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          ...items.map((tx) => TransactionCard(transaction: tx)),
        ],
      ),
    );
  }

  void _onDateFilter(BuildContext context, WidgetRef ref, String value) {
    final now = DateTime.now();
    final notifier = ref.read(transactionDateRangeProvider.notifier);
    switch (value) {
      case 'today':
        final start = DateTime(now.year, now.month, now.day);
        notifier.update(DateTimeRange(start: start, end: start));
      case 'week':
        final start = now.subtract(Duration(days: now.weekday - 1));
        notifier.update(
          DateTimeRange(
            start: DateTime(start.year, start.month, start.day),
            end: now,
          ),
        );
      case 'month':
        final start = DateTime(now.year, now.month, 1);
        notifier.update(DateTimeRange(start: start, end: now));
      case 'custom':
        _showCustomDateRangePicker(context, ref);
      case 'clear':
        notifier.update(null);
    }
  }

  Future<void> _showCustomDateRangePicker(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365 * 5)),
      lastDate: now,
      initialDateRange: ref.read(transactionDateRangeProvider) ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 30)),
            end: now,
          ),
    );
    if (picked != null) {
      ref.read(transactionDateRangeProvider.notifier).update(picked);
    }
  }
}

final class _DateRangeBanner extends StatelessWidget {
  final DateTimeRange dateRange;

  const _DateRangeBanner({required this.dateRange});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.date_range_rounded,
              size: 16,
              color: theme.colorScheme.onPrimaryContainer,
            ),
            const SizedBox(width: 6),
            Text(
              '${DateFormatter.format(dateRange.start)} — ${DateFormatter.format(dateRange.end)}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _TransactionShimmer extends StatelessWidget {
  const _TransactionShimmer();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      itemCount: 6,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 160,
                        height: 14,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 100,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: 60,
                      height: 14,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: 50,
                      height: 18,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
