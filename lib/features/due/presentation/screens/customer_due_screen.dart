import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/entities/due.dart';
import '../../../../core/domain/entities/settings.dart';
import '../../../../core/errors/result.dart';
import '../../../customers/presentation/providers/customers_providers.dart';
import '../../../../data/di/hive_providers.dart';
import '../../../../shared/utils/due_share_utils.dart';
import '../providers/due_providers.dart';
import '../widgets/balance_card.dart';
import '../widgets/due_card.dart';
import '../widgets/payment_card.dart';

final class CustomerDueScreen extends ConsumerWidget {
  final String customerId;

  const CustomerDueScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duesAsync = ref.watch(customerDuesProvider(customerId));
    final balanceAsync = ref.watch(customerBalanceProvider(customerId));

    Future<void> shareDue(Due due) async {
      final customer = (await ref
              .read(customerRepositoryProvider)
              .getCustomer(customerId))
          .dataOrNull;
      final settings =
          (await ref.read(settingsRepositoryProvider).getSettings()).dataOrNull ??
              Settings.defaultSettings;
      if (!context.mounted) return;

      final message = buildPaymentReminderMessage(
        customerName: customer?.name ?? 'Customer',
        dueAmount: due.remainingAmount,
        dueDate: due.createdAt,
        shopName: settings.shopName,
      );
      await showPaymentReminderSheet(context, message: message);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dues'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => context.push('/customers/$customerId/dues/add'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(customerDuesProvider(customerId));
          ref.invalidate(customerBalanceProvider(customerId));
          ref.invalidate(customerBalancesProvider);
        },
        child: duesAsync.when(
          data: (dues) => _buildDuesList(
            context,
            ref,
            dues,
            balanceAsync,
            customerId,
            (id) => _showDueDetail(context, ref, id),
            shareDue,
          ),
          loading: () => const _DuesShimmer(),
          error: (error, _) => Center(child: Text(error.toString())),
        ),
      ),
    );
  }

  void _showDueDetail(BuildContext context, WidgetRef ref, String dueId) {
    final paymentsAsync = ref.read(duePaymentsProvider(dueId));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.85,
        expand: false,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant
                        .withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Payment History',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: paymentsAsync.when(
                  data: (payments) {
                    if (payments.isEmpty) {
                      return Center(
                        child: Text(
                          'No payments yet',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      );
                    }
                    return ListView.separated(
                      controller: scrollController,
                      itemCount: payments.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (_, i) => PaymentCard(
                        payment: payments[i],
                      ),
                    );
                  },
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (err, _) => Center(child: Text(err.toString())),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _buildDuesList(
  BuildContext context,
  WidgetRef ref,
  List<Due> dues,
  AsyncValue<CustomerBalance> balanceAsync,
  String customerId,
  void Function(String) onShowDueDetail,
  void Function(Due) onShareDue,
) {
  final activeDues =
      dues.where((d) => d.status != DueStatus.paid).toList();
  final paidDues =
      dues.where((d) => d.status == DueStatus.paid).toList();

  return ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
    children: [
      balanceAsync.whenOrNull(
            data: (balance) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: BalanceCard(balance: balance),
            ),
          ) ??
          const SizedBox.shrink(),
      if (activeDues.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'Active Dues',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        ...activeDues.map(
          (due) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DueCard(
              due: due,
              onTap: () => onShowDueDetail(due.id),
              onPay: () => context.push('/dues/${due.id}/pay'),
              onShare: () => onShareDue(due),
            ),
          ),
        ),
      ],
      if (paidDues.isNotEmpty) ...[
        Padding(
          padding: EdgeInsets.only(
            top: activeDues.isNotEmpty ? 16 : 0,
            bottom: 8,
          ),
          child: Text(
            'Payment History',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        ...paidDues.map(
          (due) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DueCard(
              due: due,
              onTap: () => onShowDueDetail(due.id),
              onShare: () => onShareDue(due),
            ),
          ),
        ),
      ],
      if (dues.isEmpty)
        Center(
          child: Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              children: [
                Icon(
                  Icons.account_balance_rounded,
                  size: 64,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant
                      .withValues(alpha: 0.4),
                ),
                const SizedBox(height: 16),
                Text(
                  'No dues recorded',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () =>
                      context.push('/customers/$customerId/dues/add'),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Due'),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

final class _DuesShimmer extends StatelessWidget {
  const _DuesShimmer();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: 3,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 180,
                  height: 14,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 50,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 80,
                            height: 14,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            width: 50,
                            height: 10,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 80,
                            height: 14,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 4,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
