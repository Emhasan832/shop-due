import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/due.dart';
import '../../../../core/domain/entities/transaction.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/di/hive_providers.dart';
import '../../domain/report_data.dart';

final reportDataProvider = FutureProvider<ReportData>((ref) async {
  ref.watch(appDataChangesProvider);
  final transactionRepo = ref.watch(transactionRepositoryProvider);
  final dueRepo = ref.watch(dueRepositoryProvider);

  final transactionsResult = await transactionRepo.getTransactions();
  final duesResult = await dueRepo.getDues();

  final transactions = transactionsResult.dataOrNull ?? [];
  final dues = duesResult.dataOrNull ?? [];

  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);
  final monthStart = DateTime(now.year, now.month, 1);

  final todayTx = transactions
      .where((t) => !t.createdAt.isBefore(todayStart))
      .toList();

  final monthTx = transactions
      .where((t) => !t.createdAt.isBefore(monthStart))
      .toList();

  final dailySales = todayTx
      .where((t) => t.type == TransactionType.sale && t.status == TransactionStatus.completed)
      .fold<double>(0, (s, t) => s + t.amount);

  final dailyCollections = todayTx
      .where((t) => t.type == TransactionType.payment && t.status == TransactionStatus.completed)
      .fold<double>(0, (s, t) => s + t.amount);

  final dailyDues = todayTx
      .where((t) => t.type == TransactionType.due && t.status != TransactionStatus.completed)
      .fold<double>(0, (s, t) => s + t.amount);

  final dailyExpenses = todayTx
      .where((t) => t.type == TransactionType.expense)
      .fold<double>(0, (s, t) => s + t.amount);

  final monthlySales = monthTx
      .where((t) => t.type == TransactionType.sale && t.status == TransactionStatus.completed)
      .fold<double>(0, (s, t) => s + t.amount);

  final monthlyCollections = monthTx
      .where((t) => t.type == TransactionType.payment && t.status == TransactionStatus.completed)
      .fold<double>(0, (s, t) => s + t.amount);

  final monthlyDues = monthTx
      .where((t) => t.type == TransactionType.due && t.status != TransactionStatus.completed)
      .fold<double>(0, (s, t) => s + t.amount);

  final monthlyExpenses = monthTx
      .where((t) => t.type == TransactionType.expense)
      .fold<double>(0, (s, t) => s + t.amount);

  final remainingDue = dues
      .where((d) => d.status != DueStatus.paid && d.status != DueStatus.cancelled)
      .fold<double>(0, (s, d) => s + d.remainingAmount);

  final nextMonth = now.month == 12 ? 1 : now.month + 1;
  final nextYear = now.month == 12 ? now.year + 1 : now.year;
  final daysInMonth = DateTime(nextYear, nextMonth, 0).day;
  final dailyChartData = List.generate(daysInMonth, (i) {
    final day = DateTime(now.year, now.month, i + 1);
    final nextDay = DateTime(now.year, now.month, i + 2);

    final dayTx = transactions.where((t) =>
        !t.createdAt.isBefore(day) && t.createdAt.isBefore(nextDay));

    return DaySummary(
      date: day,
      sales: dayTx
          .where((t) => t.type == TransactionType.sale && t.status == TransactionStatus.completed)
          .fold<double>(0, (s, t) => s + t.amount),
      collections: dayTx
          .where((t) => t.type == TransactionType.payment && t.status == TransactionStatus.completed)
          .fold<double>(0, (s, t) => s + t.amount),
      dues: dayTx
          .where((t) => t.type == TransactionType.due && t.status != TransactionStatus.completed)
          .fold<double>(0, (s, t) => s + t.amount),
      expenses: dayTx
          .where((t) => t.type == TransactionType.expense)
          .fold<double>(0, (s, t) => s + t.amount),
    );
  });

  final typeDistribution = <TransactionType, double>{};
  for (final type in TransactionType.values) {
    final total = monthTx
        .where((t) => t.type == type && t.status == TransactionStatus.completed)
        .fold<double>(0, (s, t) => s + t.amount);
    if (total > 0) typeDistribution[type] = total;
  }

  return ReportData(
    dailySales: dailySales,
    dailyCollections: dailyCollections,
    dailyDues: dailyDues,
    dailyExpenses: dailyExpenses,
    monthlySales: monthlySales,
    monthlyCollections: monthlyCollections,
    monthlyDues: monthlyDues,
    monthlyExpenses: monthlyExpenses,
    remainingDue: remainingDue,
    dailyChartData: dailyChartData,
    typeDistribution: typeDistribution,
  );
});
