import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/transaction.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/utils/receipt_utils.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../customers/presentation/providers/customers_providers.dart';

Color transactionTypeColor(TransactionType type) => switch (type) {
  TransactionType.sale => const Color(0xFF2563EB),
  TransactionType.due => const Color(0xFFF59E0B),
  TransactionType.payment => const Color(0xFF16A34A),
  TransactionType.expense => const Color(0xFFDC2626),
};

IconData transactionTypeIcon(TransactionType type) => switch (type) {
  TransactionType.sale => Icons.shopping_cart_rounded,
  TransactionType.due => Icons.account_balance_rounded,
  TransactionType.payment => Icons.payments_rounded,
  TransactionType.expense => Icons.money_off_rounded,
};

String transactionTypeLabel(TransactionType type) => switch (type) {
  TransactionType.sale => 'Sale',
  TransactionType.due => 'Due',
  TransactionType.payment => 'Payment',
  TransactionType.expense => 'Expense',
};

final class TransactionCard extends ConsumerWidget {
  final Transaction transaction;
  final VoidCallback? onTap;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final typeColor = transactionTypeColor(transaction.type);
    final customers = ref.watch(customersListProvider).value ?? const [];
    String? customerName;
    for (final c in customers) {
      if (c.id == transaction.customerId) {
        customerName = c.name;
        break;
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  transactionTypeIcon(transaction.type),
                  color: typeColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (customerName != null) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              customerName,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: typeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            transactionTypeLabel(transaction.type),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: typeColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 9,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.schedule_rounded,
                          size: 12,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            DateFormatter.format(
                              transaction.createdAt,
                              pattern: 'dd MMM yyyy, hh:mm a',
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '৳${transaction.amount.toStringAsFixed(0)}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  StatusBadge(status: transaction.status),
                ],
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () =>
                    shareTransactionReceipt(context, ref, transaction),
                icon: Icon(
                  Icons.receipt_rounded,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                tooltip: 'Receipt',
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
