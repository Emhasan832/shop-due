import 'package:flutter/material.dart';

import '../../../../core/domain/entities/transaction.dart';

final class TransactionFilterBar extends StatelessWidget {
  final TransactionType? selectedType;
  final ValueChanged<TransactionType?> onTypeChanged;

  const TransactionFilterBar({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _FilterChip(
          label: 'All',
          selected: selectedType == null,
          onSelected: () => onTypeChanged(null),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Sale',
          selected: selectedType == TransactionType.sale,
          onSelected: () => onTypeChanged(
            selectedType == TransactionType.sale ? null : TransactionType.sale,
          ),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Due',
          selected: selectedType == TransactionType.due,
          onSelected: () => onTypeChanged(
            selectedType == TransactionType.due ? null : TransactionType.due,
          ),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Payment',
          selected: selectedType == TransactionType.payment,
          onSelected: () => onTypeChanged(
            selectedType == TransactionType.payment
                ? null
                : TransactionType.payment,
          ),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Expense',
          selected: selectedType == TransactionType.expense,
          onSelected: () => onTypeChanged(
            selectedType == TransactionType.expense
                ? null
                : TransactionType.expense,
          ),
        ),
      ],
    ),
  );
}

final class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      side: BorderSide.none,
    );
  }
}
