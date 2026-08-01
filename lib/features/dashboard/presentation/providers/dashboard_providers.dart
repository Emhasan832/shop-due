import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/due.dart';
import '../../../../core/domain/entities/transaction.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/di/hive_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/dashboard_data.dart';

final dashboardDataProvider = FutureProvider<DashboardData>((ref) async {
  ref.watch(appDataChangesProvider);
  final customerRepo = ref.watch(customerRepositoryProvider);
  final transactionRepo = ref.watch(transactionRepositoryProvider);
  final dueRepo = ref.watch(dueRepositoryProvider);
  final currentUser = ref.watch(currentUserProvider);

  final customersResult = await customerRepo.getCustomers();
  final transactionsResult = await transactionRepo.getTransactions();
  final duesResult = await dueRepo.getDues();

  final customers = customersResult.dataOrNull ?? [];
  final transactions = transactionsResult.dataOrNull ?? [];
  final dues = duesResult.dataOrNull ?? [];

  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);

  final todayTransactions = transactions
      .where((t) => !t.createdAt.isBefore(todayStart))
      .toList();

  final activeDues = dues
      .where((d) => d.status != DueStatus.cancelled)
      .toList();

  final totalSales = transactions
      .where((t) => t.type == TransactionType.sale && t.status == TransactionStatus.completed)
      .fold<double>(0, (sum, t) => sum + t.amount);

  final todaySales = todayTransactions
      .where((t) => t.type == TransactionType.sale && t.status == TransactionStatus.completed)
      .fold<double>(0, (sum, t) => sum + t.amount);

  final totalDue = activeDues
      .fold<double>(0, (sum, d) => sum + d.amount);

  final totalPaid = activeDues
      .fold<double>(0, (sum, d) => sum + (d.amount - d.remainingAmount));

  final remainingDue = dues
      .where((d) => d.status != DueStatus.paid && d.status != DueStatus.cancelled)
      .fold<double>(0, (sum, d) => sum + d.remainingAmount);

  final recentTransactions = transactions
      .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final recent = recentTransactions.take(5).toList();

  return DashboardData(
    shopName: 'Shop Due',
    ownerName: currentUser?.name ?? currentUser?.phone ?? 'Owner',
    totalCustomers: customers.length,
    totalSales: totalSales,
    todaySales: todaySales,
    totalDue: totalDue,
    totalPaid: totalPaid,
    remainingDue: remainingDue,
    recentTransactions: recent,
  );
});
