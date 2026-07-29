import 'package:flutter/material.dart';

import '../../../../core/domain/entities/transaction.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/status_badge.dart';

Color transactionTypeColor(TransactionType type) => switch (type) {
  TransactionType.sale => Colors.blue,
  TransactionType.due => Colors.orange,
  TransactionType.payment => Colors.green,
  TransactionType.generate => Colors.purple,
};

IconData transactionTypeIcon(TransactionType type) => switch (type) {
  TransactionType.sale => Icons.shopping_cart_rounded,
  TransactionType.due => Icons.account_balance_rounded,
  TransactionType.payment => Icons.payments_rounded,
  TransactionType.generate => Icons.auto_awesome_rounded,
};

String transactionTypeLabel(TransactionType type) => switch (type) {
  TransactionType.sale => 'Sale',
  TransactionType.due => 'Due',
  TransactionType.payment => 'Payment',
  TransactionType.generate => 'Generated',
};

final class TransactionCard extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeColor = transactionTypeColor(transaction.type);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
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
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          transactionTypeLabel(transaction.type),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: typeColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          DateFormatter.relative(transaction.createdAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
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
                    '\$${transaction.amount.toStringAsFixed(2)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  StatusBadge(status: transaction.status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


