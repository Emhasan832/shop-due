import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../domain/report_data.dart';
import '../providers/reports_providers.dart';
import '../widgets/report_charts.dart';
import '../widgets/report_summary_card.dart';

final class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

final class _ReportsScreenState extends ConsumerState<ReportsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reportAsync = ref.watch(reportDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Daily'),
            Tab(text: 'Monthly'),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(reportDataProvider.future),
        child: reportAsync.when(
          data: (data) => TabBarView(
            controller: _tabController,
            children: [
              _DailyReport(data: data),
              _MonthlyReport(data: data),
            ],
          ),
          loading: () => const _ReportShimmer(),
          error: (error, _) => _ReportError(
            message: error.toString(),
            onRetry: () => ref.invalidate(reportDataProvider),
          ),
        ),
      ),
    );
  }
}

final class _DailyReport extends StatelessWidget {
  final ReportData data;

  const _DailyReport({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            DateFormatter.fullDate(today),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ResponsiveLayout(
            mobile: Column(
              children: [
                ReportSummaryCard(
                  label: 'Sales',
                  value: '\$${data.dailySales.toStringAsFixed(2)}',
                  icon: Icons.trending_up_rounded,
                  color: Colors.blue,
                ),
                const SizedBox(height: 12),
                ReportSummaryCard(
                  label: 'Collections',
                  value: '\$${data.dailyCollections.toStringAsFixed(2)}',
                  icon: Icons.payments_rounded,
                  color: Colors.green,
                ),
                const SizedBox(height: 12),
                ReportSummaryCard(
                  label: 'Due Today',
                  value: '\$${data.dailyDues.toStringAsFixed(2)}',
                  icon: Icons.account_balance_rounded,
                  color: Colors.orange,
                ),
              ],
            ),
            tablet: _gridSummary(data.dailySales, data.dailyCollections, data.dailyDues, 'Due Today'),
            desktop: _gridSummary(data.dailySales, data.dailyCollections, data.dailyDues, 'Due Today'),
          ),
        ),
        const SizedBox(height: 20),
        DailyBarChart(data: data),
      ],
    );
  }

}

final class _MonthlyReport extends StatelessWidget {
  final ReportData data;

  const _MonthlyReport({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Text(
            DateFormatter.monthYear(now),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ResponsiveLayout(
            mobile: Column(
              children: [
                ReportSummaryCard(
                  label: 'Sales',
                  value: '\$${data.monthlySales.toStringAsFixed(2)}',
                  icon: Icons.trending_up_rounded,
                  color: Colors.blue,
                ),
                const SizedBox(height: 12),
                ReportSummaryCard(
                  label: 'Collections',
                  value: '\$${data.monthlyCollections.toStringAsFixed(2)}',
                  icon: Icons.payments_rounded,
                  color: Colors.green,
                ),
                const SizedBox(height: 12),
                ReportSummaryCard(
                  label: 'Remaining Due',
                  value: '\$${data.remainingDue.toStringAsFixed(2)}',
                  icon: Icons.account_balance_rounded,
                  color: Colors.orange,
                ),
              ],
            ),
            tablet: _gridSummary(data.monthlySales, data.monthlyCollections, data.remainingDue, 'Remaining Due'),
            desktop: _gridSummary(data.monthlySales, data.monthlyCollections, data.remainingDue, 'Remaining Due'),
          ),
        ),
        const SizedBox(height: 20),
        MonthlyTrendChart(dailyData: data.dailyChartData),
        const SizedBox(height: 16),
        TypePieChart(distribution: data.typeDistribution),
        const SizedBox(height: 24),
      ],
    );
  }
}

Widget _gridSummary(double sales, double collections, double third, String thirdLabel) {
  return GridView.count(
    crossAxisCount: 3,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 12,
    crossAxisSpacing: 12,
    childAspectRatio: 2.2,
    children: [
      ReportSummaryCard(
        label: 'Sales',
        value: '\$${sales.toStringAsFixed(2)}',
        icon: Icons.trending_up_rounded,
        color: Colors.blue,
      ),
      ReportSummaryCard(
        label: 'Collections',
        value: '\$${collections.toStringAsFixed(2)}',
        icon: Icons.payments_rounded,
        color: Colors.green,
      ),
      ReportSummaryCard(
        label: thirdLabel,
        value: '\$${third.toStringAsFixed(2)}',
        icon: Icons.account_balance_rounded,
        color: Colors.orange,
      ),
    ],
  );
}

final class _ReportShimmer extends StatelessWidget {
  const _ReportShimmer();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(height: 16, width: 160, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
        const SizedBox(height: 16),
        ...List.generate(3, (_) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(height: 80, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12))),
        )),
        const SizedBox(height: 16),
        Container(height: 240, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12))),
      ],
    );
  }
}

final class _ReportError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ReportError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text('Something went wrong', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
