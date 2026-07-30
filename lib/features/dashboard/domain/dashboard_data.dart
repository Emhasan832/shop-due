import '../../../core/domain/entities/transaction.dart';

final class DashboardData {
  final String shopName;
  final String ownerName;
  final int totalCustomers;
  final double totalSales;
  final double todaySales;
  final double totalDue;
  final double totalPaid;
  final double remainingDue;
  final List<Transaction> recentTransactions;

  const DashboardData({
    required this.shopName,
    required this.ownerName,
    required this.totalCustomers,
    this.totalSales = 0,
    this.todaySales = 0,
    this.totalDue = 0,
    this.totalPaid = 0,
    this.remainingDue = 0,
    required this.recentTransactions,
  });
}
