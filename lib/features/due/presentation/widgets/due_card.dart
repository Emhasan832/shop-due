import 'package:flutter/material.dart';

import '../../../../core/domain/entities/due.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/price_calculator.dart';

final class DueCard extends StatelessWidget {
  final Due due;
  final VoidCallback? onTap;
  final VoidCallback? onPay;
  final VoidCallback? onShare;

  const DueCard({
    super.key,
    required this.due,
    this.onTap,
    this.onPay,
    this.onShare,
  });

  Color _statusColor(DueStatus status) {
    return switch (status) {
      DueStatus.active => Colors.orange,
      DueStatus.partiallyPaid => Colors.blue,
      DueStatus.paid => Colors.green,
      DueStatus.cancelled => Colors.grey,
    };
  }

  String _statusLabel(DueStatus status) {
    return switch (status) {
      DueStatus.active => 'Active',
      DueStatus.partiallyPaid => 'Partial',
      DueStatus.paid => 'Paid',
      DueStatus.cancelled => 'Cancelled',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _statusColor(due.status);
    final progress = due.amount > 0
        ? (due.amount - due.remainingAmount) / due.amount
        : 0.0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme, statusColor),
              const SizedBox(height: 12),
              _buildAmountRow(theme),
              const SizedBox(height: 8),
              _buildProgressBar(theme, progress, statusColor),
              const SizedBox(height: 8),
              _buildFooter(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, Color statusColor) {
    return Row(
      children: [
        Expanded(
          child: Text(
            due.description,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            _statusLabel(due.status),
            style: theme.textTheme.labelSmall?.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAmountRow(ThemeData theme) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Amount',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                PriceCalculator.formatBdt(due.amount),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Remaining',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                PriceCalculator.formatBdt(due.remainingAmount),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: due.remainingAmount > 0 ? null : Colors.green,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar(ThemeData theme, double progress, Color statusColor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: progress,
        color: statusColor,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        minHeight: 4,
      ),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    return Row(
      children: [
        Text(
          DateFormatter.relative(due.createdAt),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        if (onShare != null)
          IconButton(
            onPressed: onShare,
            icon: const Icon(Icons.share_rounded, size: 18),
            tooltip: 'Share reminder',
            color: theme.colorScheme.onSurfaceVariant,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            padding: EdgeInsets.zero,
          ),
        if (due.status != DueStatus.paid &&
            due.status != DueStatus.cancelled &&
            onPay != null)
          FilledButton.tonalIcon(
            onPressed: onPay,
            icon: const Icon(Icons.payments_rounded, size: 18),
            label: const Text('Pay'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              textStyle: theme.textTheme.labelMedium,
            ),
          ),
      ],
    );
  }
}
