import '../../../core/domain/entities/transaction.dart';

final class DashboardData {
  final String shopName;
  final String ownerName;
  final int totalCustomers;
  final double totalDue;
  final double todaySales;
  final double cashBalance;
  final List<Transaction> recentTransactions;

  const DashboardData({
    required this.shopName,
    required this.ownerName,
    required this.totalCustomers,
    required this.totalDue,
    required this.todaySales,
    required this.cashBalance,
    required this.recentTransactions,
  });
}
