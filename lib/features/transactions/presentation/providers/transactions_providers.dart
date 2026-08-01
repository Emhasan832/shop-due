import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/transaction.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/di/hive_providers.dart';

final transactionsProvider = FutureProvider<List<Transaction>>((ref) async {
  ref.watch(appDataChangesProvider);
  final repo = ref.watch(transactionRepositoryProvider);
  final result = await repo.getTransactions();
  final transactions = result.dataOrNull ?? [];
  transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return transactions;
});

final class TransactionSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;
}

final transactionSearchQueryProvider =
    NotifierProvider<TransactionSearchQueryNotifier, String>(
  TransactionSearchQueryNotifier.new,
);

final class TransactionTypeFilterNotifier
    extends Notifier<TransactionType?> {
  @override
  TransactionType? build() => null;

  void update(TransactionType? value) => state = value;
}

final transactionTypeFilterProvider =
    NotifierProvider<TransactionTypeFilterNotifier, TransactionType?>(
  TransactionTypeFilterNotifier.new,
);

final class TransactionDateRangeNotifier
    extends Notifier<DateTimeRange?> {
  @override
  DateTimeRange? build() => null;

  void update(DateTimeRange? value) => state = value;
}

final transactionDateRangeProvider =
    NotifierProvider<TransactionDateRangeNotifier, DateTimeRange?>(
  TransactionDateRangeNotifier.new,
);

final filteredTransactionsProvider = Provider<List<Transaction>>((ref) {
  final transactionsAsync = ref.watch(transactionsProvider);
  final transactions = transactionsAsync.value ?? [];
  final searchQuery = ref.watch(transactionSearchQueryProvider);
  final typeFilter = ref.watch(transactionTypeFilterProvider);
  final dateRange = ref.watch(transactionDateRangeProvider);

  var result = transactions;

  if (typeFilter case final type?) {
    result = result.where((t) => t.type == type).toList();
  }

  if (dateRange case final range?) {
    final endOfRange = range.end.add(const Duration(days: 1));
    result = result
        .where((t) =>
            t.createdAt.isAfter(range.start) &&
            t.createdAt.isBefore(endOfRange))
        .toList();
  }

  if (searchQuery.isNotEmpty) {
    final q = searchQuery.toLowerCase();
    result = result
        .where((t) =>
            t.description.toLowerCase().contains(q) ||
            t.type.name.toLowerCase().contains(q))
        .toList();
  }

  return result;
});

final transactionByIdProvider =
    FutureProvider.family<Transaction?, String>((ref, id) async {
  final repo = ref.watch(transactionRepositoryProvider);
  final result = await repo.getTransaction(id);
  return result.dataOrNull;
});
