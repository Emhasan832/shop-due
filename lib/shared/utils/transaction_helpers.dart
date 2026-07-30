import 'package:flutter/material.dart';

import '../../core/domain/entities/transaction.dart';
import '../../core/theme/app_colors.dart';

Color transactionStatusColor(TransactionStatus status) {
  return switch (status) {
    TransactionStatus.completed => AppColors.success,
    TransactionStatus.pending => Colors.orange,
    TransactionStatus.cancelled => AppColors.error,
    TransactionStatus.refunded => AppColors.info,
  };
}

IconData transactionStatusIcon(TransactionStatus status) {
  return switch (status) {
    TransactionStatus.completed => Icons.check_circle_rounded,
    TransactionStatus.pending => Icons.schedule_rounded,
    TransactionStatus.cancelled => Icons.cancel_rounded,
    TransactionStatus.refunded => Icons.replay_rounded,
  };
}

String transactionTypeLabel(TransactionType type) {
  return switch (type) {
    TransactionType.sale => 'Sale',
    TransactionType.due => 'Due',
    TransactionType.payment => 'Payment',
    TransactionType.expense => 'Expense',
  };
}

IconData transactionTypeIcon(TransactionType type) {
  return switch (type) {
    TransactionType.sale => Icons.shopping_cart_rounded,
    TransactionType.due => Icons.pending_actions_rounded,
    TransactionType.payment => Icons.payments_rounded,
    TransactionType.expense => Icons.money_off_rounded,
  };
}

Color transactionTypeColor(TransactionType type) {
  return switch (type) {
    TransactionType.sale => AppColors.primary,
    TransactionType.due => AppColors.warning,
    TransactionType.payment => AppColors.success,
    TransactionType.expense => AppColors.error,
  };
}
