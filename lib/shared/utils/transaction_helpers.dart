import 'package:flutter/material.dart';

import '../../core/domain/entities/transaction.dart';

Color transactionStatusColor(TransactionStatus status) {
  return switch (status) {
    TransactionStatus.completed => Colors.green,
    TransactionStatus.pending => Colors.orange,
    TransactionStatus.cancelled => Colors.red,
    TransactionStatus.refunded => Colors.blue,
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
