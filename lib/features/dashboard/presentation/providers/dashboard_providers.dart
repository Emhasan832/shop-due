import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/transaction.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/di/hive_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/dashboard_data.dart';

const _cashReserveRatio = 0.6;

final dashboardDataProvider = FutureProvider<DashboardData>((ref) async {
  final customerRepo = ref.watch(customerRepositoryProvider);
  final transactionRepo = ref.watch(transactionRepositoryProvider);
  final currentUser = ref.watch(currentUserProvider);

  final customersResult = await customerRepo.getCustomers();
  final transactionsResult = await transactionRepo.getTransactions();

  final customers = customersResult.dataOrNull ?? [];
  final transactions = transactionsResult.dataOrNull ?? [];

  final now = DateTime.now();
  final todayStart = DateTime(now.year, now.month, now.day);

  final todayTransactions = transactions
      .where((t) => t.createdAt.isAfter(todayStart))
      .toList();

  final totalDue = transactions
      .where((t) => t.status != TransactionStatus.completed)
      .fold<double>(0, (sum, t) => sum + t.amount);

  final todaySales = todayTransactions
      .where((t) => t.status == TransactionStatus.completed)
      .fold<double>(0, (sum, t) => sum + t.amount);

  final recentTransactions = transactions
      .where((t) => t.status == TransactionStatus.completed)
      .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  final recent = recentTransactions.take(5).toList();

  return DashboardData(
    shopName: 'Shop Due',
    ownerName: currentUser?.name ?? currentUser?.phone ?? 'Owner',
    totalCustomers: customers.length,
    totalDue: totalDue,
    todaySales: todaySales,
    cashBalance: todaySales * _cashReserveRatio,
    recentTransactions: recent,
  );
});
