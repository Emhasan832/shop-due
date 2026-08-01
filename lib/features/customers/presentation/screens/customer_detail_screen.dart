import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/due.dart';
import '../../../../core/domain/entities/payment.dart';
import '../../../../core/domain/entities/settings.dart';
import '../../../../core/domain/entities/transaction.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/price_calculator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/di/hive_providers.dart';
import '../../../../shared/utils/due_share_utils.dart';
import '../../../../shared/utils/transaction_helpers.dart';
import '../../../../shared/utils/receipt_utils.dart';
import '../../../due/presentation/providers/due_providers.dart';
import '../providers/customers_providers.dart';
import '../widgets/empty_state.dart';

const _uuid = Uuid();

String customerInitials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  if (parts.length >= 2) {
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
  if (parts.isNotEmpty && parts.first.isNotEmpty) {
    return parts.first[0].toUpperCase();
  }
  return '?';
}

final _customerTransactionsProvider = FutureProvider.family<List<Transaction>, String>(
  (ref, customerId) async {
    ref.watch(appDataChangesProvider);
    final repo = ref.watch(transactionRepositoryProvider);
    final result = await repo.getTransactions();
    final transactions = result.dataOrNull ?? [];
    return transactions.where((t) => t.customerId == customerId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  },
);

final class CustomerDetailScreen extends ConsumerStatefulWidget {
  final String customerId;

  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  ConsumerState<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

final class _CustomerDetailScreenState extends ConsumerState<CustomerDetailScreen> {
  Future<void> _refresh() async {
    ref.invalidate(customerByIdProvider(widget.customerId));
    ref.invalidate(customerBalanceProvider(widget.customerId));
    ref.invalidate(_customerTransactionsProvider(widget.customerId));
    ref.invalidate(customersListProvider);
    ref.invalidate(customerBalancesProvider);
    await Future.wait([
      ref.read(customerByIdProvider(widget.customerId).future),
      ref.read(customerBalanceProvider(widget.customerId).future),
    ]);
  }

  void _showAddDueSheet() {
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        bool saving = false;
        return StatefulBuilder(
          builder: (ctx, setSheetState) => Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Add Due', style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '৳ ',
                    prefixIcon: Icon(Icons.attach_money_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    prefixIcon: Icon(Icons.description_rounded),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: saving ? null : () async {
                    final amountText = amountCtrl.text.trim();
                    final descText = descCtrl.text.trim();
                    if (amountText.isEmpty || descText.isEmpty) return;
                    final amount = double.tryParse(amountText);
                    if (amount == null || amount <= 0) return;
                    setSheetState(() => saving = true);
                    final now = DateTime.now();
                    final due = Due(
                      id: _uuid.v4(),
                      customerId: widget.customerId,
                      amount: amount,
                      remainingAmount: amount,
                      description: descText,
                      status: DueStatus.active,
                      createdAt: now,
                      updatedAt: now,
                    );
                    final repo = ref.read(dueRepositoryProvider);
                    final result = await repo.saveDue(due);
                    result.fold(
                      (_) async {
                        final messenger = ScaffoldMessenger.of(context);
                        await createDueTransaction(
                          ref.read(transactionRepositoryProvider),
                          customerId: widget.customerId,
                          amount: amount,
                          description: descText,
                          createdAt: now,
                        );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        _refresh();
                        messenger.showSnackBar(
                          SnackBar(
                            content: const Text('Due added'),
                            action: SnackBarAction(
                              label: 'Share',
                              onPressed: () => _shareDue(due),
                            ),
                          ),
                        );
                      },
                      (failure) {
                        setSheetState(() => saving = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(failure.message), backgroundColor: AppColors.error),
                        );
                      },
                    );
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save Due'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddPaymentSheet() {
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        bool saving = false;
        return StatefulBuilder(
          builder: (ctx, setSheetState) => Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Add Payment', style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 20),
                TextField(
                  controller: amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '৳ ',
                    prefixIcon: Icon(Icons.payments_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 2,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    prefixIcon: Icon(Icons.description_rounded),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: saving ? null : () async {
                    final amountText = amountCtrl.text.trim();
                    if (amountText.isEmpty) return;
                    final amount = double.tryParse(amountText);
                    if (amount == null || amount <= 0) return;
                    setSheetState(() => saving = true);
                    final now = DateTime.now();
                    final payment = Payment(
                      id: _uuid.v4(),
                      dueId: '',
                      customerId: widget.customerId,
                      amount: amount,
                      createdAt: now,
                    );
                    final repo = ref.read(paymentRepositoryProvider);
                    final result = await repo.savePayment(payment);
                    result.fold(
                      (_) async {
                        final messenger = ScaffoldMessenger.of(context);
                        await createPaymentTransaction(
                          ref.read(transactionRepositoryProvider),
                          customerId: widget.customerId,
                          amount: amount,
                          createdAt: now,
                        );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (!mounted) return;
                        _refresh();
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Payment recorded')),
                        );
                      },
                      (failure) {
                        setSheetState(() => saving = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(failure.message), backgroundColor: AppColors.error),
                        );
                      },
                    );
                  },
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('Record Payment'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _shareDue(Due due) async {
    final customer = (await ref
            .read(customerRepositoryProvider)
            .getCustomer(widget.customerId))
        .dataOrNull;
    final settings = (await ref.read(settingsRepositoryProvider).getSettings())
            .dataOrNull ??
        Settings.defaultSettings;
    if (!mounted) return;

    final message = buildPaymentReminderMessage(
      customerName: customer?.name ?? 'Customer',
      dueAmount: due.remainingAmount,
      dueDate: due.createdAt,
      shopName: settings.shopName,
    );
    await showPaymentReminderSheet(context, message: message);
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: const Text('Delete Customer', style: TextStyle(color: AppColors.onSurface)),
        content: const Text(
          'Are you sure you want to delete this customer? This action cannot be undone.',
          style: TextStyle(color: AppColors.onSurfaceVariant),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.primary)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete', style: TextStyle(color: AppColors.onError)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final result = await deleteCustomerWithData(
      customerRepository: ref.read(customerRepositoryProvider),
      transactionRepository: ref.read(transactionRepositoryProvider),
      dueRepository: ref.read(dueRepositoryProvider),
      paymentRepository: ref.read(paymentRepositoryProvider),
      customerId: widget.customerId,
    );
    result.fold(
      (_) {
        ref.invalidate(customersListProvider);
        ref.invalidate(customerByIdProvider(widget.customerId));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Customer deleted')),
          );
          context.pop();
        }
      },
      (failure) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message), backgroundColor: AppColors.error),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final customerAsync = ref.watch(customerByIdProvider(widget.customerId));
    final balanceAsync = ref.watch(customerBalanceProvider(widget.customerId));
    final transactionsAsync = ref.watch(_customerTransactionsProvider(widget.customerId));

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.onSurface),
          onPressed: () => context.pop(),
        ),
        title: customerAsync.when(
          data: (customer) => Text(
            customer?.name ?? 'Customer Details',
            style: const TextStyle(color: AppColors.onSurface),
          ),
          loading: () => const Text(
            'Customer Details',
            style: TextStyle(color: AppColors.onSurface),
          ),
          error: (_, _) => const Text(
            'Customer Details',
            style: TextStyle(color: AppColors.onSurface),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.phone_rounded, color: AppColors.primary),
            tooltip: 'Call',
            onPressed: () {
              final phone = customerAsync.asData?.value?.phone;
              if (phone != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Calling $phone...')),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: AppColors.onSurface),
            tooltip: 'Edit',
            onPressed: () => context.push('/customers/${widget.customerId}/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded, color: AppColors.error),
            tooltip: 'Delete',
            onPressed: _confirmDelete,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: AppColors.onSurfaceVariant),
            color: AppColors.surfaceVariant,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (value) {
              switch (value) {
                case 'share':
                  break;
                case 'dues':
                  context.push('/customers/${widget.customerId}/dues');
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'share',
                child: ListTile(
                  leading: Icon(Icons.share_rounded, color: AppColors.onSurface),
                  title: Text('Share', style: TextStyle(color: AppColors.onSurface)),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'dues',
                child: ListTile(
                  leading: Icon(Icons.account_balance_rounded, color: AppColors.onSurface),
                  title: Text('Manage Dues', style: TextStyle(color: AppColors.onSurface)),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: customerAsync.when(
        data: (customer) {
          if (customer == null) {
            return const EmptyState(
              icon: Icons.person_off_rounded,
              title: 'Customer not found',
              subtitle: 'This customer may have been deleted',
            );
          }
          return _CustomerDetailBody(
            customer: customer,
            balanceAsync: balanceAsync,
            transactionsAsync: transactionsAsync,
            onRefresh: _refresh,
            onAddDue: _showAddDueSheet,
            onAddPayment: _showAddPaymentSheet,
          );
        },
        loading: () => const _DetailShimmer(),
        error: (error, _) => EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Something went wrong',
          subtitle: error.toString(),
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(customerByIdProvider(widget.customerId)),
        ),
      ),
    );
  }
}

final class _CustomerDetailBody extends StatelessWidget {
  final Customer customer;
  final AsyncValue<CustomerBalance> balanceAsync;
  final AsyncValue<List<Transaction>> transactionsAsync;
  final Future<void> Function() onRefresh;
  final VoidCallback onAddDue;
  final VoidCallback onAddPayment;

  const _CustomerDetailBody({
    required this.customer,
    required this.balanceAsync,
    required this.transactionsAsync,
    required this.onRefresh,
    required this.onAddDue,
    required this.onAddPayment,
  });  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.primary,
      backgroundColor: AppColors.cardBackground,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary,
                child: Text(
                  customerInitials(customer.name),
                  style: const TextStyle(
                    color: AppColors.onPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customer.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(customer.phone ?? 'No phone', style: theme.textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant)),
                    Text(customer.email, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onAddDue,
                  icon: const Icon(Icons.add_circle_rounded, size: 18),
                  label: const Text('Add Due', style: TextStyle(fontSize: 13)),
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onAddPayment,
                  icon: const Icon(Icons.payments_rounded, size: 18),
                  label: const Text('Add Payment', style: TextStyle(fontSize: 13)),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    backgroundColor: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          balanceAsync.when(
            data: (balance) => _BalanceSummaryRow(balance: balance),
            loading: () => const _BalanceSummaryShimmer(),
            error: (_, _) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          _ReminderSection(
            customerName: customer.name,
            balance: balanceAsync.asData?.value.remaining ?? 0,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: AppColors.primary, size: 18),
              const SizedBox(width: 6),
              Text(
                'Recent Transactions',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                '${transactionsAsync.asData?.value.length ?? 0} items',
                style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          transactionsAsync.when(
            data: (transactions) {
              if (transactions.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(top: 16),
                  child: EmptyState(
                    icon: Icons.receipt_long_rounded,
                    title: 'No transactions yet',
                    subtitle: 'Tap Add Due or Add Payment above',
                  ),
                );
              }
              return Column(
                children: transactions.map((t) => _TransactionTile(transaction: t)).toList(),
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.only(top: 16),
              child: EmptyState(
                icon: Icons.cloud_off_rounded,
                title: 'Could not load transactions',
                subtitle: error.toString(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _BalanceSummaryRow extends StatelessWidget {
  final CustomerBalance balance;

  const _BalanceSummaryRow({required this.balance});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryCard(
            label: 'Due',
            amount: balance.totalDue,
            color: AppColors.warning,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _SummaryCard(
            label: 'Paid',
            amount: balance.totalPaid,
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _SummaryCard(
            label: 'Remaining',
            amount: balance.remaining,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

final class _SummaryCard extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            PriceCalculator.formatBdt(amount),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

final class _ReminderSection extends ConsumerWidget {
  final String customerName;
  final double balance;

  const _ReminderSection({
    required this.customerName,
    required this.balance,
  });

  Future<void> _sendReminder(BuildContext context, WidgetRef ref) async {
    final settings = (await ref.read(settingsRepositoryProvider).getSettings())
            .dataOrNull ??
        Settings.defaultSettings;
    if (!context.mounted) return;

    final message = buildReminderMessage(
      customerName: customerName,
      shopName: settings.shopName,
      dueAmount: balance,
    );
    await sharePaymentReminder(message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardBackground,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.alarm_rounded, color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Reminder',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => _sendReminder(context, ref),
              icon: const Icon(Icons.share_rounded, size: 16),
              label: const Text('Send Reminder'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _TransactionTile extends ConsumerWidget {
  final Transaction transaction;

  const _TransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typeIcon = transactionTypeIcon(transaction.type);
    final typeColor = transactionTypeColor(transaction.type);
    final statusColor = transactionStatusColor(transaction.status);

    return Card(
      color: AppColors.cardBackground,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(typeIcon, color: typeColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: const TextStyle(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        transactionTypeLabel(transaction.type),
                        style: TextStyle(
                          color: typeColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormatter.relative(transaction.createdAt),
                        style: const TextStyle(
                          color: AppColors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      PriceCalculator.formatBdt(transaction.amount),
                      style: const TextStyle(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        transaction.status.name,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: () =>
                      shareTransactionReceipt(context, ref, transaction),
                  icon: const Icon(
                    Icons.receipt_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  tooltip: 'Receipt',
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _BalanceSummaryShimmer extends StatelessWidget {
  const _BalanceSummaryShimmer();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        3,
        (_) => Expanded(
          child: Container(
            height: 64,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: AppColors.shimmerBase,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}

final class _DetailShimmer extends StatelessWidget {
  const _DetailShimmer();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.shimmerBase,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: 160,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 32),
            Container(
              height: 250,
              decoration: BoxDecoration(
                color: AppColors.shimmerBase,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: List.generate(
                3,
                (_) => Expanded(
                  child: Container(
                    height: 64,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: AppColors.shimmerBase,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
