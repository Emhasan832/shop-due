import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/transaction.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../providers/transactions_providers.dart';
import '../widgets/transaction_card.dart';
import '../widgets/transaction_filter_bar.dart';

final class TransactionHistoryScreen extends ConsumerWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final transactionsAsync = ref.watch(transactionsProvider);
    final filtered = ref.watch(filteredTransactionsProvider);
    final searchQuery = ref.watch(transactionSearchQueryProvider);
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
              const PopupMenuItem(
                value: 'today',
                child: Text('Today'),
              ),
              const PopupMenuItem(
                value: 'week',
                child: Text('This Week'),
              ),
              const PopupMenuItem(
                value: 'month',
                child: Text('This Month'),
              ),
              const PopupMenuItem(
                value: 'custom',
                child: Text('Custom Range'),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'clear',
                enabled: dateRange != null,
                child: Text(
                  'Clear Filter',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _SearchBar(
            initialValue: searchQuery,
            onChanged: (v) =>
                ref.read(transactionSearchQueryProvider.notifier).update(v),
          ),
          const SizedBox(height: 4),
          TransactionFilterBar(
            selectedType: typeFilter,
            onTypeChanged: (type) =>
                ref.read(transactionTypeFilterProvider.notifier).update(type),
          ),
          if (dateRange != null)
            _DateRangeBanner(dateRange: dateRange),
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
          Icon(
            Icons.receipt_long_rounded,
            size: 72,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No transactions found',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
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
    final total =
        items.fold<double>(0, (sum, t) => sum + t.amount);
    final count = items.length;

    return ResponsiveLayout(
      mobile: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 88),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '$count transaction${count == 1 ? '' : 's'} — \$${total.toStringAsFixed(2)} total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
          ...items.map((tx) => TransactionCard(transaction: tx)),
        ],
      ),
      tablet: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: 48,
          vertical: 8,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '$count transaction${count == 1 ? '' : 's'} — \$${total.toStringAsFixed(2)} total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
          ...items.map((tx) => TransactionCard(transaction: tx)),
        ],
      ),
      desktop: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: 96,
          vertical: 8,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              '$count transaction${count == 1 ? '' : 's'} — \$${total.toStringAsFixed(2)} total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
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

final class _SearchBar extends StatefulWidget {
  final String initialValue;
  final ValueChanged<String> onChanged;

  const _SearchBar({
    required this.initialValue,
    required this.onChanged,
  });

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

final class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(_SearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue &&
        widget.initialValue != _controller.text) {
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: 'Search transactions...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: widget.initialValue.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () {
                    _controller.clear();
                    widget.onChanged('');
                  },
                )
              : null,
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest
              .withValues(alpha: 0.5),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

final class _DateRangeBanner extends StatelessWidget {
  final DateTimeRange dateRange;

  const _DateRangeBanner({required this.dateRange});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: 6,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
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
                          borderRadius: BorderRadius.circular(2),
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
