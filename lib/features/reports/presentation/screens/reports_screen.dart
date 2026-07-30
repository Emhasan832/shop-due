import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/price_calculator.dart';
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Theme.of(context).colorScheme.onPrimary,
              unselectedLabelColor:
                  Theme.of(context).colorScheme.onSurfaceVariant,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 13,
              ),
              tabs: const [
                Tab(text: 'Daily'),
                Tab(text: 'Monthly'),
              ],
            ),
          ),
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
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            DateFormatter.fullDate(today),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Sales',
                    value: PriceCalculator.formatBdt(data.dailySales),
                    icon: Icons.trending_up_rounded,
                    color: AppColors.primary,
                  )),
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Collections',
                    value: PriceCalculator.formatBdt(data.dailyCollections),
                    icon: Icons.payments_rounded,
                    color: AppColors.success,
                  )),
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Due Today',
                    value: PriceCalculator.formatBdt(data.dailyDues),
                    icon: Icons.account_balance_rounded,
                    color: AppColors.warning,
                  )),
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Expenses',
                    value: PriceCalculator.formatBdt(data.dailyExpenses),
                    icon: Icons.money_off_rounded,
                    color: AppColors.error,
                  )),
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Net Profit',
                    value: PriceCalculator.formatBdt(data.dailyNetProfit),
                    icon: Icons.show_chart_rounded,
                    color: data.dailyNetProfit >= 0 ? AppColors.success : AppColors.error,
                  )),
                ],
              );
            },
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
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Text(
            DateFormatter.monthYear(now),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Sales',
                    value: PriceCalculator.formatBdt(data.monthlySales),
                    icon: Icons.trending_up_rounded,
                    color: AppColors.primary,
                  )),
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Collections',
                    value: PriceCalculator.formatBdt(data.monthlyCollections),
                    icon: Icons.payments_rounded,
                    color: AppColors.success,
                  )),
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Remaining Due',
                    value: PriceCalculator.formatBdt(data.remainingDue),
                    icon: Icons.account_balance_rounded,
                    color: AppColors.warning,
                  )),
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Expenses',
                    value: PriceCalculator.formatBdt(data.monthlyExpenses),
                    icon: Icons.money_off_rounded,
                    color: AppColors.error,
                  )),
                  SizedBox(width: cardWidth, child: ReportSummaryCard(
                    label: 'Net Profit',
                    value: PriceCalculator.formatBdt(data.monthlyNetProfit),
                    icon: Icons.show_chart_rounded,
                    color: data.monthlyNetProfit >= 0 ? AppColors.success : AppColors.error,
                  )),
                ],
              );
            },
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

final class _ReportShimmer extends StatelessWidget {
  const _ReportShimmer();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          height: 16,
          width: 160,
          decoration:
              BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          3,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 80,
              decoration:
                  BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 240,
          decoration:
              BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
        ),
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
            Icon(Icons.cloud_off_rounded,
                size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text('Something went wrong', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(message,
                style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center),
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
