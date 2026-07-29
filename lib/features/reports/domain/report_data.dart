import '../../../core/domain/entities/transaction.dart';

final class DaySummary {
  final DateTime date;
  final double sales;
  final double collections;
  final double dues;

  const DaySummary({
    required this.date,
    required this.sales,
    required this.collections,
    required this.dues,
  });

  double get total => sales + collections + dues;
}

final class ReportData {
  final double dailySales;
  final double dailyCollections;
  final double dailyDues;
  final double monthlySales;
  final double monthlyCollections;
  final double monthlyDues;
  final double remainingDue;
  final List<DaySummary> dailyChartData;
  final Map<TransactionType, double> typeDistribution;

  const ReportData({
    required this.dailySales,
    required this.dailyCollections,
    required this.dailyDues,
    required this.monthlySales,
    required this.monthlyCollections,
    required this.monthlyDues,
    required this.remainingDue,
    required this.dailyChartData,
    required this.typeDistribution,
  });

  double get dailyTotal => dailySales + dailyCollections + dailyDues;
  double get monthlyTotal => monthlySales + monthlyCollections + monthlyDues;
}
